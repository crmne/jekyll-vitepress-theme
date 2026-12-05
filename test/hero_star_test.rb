# frozen_string_literal: true

require 'fileutils'
require 'tmpdir'
require_relative 'test_helper'

class HeroStarTest < Minitest::Test
  FIXTURE = File.expand_path('fixtures/hero_star_site', __dir__)
  HERO_STAR = 'VPButton medium alt VPMetricButton VPMetricButtonGithub VPHeroStar'

  def test_hero_without_a_star_action_has_no_star_button
    build do |pages|
      refute_includes pages.fetch('index'), HERO_STAR
      assert_includes pages.fetch('index'), 'Get started'
    end
  end

  def test_star_action_places_the_star_where_it_stands
    build do |pages|
      swap = pages.fetch('swap')
      assert_equal 1, swap.scan(HERO_STAR).length
      assert_operator swap.index('Get started'), :<, swap.index(HERO_STAR)
      assert_operator swap.index(HERO_STAR), :<, swap.index('After the star')
      assert_includes swap, 'href="https://github.com/you/project"'
      assert_includes swap, 'data-github-star-repo="you/project"'
      assert_includes swap, 'data-github-star-show-count="true"'
      assert_match(%r{<span class="VPMetricButtonCount" data-vp-github-star-count aria-hidden="true" hidden></span>}, swap)
      refute_includes swap, '...</span>'
    end
  end

  def test_star_action_replaces_its_own_link
    build do |pages|
      fallback = pages.fetch('fallback')
      assert_includes fallback, HERO_STAR
      assert_equal 1, fallback.scan('<div class="action">').length
    end
  end

  def test_star_count_known_at_build_time_is_rendered
    build('count' => 4532) do |pages|
      swap = pages.fetch('swap')
      assert_match(%r{data-vp-github-star-count aria-hidden="true">4,532</span>}, swap)
      assert_match(%r{<span class="VPNavBarStarCount" aria-hidden="true">4\.5k</span>}, swap)
    end
  end

  def test_star_count_stored_in_data_is_the_fallback
    site = Struct.new(:config, :data, :source).new(
      { 'jekyll_vitepress' => { 'github_star' => { 'repository' => 'you/project' } } },
      { 'github' => { 'stars' => 11_262, 'as_of' => '2026-12-05' } },
      FIXTURE
    )

    Jekyll::VitepressTheme::GitHubMeta.apply(site)

    assert_equal({ 'value' => 11_262, 'exact' => '11,262', 'compact' => '11.3k' },
                 site.config['jekyll_vitepress_github_star_count'])
  end

  def test_install_hero_has_the_command_then_a_quiet_star_and_sponsor_row
    build({}, 'github_sponsor' => { 'user' => 'someone' }) do |pages|
      install = pages.fetch('install')
      words = %w[bundle add project].map do |word|
        %(<span class="VPHeroInstallWord"><span class="VPHeroInstallSegment">#{word}</span></span>)
      end
      assert_includes install, "<span data-vp-hero-copy-text>#{words.join('&#32;')}</span>"
      assert_includes install, 'class="VPHero is-centered has-cta"'
      assert_includes install, 'data-vp-hero-copy'
      social = install[install.index('<div class="VPHeroSocial">')..]
      assert_includes social, 'class="VPMetricButton VPMetricButtonGithub no-icon"'
      assert_includes social, 'class="VPMetricButton VPMetricButtonSponsor no-icon"'
      assert_operator social.index('VPMetricButtonGithub'), :<, social.index('VPMetricButtonSponsor')
      refute_includes install, 'vpi-social-github" aria-hidden="true"></span>\n    <span class="VPMetricButtonText">Sponsor'
      refute_includes install, 'VPHeroStar'
    end
  end

  def test_install_lines_share_one_copy_button_and_star_actions_do_not_repeat
    build({}, 'github_sponsor' => { 'user' => 'someone' }) do |pages|
      page = pages.fetch('install_lines')
      assert_equal 2, page.scan('<code class="VPHeroInstallCommand">').length
      assert_equal 1, page.scan('data-vp-hero-copy ').length
      assert_includes page, 'aria-label="Copy the init command"'
      assert_includes page, '<span class="VPHeroInstallSegment">--group</span>'
      assert_includes page, 'Read the guide'
      refute_includes page, 'VPHeroStar'
      refute_includes page, 'VPHeroSponsor'
      assert_equal 1, page.scan('VPMetricButtonSponsor no-icon').length
      assert_includes page, 'style="--vp-hero-logo-size: 72px"'
    end
  end

  def test_download_hero_has_a_tab_for_each_system
    build do |pages|
      page = pages.fetch('download')
      assert_includes page, 'class="VPHero has-cta"'
      assert_equal %w[linux macos windows],
                   page.scan(/class="VPHeroDownloadTabInput" type="radio" name="[^"]+" id="[^"]+" value="(\w+)"/).flatten
      assert_match(/value="linux" checked>/, page)
      assert_includes page, 'href="https://example.test/app.dmg">Download for Mac</a>'
      assert_includes page, 'data-arm-href="https://example.test/app-arm64.msi">Download for Windows</a>'
      assert_includes page, '<span class="VPHeroInstallSegment">winget</span>'
      assert_includes page, '<span class="VPHeroInstallSegment">https:/</span><wbr><span class="VPHeroInstallSegment">/</span><wbr>' \
                            '<span class="VPHeroInstallSegment">example.test/</span><wbr><span class="VPHeroInstallSegment">install</span>'
      assert_includes page, '<p class="VPHeroNote">'
      refute_includes page, 'VPHeroDownloadNote'
      assert_operator page.index('class="VPHeroSocial"'), :<, page.index('class="VPHeroNote"')
    end
  end

  def test_download_fills_in_the_version_and_works_outside_the_hero
    build({}, 'version' => { 'value' => 'v3.0.0' }) do |pages|
      page = pages.fetch('download_version')
      assert_includes page, 'href="https://example.test/download/v2.1.0/app-v2.1.0.dmg">Download 2.1.0 for Mac</a>'
      assert_includes page, 'href="https://example.test/download/v2.1.0/app-v2.1.0-x64.msi" ' \
                            'data-arm-href="https://example.test/download/v2.1.0/app-v2.1.0-arm64.msi">'
      assert_includes page, '<span class="VPHeroInstallSegment">2.1.0/</span>'
      assert_includes page, 'id="closing-download-macos"'
      assert_includes page, 'href="https://example.test/download/v3.0.0/app-v3.0.0.dmg">Download for Mac</a>'
      refute_includes page, '{version}'
    end
  end

  # A logo without a size keeps the theme's size: Liquid's logo.size would
  # otherwise be the hash's key count (4px) or the path's length.
  def test_hero_logo_without_a_size_keeps_the_default_size
    build do |pages|
      assert_includes pages.fetch('logo'), '<div class="hero-logo">'
      assert_includes pages.fetch('logo'), 'width="80" height="80"'
      assert_includes pages.fetch('logo_string'), '<div class="hero-logo">'
      refute_includes pages.fetch('logo') + pages.fetch('logo_string'), '--vp-hero-logo-size'
    end
  end

  def test_sponsor_action_sits_after_the_star
    build({}, 'github_sponsor' => { 'user' => 'someone' }) do |pages|
      swap = pages.fetch('swap')
      assert_includes swap, 'VPButton medium alt VPMetricButton VPMetricButtonSponsor VPHeroSponsor'
      assert_includes swap, 'href="https://github.com/sponsors/someone"'
      assert_operator swap.index(HERO_STAR), :<, swap.index('VPHeroSponsor')
    end
  end

  def test_sponsor_action_is_dropped_when_sponsoring_is_off
    build({}, 'github_sponsor' => false) do |pages|
      refute_includes pages.fetch('swap'), 'VPHeroSponsor'
    end
  end

  def test_funding_file_names_the_sponsor_account
    Dir.mktmpdir('jekyll-vitepress-funding') do |root|
      Dir.mkdir(File.join(root, '.git'))
      FileUtils.mkdir_p(File.join(root, '.github'))
      FileUtils.mkdir_p(File.join(root, 'docs'))
      File.write(File.join(root, '.github', 'FUNDING.yml'), "github: [first, second]\npatreon: other\n")

      assert_equal 'first', Jekyll::VitepressTheme::GitHubMeta.funding_github_user(File.join(root, 'docs'))
    end
  end

  def test_star_action_hides_the_count_when_show_count_is_false
    build('show_count' => false) do |pages|
      swap = pages.fetch('swap')
      assert_includes swap, HERO_STAR
      assert_includes swap, 'data-github-star-show-count="false"'
      assert_match(%r{data-vp-github-star-count aria-hidden="true" hidden></span>}, swap)
    end
  end

  def test_star_action_falls_back_to_its_link_when_the_star_is_disabled
    build('enabled' => false) do |pages|
      refute_includes pages.fetch('swap'), HERO_STAR
      # Get started, After the star and the Sponsor button.
      assert_equal 3, pages.fetch('swap').scan('<div class="action">').length
      assert_includes pages.fetch('fallback'), 'href="https://github.com/you/project"'
      refute_includes pages.fetch('fallback'), HERO_STAR
    end
  end

  private

  def build(star = {}, theme = {})
    Dir.mktmpdir('jekyll-vitepress-hero-star') do |destination|
      base = Jekyll.configuration('config' => File.join(FIXTURE, '_config.yml'), 'quiet' => true)
      github_star = base['jekyll_vitepress']['github_star'].merge(star)
      config = Jekyll.configuration(
        'config' => File.join(FIXTURE, '_config.yml'),
        'source' => FIXTURE,
        'destination' => destination,
        'quiet' => true,
        'disable_disk_cache' => true,
        'jekyll_vitepress' => base['jekyll_vitepress'].merge('github_star' => github_star).merge(theme)
      )
      Jekyll::Site.new(config).process
      yield({
        'index' => File.read(File.join(destination, 'index.html')),
        'swap' => File.read(File.join(destination, 'swap', 'index.html')),
        'fallback' => File.read(File.join(destination, 'fallback', 'index.html')),
        'install' => File.read(File.join(destination, 'install', 'index.html')),
        'install_lines' => File.read(File.join(destination, 'install-lines', 'index.html')),
        'download' => File.read(File.join(destination, 'download-hero', 'index.html')),
        'download_version' => File.read(File.join(destination, 'download-version', 'index.html')),
        'logo' => File.read(File.join(destination, 'logo', 'index.html')),
        'logo_string' => File.read(File.join(destination, 'logo-string', 'index.html'))
      })
    end
  end
end
