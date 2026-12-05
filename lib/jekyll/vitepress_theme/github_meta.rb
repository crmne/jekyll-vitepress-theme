# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

module Jekyll
  module VitepressTheme
    # Facts about the site's GitHub project the templates need at build time:
    # the star count, so a star button never waits on the browser's call to
    # GitHub (which is rate-limited to 60 an hour per address).
    module GitHubMeta
      STAR_COUNT_KEY = 'jekyll_vitepress_github_star_count'
      OFFLINE_ENV = 'JEKYLL_VITEPRESS_OFFLINE'
      TIMEOUT_SECONDS = 3

      @star_counts = {}

      class << self
        attr_reader :star_counts

        def apply(site)
          theme = site.config['jekyll_vitepress']
          theme = {} unless theme.is_a?(Hash)

          count = star_count_for(theme['github_star'])
          site.config[STAR_COUNT_KEY] = count ? formatted_counts(count) : nil
        end

        def star_count_for(config)
          return nil unless counting?(config)

          fixed = integer(config['count'])
          return fixed if fixed

          repository = config['repository'] || config['repo']
          return nil unless fetchable?(config, repository)

          star_counts.fetch(repository) { star_counts[repository] = fetch_star_count(repository) }
        end

        def fetchable?(config, repository)
          !repository.to_s.strip.empty? && config['fetch_count'] != false && !offline?
        end

        def counting?(config)
          config.is_a?(Hash) && config['enabled'] != false && config['show_count'] != false
        end

        def formatted_counts(count)
          { 'value' => count, 'exact' => exact(count), 'compact' => compact(count) }
        end

        private

        def offline?
          value = ENV.fetch(OFFLINE_ENV, '').strip.downcase
          !value.empty? && !%w[0 false no].include?(value)
        end

        def fetch_star_count(repository)
          response = github_get(URI("https://api.github.com/repos/#{repository}"))
          unless response.is_a?(Net::HTTPSuccess)
            warn_fetch(repository, "GitHub answered #{response.code}")
            return nil
          end

          integer(JSON.parse(response.body)['stargazers_count'])
        rescue StandardError => e
          warn_fetch(repository, e.message)
          nil
        end

        def github_get(uri)
          request = Net::HTTP::Get.new(uri)
          request['Accept'] = 'application/vnd.github+json'
          request['User-Agent'] = 'jekyll-vitepress-theme'
          token = ENV['GITHUB_TOKEN'].to_s.strip
          request['Authorization'] = "Bearer #{token}" unless token.empty?

          Net::HTTP.start(uri.host, uri.port, use_ssl: true,
                                              open_timeout: TIMEOUT_SECONDS, read_timeout: TIMEOUT_SECONDS) do |http|
            http.request(request)
          end
        end

        def warn_fetch(repository, reason)
          Jekyll.logger.warn(
            'jekyll-vitepress-theme',
            "Couldn't read #{repository}'s star count (#{reason}); the button shows it once the browser can. " \
            'Set GITHUB_TOKEN when building, or github_star.count.'
          )
        end

        def integer(value)
          return value if value.is_a?(Integer) && value >= 0
          return value.to_i if value.is_a?(String) && value.match?(/\A\d+\z/)

          nil
        end

        def exact(count)
          count.to_s.reverse.scan(/\d{1,3}/).join(',').reverse
        end

        # 950, 4.5k, 26k, 1.2M: what the browser shows once it has the count.
        def compact(count)
          return count.to_s if count < 1000

          value, unit = count >= 1_000_000 ? [count / 1_000_000.0, 'M'] : [count / 1000.0, 'k']
          text = value >= 100 || (unit == 'M' && value >= 10) ? value.round.to_s : format('%.1f', value)
          "#{text.sub(/\.0\z/, '')}#{unit}"
        end
      end
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  Jekyll::VitepressTheme::GitHubMeta.apply(site)
end
