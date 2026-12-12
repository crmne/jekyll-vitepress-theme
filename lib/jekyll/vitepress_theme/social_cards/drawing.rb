# frozen_string_literal: true

require 'cgi'
require 'digest'

module Jekyll
  module VitePressTheme
    # Draws the social cards: a 1200x630 PNG with a page's title, its
    # description, its section, its address and the site logo, on a faded
    # grid with a coloured bar. It knows nothing about Jekyll, so rdocpress
    # draws the same cards from the same file. Needs ruby-vips and libvips.
    module SocialCards
      WIDTH = 1200
      HEIGHT = 630
      MARGIN = 80
      BAR = 10
      FONT_DIR = File.join(__dir__, 'fonts')
      DESIGN = Digest::SHA256.file(__FILE__).hexdigest

      # The defaults follow VitePress's light theme; a site's own light
      # tokens replace them, and the `colors` setting replaces both.
      DEFAULT_COLORS = {
        'background' => 'ffffff', 'grid' => 'e2e2e3', 'title' => '3451b2', 'heading' => '3c3c43',
        'text' => '67676c', 'muted' => '929295', 'label' => '3a5ccc', 'highlight' => nil,
        'bar_start' => '5672cd', 'bar_end' => '3451b2'
      }.freeze

      TOKEN_COLORS = {
        'background' => '--vp-c-bg', 'grid' => '--vp-c-divider', 'title' => '--vp-c-brand-1',
        'heading' => '--vp-c-text-1', 'text' => '--vp-c-text-2', 'muted' => '--vp-c-text-3',
        'label' => '--vp-c-brand-3', 'bar_start' => '--vp-c-brand-2', 'bar_end' => '--vp-c-brand-1'
      }.freeze

      DEFAULT_FONTS = {
        'title' => { 'name' => 'Inter SemiBold', 'file' => File.join(FONT_DIR, 'Inter-SemiBold.ttf') },
        'headline' => { 'name' => 'Inter Bold', 'file' => File.join(FONT_DIR, 'Inter-Bold.ttf') },
        'text' => { 'name' => 'Inter', 'file' => File.join(FONT_DIR, 'Inter-Regular.ttf') },
        'label' => { 'name' => 'Inter SemiBold', 'file' => File.join(FONT_DIR, 'Inter-SemiBold.ttf') },
        'code' => { 'name' => 'monospace' }
      }.freeze

      def self.clean(value)
        value.to_s.gsub(/<[^>]+>/, '').gsub(/\s+/, ' ').strip
      end

      # The colours, fonts and logo every card on a site shares. `tokens` are
      # the site's light colour tokens, `settings` the social_cards settings,
      # `logo` the logo's file, and `resolve` turns a path in the settings
      # into a file.
      # rubocop:disable-next Metrics/AbcSize
      class Style
        attr_reader :colors, :fonts, :logo, :logo_height

        def initialize(tokens:, settings:, logo:, resolve:)
          @colors = colors_for(tokens, settings)
          @fonts = fonts_for(settings, resolve)
          @logo = logo && File.file?(logo) && logo.match?(/\.(svg|png)\z/i) ? logo : nil
          @logo_height = Integer(settings.fetch('logo_height', 60))
        end

        def digest
          files = @fonts.values.filter_map { |font| font['file'] } + [@logo].compact
          Digest::SHA256.hexdigest(
            [DESIGN, @colors.to_a.flatten, @fonts.to_a.flatten, @logo_height, files.map { |file| file_digest(file) }]
              .flatten.join("\0")
          )
        end

        private

        def file_digest(path)
          File.file?(path) ? Digest::SHA256.file(path).hexdigest : ''
        end

        def colors_for(tokens, settings)
          colors = DEFAULT_COLORS.dup
          if tokens.is_a?(Hash)
            TOKEN_COLORS.each do |key, token|
              hex = hex(tokens[token])
              colors[key] = hex if hex
            end
          end
          Hash(settings['colors']).each do |key, value|
            hex = hex(value)
            colors[key.to_s] = hex if hex
          end
          colors['highlight'] ||= blend(colors['title'], colors['background'], 0.14)
          colors
        end

        def hex(value)
          text = value.to_s.strip.delete_prefix('#')
          return text.downcase if text.match?(/\A\h{6}\z/)
          return text.chars.map { |char| char * 2 }.join.downcase if text.match?(/\A\h{3}\z/)

          nil
        end

        def blend(front, back, amount)
          front = rgb(front)
          back = rgb(back)
          front.zip(back).map { |pair| format('%02x', ((pair[0] * amount) + (pair[1] * (1 - amount))).round) }.join
        end

        def rgb(hex)
          hex.scan(/../).map { |pair| pair.to_i(16) }
        end

        def fonts_for(settings, resolve)
          fonts = DEFAULT_FONTS.transform_values(&:dup)
          Hash(settings['fonts']).each do |face, value|
            font = value.is_a?(Hash) ? value.transform_keys(&:to_s) : { 'name' => value.to_s }
            font['file'] = resolve.call(font['file']) if font['file']
            fonts[face.to_s] = font
          end
          fonts
        end
      end

      # One page's card. `home` draws the title as the home page's
      # headline: ==marked== words highlighted, line breaks kept.
      # rubocop:disable-next Metrics/AbcSize, Metrics/ClassLength
      class Card
        attr_reader :title

        def initialize(style, title:, description:, label:, address:, home: false) # rubocop:disable Metrics/ParameterLists
          @style = style
          @title = home ? title.to_s.strip : SocialCards.clean(title)
          @description = SocialCards.clean(description)
          @label = SocialCards.clean(label)
          @label = nil if @label.empty?
          @address = address.to_s
          @home = home
        end

        def digest
          Digest::SHA256.hexdigest([@style.digest, @home, @title, @description, @label, @address].join("\0"))
        end

        def render(path)
          canvas = background.composite2(decoration, :over)
          canvas = draw_logo(canvas) if @style.logo
          canvas = draw_label(canvas) if @label
          canvas = draw_body(canvas)
          canvas.write_to_file(path)
        end

        private

        def colors
          @style.colors
        end

        def background
          Vips::Image.black(WIDTH, HEIGHT).new_from_image(rgb(colors['background'])).copy(interpretation: :srgb)
        end

        def decoration
          lines = (0..WIDTH).step(120).map { |x| %(<rect x="#{x}" width="1" height="#{HEIGHT}"/>) } +
                  (30..HEIGHT).step(120).map { |y| %(<rect y="#{y}" width="#{WIDTH}" height="1"/>) }
          Vips::Image.svgload_buffer(<<~SVG)
            <svg xmlns="http://www.w3.org/2000/svg" width="#{WIDTH}" height="#{HEIGHT}">
              <defs>
                <radialGradient id="fade" cx="0.5" cy="0.45" r="0.75">
                  <stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#fff" stop-opacity="0.25"/>
                </radialGradient>
                <mask id="grid"><rect width="#{WIDTH}" height="#{HEIGHT}" fill="url(#fade)"/></mask>
                <linearGradient id="bar" x1="0" x2="1">
                  <stop offset="0.28" stop-color="##{colors['bar_start']}"/>
                  <stop offset="0.78" stop-color="##{colors['bar_end']}"/>
                </linearGradient>
              </defs>
              <g fill="##{colors['grid']}" mask="url(#grid)">#{lines.join}</g>
              <rect y="#{HEIGHT - BAR}" width="#{WIDTH}" height="#{BAR}" fill="url(#bar)"/>
            </svg>
          SVG
        end

        # The logo at logo_height, moved left by its empty edge, so the
        # artwork itself lines up with the text below it.
        def draw_logo(canvas)
          natural = load_image(nil)
          logo = load_image(@style.logo_height.to_f / natural.height)
          canvas.composite2(logo, :over, x: MARGIN - blank_left(logo), y: 60)
        end

        # nil loads the logo at its own size.
        def load_image(scale)
          if @style.logo.end_with?('.svg', '.SVG')
            Vips::Image.svgload(@style.logo, scale: scale || 1)
          else
            image = Vips::Image.new_from_file(@style.logo)
            image = image.bandjoin(255) if image.bands == 3
            scale ? image.resize(scale) : image
          end
        end

        def blank_left(image)
          return 0 unless image.bands == 4

          left, _top, width, = image.extract_band(3).find_trim(threshold: 0, background: [0])
          width.positive? ? [left, MARGIN].min : 0
        end

        def draw_label(canvas)
          text = %(<span letter_spacing="2400">#{escape(@label.upcase)}</span>)
          label = text(text, 'label', 20, color: colors['label'])
          canvas.composite2(label, :over, x: WIDTH - MARGIN - label.width, y: 82)
        end

        def draw_body(canvas)
          width = WIDTH - (MARGIN * 2)
          url = text(escape(@address), 'code', 24, color: colors['muted'], width: width)
          url_y = HEIGHT - BAR - 56 - url.height
          heading = @home ? headline(width) : fit_title(width)
          description = fit_description(width - 40) unless @description.empty?
          gap = 36
          block = heading.height + (description ? gap + description.height : 0)
          top = 170
          y = top + [(url_y - 40 - top - block) / 2, 0].max

          layers = [[heading, y], [url, url_y]]
          layers << [description, y + heading.height + gap] if description
          canvas.composite(layers.map(&:first), :over, x: [MARGIN] * layers.size, y: layers.map(&:last))
        end

        # The home card's title: ==marked== words get the highlight, and a
        # line break in the setting starts a new line.
        def headline(width)
          markup = @title.split(/(==.+?==)/m).map do |part|
            if part.start_with?('==') && part.end_with?('==') && part.size > 4
              # Non-breaking spaces pad the highlight; Pango trims plain ones at a line end.
              %(<span foreground="##{colors['title']}" background="##{colors['highlight']}">\u00A0) +
                %(#{escape(part[2...-2])}\u00A0</span>)
            else
              escape(part)
            end
          end.join
          text(markup, 'headline', 72, color: colors['heading'], width: width)
        end

        def fit_title(width)
          [84, 76, 68, 60, 54].each do |size|
            title = text(escape(@title), 'title', size, color: colors['title'], width: width)
            return title if lines(title, 'title', size) <= 2
          end
          text(escape(@title), 'title', 54, color: colors['title'], width: width)
        end

        def fit_description(width)
          words = @description.split
          loop do
            shown = words.join(' ')
            shown += '…' unless shown == @description
            description = text(escape(shown), 'text', 32, color: colors['text'], width: width, spacing: 10)
            return description if lines(description, 'text', 32, spacing: 10) <= 2 || words.size <= 1

            words.pop
          end
        end

        def lines(image, face, size, spacing: 0)
          one = text('Ay', face, size, color: colors['text']).height
          ((image.height + spacing) / (one + spacing).to_f).round
        end

        def text(markup, face, size, color:, width: nil, spacing: 0) # rubocop:disable Metrics/ParameterLists
          font = @style.fonts.fetch(face)
          options = { font: "#{font['name']} #{size}", dpi: 72, rgba: true, spacing: spacing }
          options[:fontfile] = font['file'] if font['file']
          options.merge!(width: width, wrap: :word) if width
          Vips::Image.text(%(<span foreground="##{color}">#{markup}</span>), **options)
        end

        def escape(value)
          CGI.escapeHTML(value)
        end

        def rgb(hex)
          hex.scan(/../).map { |pair| pair.to_i(16) }
        end
      end
    end
  end
end
