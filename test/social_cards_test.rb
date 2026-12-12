# frozen_string_literal: true

require 'tmpdir'
require 'fileutils'
require_relative 'test_helper'

class SocialCardsTest < Minitest::Test
  FIXTURE = File.expand_path('fixtures/seo_site', __dir__)

  def setup
    skip 'ruby-vips and libvips are not installed' unless Jekyll::VitePressTheme::SocialCards.vips_available?
  end

  def test_draws_a_card_for_each_page_without_its_own_image
    build(social_cards: { 'home_title' => "Docs for\n==every page==", 'colors' => { 'title' => '#B30000' } }) do |dest, source|
      home = File.read(File.join(dest, 'index.html'))
      guide = File.read(File.join(dest, 'guide', 'index.html'))

      assert_includes home, '<meta property="og:image" content="https://docs.example.test/manual/assets/images/social/index.png">'
      assert_includes guide, '<meta property="og:image" content="https://docs.example.test/manual/assets/images/social/guide.png">'
      assert_includes guide, '<meta property="og:image:alt" content="Public Guide">'

      card = Vips::Image.new_from_file(File.join(dest, 'assets/images/social/guide.png'))
      assert_equal [1200, 630], [card.width, card.height]
      refute File.exist?(File.join(dest, 'assets/images/social/own-image.png'))
      refute File.exist?(File.join(dest, 'assets/images/social/no-card.png'))

      own = File.read(File.join(dest, 'own-image', 'index.html'))
      assert_includes own, 'https://docs.example.test/manual/own.png'
      assert Dir[File.join(source, '.jekyll-cache/social-cards/*.png')].any?
    end
  end

  def test_cards_are_cached_by_content
    build(social_cards: true) do |_dest, source|
      cached = Dir[File.join(source, '.jekyll-cache/social-cards/*.png')]
      times = cached.to_h { |path| [path, File.mtime(path)] }
      process(source, Dir.mktmpdir('cards-again'), social_cards: true)
      again = Dir[File.join(source, '.jekyll-cache/social-cards/*.png')].to_h { |path| [path, File.mtime(path)] }
      assert_equal times, again
    end
  end

  def test_off_unless_asked
    build(social_cards: nil) do |dest, _source|
      refute Dir.exist?(File.join(dest, 'assets/images/social'))
    end
  end

  private

  def build(social_cards:)
    Dir.mktmpdir('jekyll-vitepress-cards') do |root|
      source = File.join(root, 'site')
      FileUtils.cp_r(FIXTURE, source)
      File.write(File.join(source, 'own-image.md'), <<~MD)
        ---
        title: Own Image
        description: A page with its own preview image.
        permalink: /own-image/
        image: /own.png
        ---

        Content.
      MD
      File.write(File.join(source, 'no-card.md'), <<~MD)
        ---
        title: No Card
        description: A page that opts out.
        permalink: /no-card/
        social_card: false
        ---

        Content.
      MD
      dest = File.join(root, '_site')
      process(source, dest, social_cards: social_cards)
      yield dest, source
    end
  end

  def process(source, dest, social_cards:)
    overrides = File.join(source, '_cards.yml')
    seo = { 'title_template' => ':site — :page' }
    seo['social_cards'] = social_cards unless social_cards.nil?
    File.write(overrides, { 'jekyll_vitepress' => { 'seo' => seo } }.to_yaml)
    config = Jekyll.configuration(
      'config' => [File.join(source, '_config.yml'), overrides],
      'source' => source,
      'destination' => dest,
      'quiet' => true,
      'disable_disk_cache' => true
    )
    Jekyll::Site.new(config).process
  end
end
