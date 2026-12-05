# frozen_string_literal: true

require 'tmpdir'
require_relative 'test_helper'

class NavCtaTest < Minitest::Test
  FIXTURE = File.expand_path('fixtures/hero_star_site', __dir__)

  def test_no_button_without_config
    build(nil) do |html|
      refute_includes html, 'VPNavCta'
    end
  end

  def test_button_in_the_bar_and_the_mobile_menu
    build('text' => 'Get started', 'url' => '/getting-started/') do |html|
      assert_includes html, '<a class="VPNavCta VPNavCtaBar" href="/getting-started/">Get started</a>'
      assert_includes html, '<a class="VPNavCta VPNavCtaScreen" href="/getting-started/">Get started</a>'
      refute_includes html, 'style="--vp-nav-cta'
      assert_operator html.index('VPNavCtaBar'), :<, html.index('VPNavScreen')
    end
  end

  def test_colour_and_aliases
    build('label' => 'Install', 'link' => 'https://example.test/install', 'color' => '#c2410c',
          'text_color' => '#fff') do |html|
      assert_includes html, 'href="https://example.test/install" target="_blank" rel="noreferrer"'
      assert_includes html, 'style="--vp-nav-cta-bg: #c2410c; --vp-nav-cta-text: #fff;"'
      assert_includes html, '>Install</a>'
    end
  end

  def test_disabled_button_is_hidden
    build('text' => 'Get started', 'url' => '/getting-started/', 'enabled' => false) do |html|
      refute_includes html, 'VPNavCta'
    end
  end

  private

  def build(cta)
    Dir.mktmpdir('jekyll-vitepress-nav-cta') do |destination|
      base = Jekyll.configuration('config' => File.join(FIXTURE, '_config.yml'), 'quiet' => true)
      theme = base['jekyll_vitepress'].dup
      cta ? theme['nav_cta'] = cta : theme.delete('nav_cta')
      config = Jekyll.configuration(
        'config' => File.join(FIXTURE, '_config.yml'),
        'source' => FIXTURE,
        'destination' => destination,
        'quiet' => true,
        'disable_disk_cache' => true,
        'jekyll_vitepress' => theme
      )
      Jekyll::Site.new(config).process
      yield File.read(File.join(destination, 'index.html'))
    end
  end
end
