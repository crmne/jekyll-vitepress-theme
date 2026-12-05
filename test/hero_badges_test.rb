# frozen_string_literal: true

require 'tmpdir'
require_relative 'test_helper'

class HeroBadgesTest < Minitest::Test
  FIXTURE = File.expand_path('fixtures/hero_star_site', __dir__)
  THEME = {
    'github_sponsor' => { 'user' => 'someone', 'text' => 'Support' },
    'gem_downloads' => { 'name' => 'project' }
  }.freeze

  def test_badges_sit_under_the_row_and_the_note
    page = render
    social = page.index('class="VPHeroSocial"')
    assert_operator social, :<, page.index('class="VPHeroNote"')
    assert_operator page.index('class="VPHeroNote"'), :<, page.index('class="VPHeroBadges"')
    assert_includes page, 'data-rubygems-downloads-gem="project"'
    assert_includes page, '<a class="VPHeroBadge" href="https://trendshift.example/1" target="_blank" ' \
                          'rel="noreferrer noopener" aria-label="View trending history: #1 repo of the day">' \
                          'GitHub trending <strong class="VPHeroBadgeValue">#1 repo of the day</strong></a>'
    assert_equal 2, page.scan('<span class="VPHeroBadgesDot" aria-hidden="true">&middot;</span>').length
    assert_includes page, '<a class="VPHeroBadge VPHeroBadgeImage" href="/docs/"><img src="/badge.svg" alt="Docs badge" height="20"></a>'
  end

  def test_hero_text_highlights_marked_words
    page = render
    assert_includes page, '<span class="text">The Ruby <mark class="VPHeroHighlight">AI framework</mark></span>'
    assert_includes page, '<p class="tagline">Build AI features <mark class="VPHeroHighlight">the Ruby way</mark>, together.</p>'
    assert_includes page, '<span class="name clip">Odd == one</span>'
  end

  def test_hero_sponsor_text_overrides_the_header_label
    page = render
    hero = page[page.index('class="VPHeroSocial"')..]
    assert_match(%r{VPMetricButtonSponsor.*?<span class="VPMetricButtonText">Sponsor</span>}m, hero)
    refute_match(%r{<span class="VPMetricButtonText">Support</span>}, hero[0, hero.index('class="VPHeroNote"')])
  end

  def test_install_next_replaces_the_install_in_the_next_build
    assert_includes render, '<span class="VPHeroInstallSegment">project</span></span></span>'
    next_page = render('vitepress_version' => { 'kind' => 'next' })
    assert_includes next_page, '<span class="VPHeroInstallSegment">main</span>'
    refute_includes render, '--branch'
  end

  private

  def render(site = {})
    Dir.mktmpdir('jekyll-vitepress-hero-badges') do |destination|
      base = Jekyll.configuration('config' => File.join(FIXTURE, '_config.yml'), 'quiet' => true)
      config = Jekyll.configuration(
        { 'config' => File.join(FIXTURE, '_config.yml'), 'source' => FIXTURE, 'destination' => destination,
          'quiet' => true, 'disable_disk_cache' => true,
          'jekyll_vitepress' => base['jekyll_vitepress'].merge(THEME) }.merge(site)
      )
      Jekyll::Site.new(config).process
      File.read(File.join(destination, 'badges', 'index.html'))
    end
  end
end
