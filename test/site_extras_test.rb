# frozen_string_literal: true

require 'tmpdir'
require 'fileutils'
require 'yaml'
require_relative 'test_helper'

# Site-wide head and footer settings: favicons, self-hosted fonts, a heading
# font, extra stylesheets and scripts, analytics, and footer brand links.
class SiteExtrasTest < Minitest::Test
  FIXTURE = File.expand_path('fixtures/seo_site', __dir__)

  THEME = {
    'branding' => { 'favicon' => {
      'svg' => '/assets/logo.svg', 'png' => { 'path' => '/assets/favicon-96.png', 'sizes' => '96x96' },
      'ico' => '/favicon.ico', 'apple_touch_icon' => '/assets/apple.png', 'manifest' => '/site.webmanifest',
      'app_title' => 'Docs'
    } },
    'typography' => {
      'heading_font_family' => "'Lora', serif",
      'fonts' => [{ 'family' => 'Lora', 'src' => '/assets/fonts/lora.woff2', 'weight' => '400 700', 'preload' => true }]
    },
    'stylesheets' => ['/assets/css/site.css', 'https://cdn.example.test/x.css'],
    'scripts' => ['/assets/js/site.js'],
    'analytics' => { 'plausible' => 'https://stats.example.test/js/pa.js' },
    'footer' => {
      'enabled' => true, 'message' => 'Brought to you by me, maker of',
      'brands' => [
        { 'name' => 'Product', 'url' => 'https://product.example.test',
          'logo' => { 'light' => 'https://product.example.test/logo.svg', 'dark' => 'https://product.example.test/dark.svg' },
          'height' => 36 },
        { 'name' => 'Local', 'url' => 'https://local.example.test', 'logo' => '/assets/local.svg' }
      ],
      'more' => { 'text' => 'and more', 'url' => 'https://example.test/projects', 'label' => 'More projects' },
      'copyright' => 'Star it.',
      'built_with' => true
    }
  }.freeze

  def test_head_settings
    build do |dest|
      home = File.read(File.join(dest, 'index.html'))
      guide = File.read(File.join(dest, 'guide', 'index.html'))

      assert_includes home, '<link rel="icon" type="image/svg+xml" href="/manual/assets/logo.svg">'
      assert_includes home, '<link rel="icon" type="image/png" href="/manual/assets/favicon-96.png" sizes="96x96">'
      assert_includes home, '<link rel="manifest" href="/manual/site.webmanifest">'
      assert_includes home, '<meta name="apple-mobile-web-app-title" content="Docs">'
      refute_includes home, 'vitepress-logo-mini.svg'
      assert_includes home, '<link rel="preload" href="/manual/assets/fonts/lora.woff2" as="font" type="font/woff2" crossorigin>'
      assert_includes home,
                      '@font-face { font-family: "Lora"; src: url("/manual/assets/fonts/lora.woff2") format("woff2"); font-weight: 400 700;'
      assert_includes home, "--vp-font-family-heading: 'Lora', serif;"
      assert_includes home, '<link rel="stylesheet" href="/manual/assets/css/site.css">'
      assert_includes home, '<link rel="stylesheet" href="https://cdn.example.test/x.css">'
      assert_includes home, '<script defer src="/manual/assets/js/site.js"></script>'
      assert_includes home, '<script async src="https://stats.example.test/js/pa.js"></script>'
      refute_includes home, 'page.css'
      assert_includes guide, '<link rel="stylesheet" href="/manual/assets/css/page.css">'
      assert_includes guide, '<script defer src="/manual/assets/js/page.js"></script>'
      assert_includes guide, '<meta name="turbo-visit-control" content="reload">'
      refute_includes home, 'turbo-visit-control'
    end
  end

  def test_footer_brands
    build do |dest|
      footer = File.read(File.join(dest, 'index.html'))[%r{<footer class="VPFooter.*?</footer>}m]

      assert_includes footer, '<p class="message">Brought to you by me, maker of</p>'
      assert_includes footer, 'style="--footer-brand-logo-height: 36px"'
      assert_includes footer, '<img class="footer-brand-logo theme-image dark" src="https://product.example.test/dark.svg" alt="Product">'
      assert_includes footer, '<img class="footer-brand-logo" src="/manual/assets/local.svg" alt="Local">'
      assert_includes footer, 'aria-label="More projects">and more</a>'
      assert_includes footer, '<span class="footer-built-with">Star it. Docs built with <a href="https://jekyll-vitepress.dev"'
    end
  end

  private

  def build
    Dir.mktmpdir('jekyll-vitepress-extras') do |root|
      source = File.join(root, 'site')
      FileUtils.cp_r(FIXTURE, source)
      guide = File.read(File.join(source, 'guide.md'))
      page_front = "stylesheets: [/assets/css/page.css]\nscripts: [/assets/js/page.js]\nturbo: false\n"
      File.write(File.join(source, 'guide.md'), guide.sub("---\n\n", "#{page_front}---\n\n"))
      overrides = File.join(source, '_extras.yml')
      File.write(overrides, { 'jekyll_vitepress' => THEME }.to_yaml)
      dest = File.join(root, '_site')
      config = Jekyll.configuration(
        'config' => [File.join(source, '_config.yml'), overrides],
        'source' => source, 'destination' => dest, 'quiet' => true, 'disable_disk_cache' => true
      )
      Jekyll::Site.new(config).process
      yield dest
    end
  end
end
