# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'
require 'yaml'

module Jekyll
  module VitepressTheme
    # Counts written the way the browser script writes them.
    module CountFormat
      module_function

      def exact(count)
        count.to_s.reverse.scan(/\d{1,3}/).join(',').reverse
      end

      # 950, 4.5k, 263k, 1.2M: what the browser shows once it has the count.
      def compact(count)
        return count.to_s if count < 1000

        value, unit = count >= 1_000_000 ? [count / 1_000_000.0, 'M'] : [count / 1000.0, 'k']
        text = value >= 100 || (unit == 'M' && value >= 10) ? value.round.to_s : format('%.1f', value)
        "#{text.sub(/\.0\z/, '')}#{unit}"
      end
    end

    # Facts about the site's GitHub project the templates need at build time:
    # the star count, so a star button never waits on the browser's call to
    # GitHub (which is rate-limited to 60 an hour per address), and the
    # GitHub Sponsors account from .github/FUNDING.yml.
    module GitHubMeta
      STAR_COUNT_KEY = 'jekyll_vitepress_github_star_count'
      FUNDING_USER_KEY = 'jekyll_vitepress_funding_github'
      OFFLINE_ENV = 'JEKYLL_VITEPRESS_OFFLINE'
      TIMEOUT_SECONDS = 3

      @star_counts = {}

      class << self
        attr_reader :star_counts

        def apply(site)
          theme = site.config['jekyll_vitepress']
          theme = {} unless theme.is_a?(Hash)

          count = star_count_for(theme['github_star']) || stored_star_count(site)
          site.config[STAR_COUNT_KEY] = count ? formatted_counts(count) : nil
          site.config[FUNDING_USER_KEY] = funding_github_user(site.source)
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

        # A count kept in the site's _data/github.yml (`stars: 11262`), used
        # when the build can't read GitHub: offline, or without a token and
        # over the anonymous limit.
        def stored_star_count(site)
          config = site.config.dig('jekyll_vitepress', 'github_star')
          return nil unless counting?(config)

          data = site.data['github']
          integer(data['stars']) if data.is_a?(Hash)
        end

        def counting?(config)
          config.is_a?(Hash) && config['enabled'] != false && config['show_count'] != false
        end

        def formatted_counts(count)
          { 'value' => count, 'exact' => CountFormat.exact(count), 'compact' => CountFormat.compact(count) }
        end

        # The first GitHub Sponsors account in .github/FUNDING.yml, looked for
        # in the site folder and each folder above it up to the repository root.
        def funding_github_user(source)
          dir = File.expand_path(source.to_s)
          loop do
            path = File.join(dir, '.github', 'FUNDING.yml')
            return github_entry(path) if File.file?(path)
            break if File.exist?(File.join(dir, '.git'))

            parent = File.dirname(dir)
            break if parent == dir

            dir = parent
          end
          nil
        end

        private

        def github_entry(path)
          data = YAML.safe_load_file(path)
          value = data.is_a?(Hash) ? Array(data['github']).first : nil
          user = value.to_s.strip
          user.empty? ? nil : user
        rescue Psych::Exception, SystemCallError
          nil
        end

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
      end
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  Jekyll::VitepressTheme::GitHubMeta.apply(site)
end
