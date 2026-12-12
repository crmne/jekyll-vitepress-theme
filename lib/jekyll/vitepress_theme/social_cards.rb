# frozen_string_literal: true

require 'fileutils'
require 'uri'

module Jekyll
  module VitePressTheme
    # Gives every page that has a title and no image of its own a generated
    # link preview card (see social_cards/drawing.rb): its title, its
    # description, the sidebar group it sits in, its address and the site
    # logo, in the site's colours. Cards are cached by their content, so a
    # build only draws the ones that changed. Turned on with
    # `seo.social_cards`; drawing needs the ruby-vips gem and libvips.
    # rubocop:disable-next Metrics/AbcSize, Metrics/ModuleLength
    module SocialCards
      OUTPUT = 'assets/images/social'

      class CardFile < Jekyll::StaticFile
        def initialize(site, dir, name, source)
          super(site, site.source, dir, name)
          @card_source = source
        end

        def path
          @card_source
        end
      end

      module_function

      def apply(site)
        config = config_for(site)
        return unless config && vips_available?

        cache = site.in_source_dir(site.config.fetch('cache_dir', '.jekyll-cache'), 'social-cards')
        FileUtils.mkdir_p(cache)
        style = style_for(site, config)
        output = config.fetch('output', OUTPUT).to_s.delete_prefix('/').delete_suffix('/')

        pages(site).each do |item|
          card = card_for(site, item, config, style)
          source = File.join(cache, "#{card.digest}.png")
          card.render(source) unless File.exist?(source)
          name = filename(item)
          site.static_files << CardFile.new(site, output, name, source)
          item.data['image'] = { 'path' => "/#{output}/#{name}", 'width' => WIDTH, 'height' => HEIGHT, 'alt' => card.title }
        end
      rescue StandardError => e
        Jekyll.logger.warn('jekyll-vitepress-theme', "Social card generation failed: #{e.message}")
      end

      def config_for(site)
        seo = site.config.dig('jekyll_vitepress', 'seo')
        return unless seo.is_a?(Hash)

        value = seo['social_cards']
        value = {} if value == true
        return unless value.is_a?(Hash) && value.fetch('enabled', true) != false

        value
      end

      def vips_available?
        return @vips_available unless @vips_available.nil?

        require 'vips'
        @vips_available = true
      rescue LoadError
        Jekyll.logger.warn(
          'jekyll-vitepress-theme',
          'seo.social_cards needs the ruby-vips gem and libvips. Add gem "ruby-vips" to your Gemfile.'
        )
        @vips_available = false
      end

      def pages(site)
        SEO.html_items(site).select do |item|
          next false unless item.data['title'] && !item.data['redirect'] && item.write?
          next false if item.data['social_card'] == false

          page_seo = item.data['seo']
          next false if page_seo == false
          next false if item.data['image'] || (page_seo.is_a?(Hash) && page_seo['image'])

          true
        end
      end

      def style_for(site, config)
        Style.new(
          tokens: site.config.dig('jekyll_vitepress', 'tokens', 'light'), settings: config,
          logo: logo_file(site, config), resolve: ->(path) { site.in_source_dir(path) }
        )
      end

      # social_cards.logo, else the light (or only) branding logo, else logo.
      def logo_file(site, config)
        path = config['logo']
        if path.nil?
          branding = site.config.dig('jekyll_vitepress', 'branding', 'logo')
          path = branding.is_a?(Hash) ? branding['light'] || branding['default'] : branding
          path ||= site.config['logo']
        end
        return if path == false || path.to_s.strip.empty? || path.to_s.match?(%r{\A[a-z]+://}i)

        site.in_source_dir(path.to_s.delete_prefix('/'))
      end

      # A page's card: its social_card title, description and label when it
      # sets them, else its title, its seo.share_description or description,
      # and the sidebar group (or collection) it sits in.
      def card_for(site, item, config, style)
        card = item.data['social_card'].is_a?(Hash) ? item.data['social_card'] : {}
        page_seo = item.data['seo'].is_a?(Hash) ? item.data['seo'] : {}
        home_title = config['home_title'].to_s.strip
        home = item.url == '/' && !home_title.empty? && !card['title']
        Card.new(
          style,
          title: home ? home_title : card['title'] || item.data['title'],
          description: card['description'] || page_seo['share_description'] || item.data['description'] ||
                       site.config['description'],
          label: card.key?('label') ? card['label'] || nil : label(site, item),
          address: address(site, item), home: home
        )
      end

      def label(site, item)
        group = Array(site.data.dig('jekyll_vitepress_sidebar', 'groups')).find do |candidate|
          Array(candidate['docs']).include?(item)
        end
        title = group && group['title']
        if title.to_s.strip.empty? && item.respond_to?(:collection) && item.collection
          title = item.collection.label.tr('_-', ' ').split.map(&:capitalize).join(' ')
        end
        title
      end

      def address(site, item)
        base = site.config['baseurl'].to_s.delete_suffix('/')
        path = "#{base}#{item.url}".delete_suffix('/')
        host = URI(site.config['url'].to_s).host
        host ? "#{host}#{path}" : path
      rescue URI::InvalidURIError
        path
      end

      def filename(item)
        slug = item.url.delete_prefix('/').delete_suffix('/').delete_suffix('.html').tr('/', '-')
        "#{slug.empty? ? 'index' : slug}.png"
      end
    end
  end
end
