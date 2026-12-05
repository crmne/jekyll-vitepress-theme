# frozen_string_literal: true

require 'tmpdir'
require_relative 'test_helper'

# A site that loads the theme from a checkout (`gem ..., path:`) must not
# inherit the theme repository's own docs settings: its logo, nav and
# version menu. Jekyll skips a theme _config.yml that is a symlink, so the
# docs config lives in docs/_config.yml and the root one links to it.
class ThemeConfigTest < Minitest::Test
  ROOT = File.expand_path('..', __dir__)
  FIXTURE = File.expand_path('fixtures/hero_star_site', __dir__)

  def test_root_config_is_a_symlink_to_the_docs_config
    path = File.join(ROOT, '_config.yml')

    assert File.symlink?(path), '_config.yml must stay a symlink, or every site using the theme by path inherits it'
    assert_equal File.join(ROOT, 'docs', '_config.yml'), File.realpath(path)
  end

  def test_theme_root_has_no_data_folder
    refute File.exist?(File.join(ROOT, '_data')), 'theme _data merges into every site using the theme by path'
  end

  def test_site_using_the_theme_does_not_inherit_its_docs_config
    Dir.mktmpdir('jekyll-vitepress-theme-config') do |destination|
      config = Jekyll.configuration('config' => File.join(FIXTURE, '_config.yml'), 'source' => FIXTURE,
                                    'destination' => destination, 'quiet' => true, 'disable_disk_cache' => true)
      site = Jekyll::Site.new(config)

      assert_equal 'Hero Star Docs', site.config['title']
      assert_nil site.config.dig('jekyll_vitepress', 'versions')
      assert_nil site.config.dig('jekyll_vitepress', 'branding')
      site.read
      refute site.data.key?('versions'), "the theme's docs versions.yml leaked into the site"
    end
  end
end
