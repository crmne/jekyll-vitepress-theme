# frozen_string_literal: true

require_relative 'test_helper'

class SeoTest < Minitest::Test
  SEO = Jekyll::VitePressTheme::SEO

  FakeSite = Struct.new(:config, :pages, :collections, :static_files, :source)
  FakeCollection = Struct.new(:label, :docs, :metadata)
  FakeItem = Struct.new(:site, :data, :url, :path, :output_ext, :collection)

  def build_site(overrides = {})
    config = {
      'title' => 'Example Docs',
      'description' => 'Documentation for the example project.',
      'url' => 'https://example.com',
      'baseurl' => '/docs',
      'lang' => 'en-US',
      'logo' => '/logo.png',
      'jekyll_vitepress' => { 'seo' => {} }
    }.merge(overrides)
    FakeSite.new(config, [], {}, [], '/tmp/example')
  end

  def item(site: build_site, data: {}, url: '/guide/', path: '_guides/guide.md', collection: nil)
    FakeItem.new(site, data, url, path, '.html', collection)
  end

  def test_builds_canonical_social_and_schema_metadata
    page = item(data: {
                  'title' => 'Install <em>safely</em>',
                  'description' => 'Set up the project.',
                  'image' => { 'path' => '/card.png', 'alt' => 'Setup card', 'width' => 1200, 'height' => 630 }
                })

    metadata = SEO.metadata_for(page)
    graph = JSON.parse(metadata['json_ld']).fetch('@graph')

    assert_equal 'Install safely | Example Docs', metadata['title']
    assert_equal 'https://example.com/docs/guide/', metadata['canonical_url']
    assert_equal 'https://example.com/docs/card.png', metadata.dig('image', 'url')
    assert_equal 'en_US', metadata['locale']
    assert(graph.any? { |node| node['@type'] == 'WebSite' })
    assert(graph.any? { |node| node['@type'] == 'WebPage' && node['name'] == 'Install safely' })
    assert(graph.any? { |node| node['@type'] == 'BreadcrumbList' })
  end

  def test_metadata_text_is_plain_and_entity_decoded
    assert_equal 'Use API & SDK', SEO.clean_text('Use **API** &amp; [`SDK`](https://example.com)')
  end

  def test_custom_title_template_and_fragment_free_canonical
    page_site = build_site('jekyll_vitepress' => { 'seo' => { 'title_template' => ':site — :page' } })
    page = item(site: page_site, data: {
                  'title' => 'API',
                  'canonical_url' => 'https://canonical.example/api/#section'
                })

    metadata = SEO.metadata_for(page)

    assert_equal 'Example Docs — API', metadata['title']
    assert_equal 'https://canonical.example/api/', metadata['canonical_url']
    refute SEO.sitemap_candidate?(page, metadata)
  end

  def test_article_is_a_separate_main_entity_of_webpage
    page_site = build_site('author' => { 'name' => 'Docs Team' },
                           'jekyll_vitepress' => { 'seo' => { 'page_type' => 'Article' } })
    page = item(site: page_site, data: { 'title' => 'API Guide' })
    graph = JSON.parse(SEO.metadata_for(page)['json_ld']).fetch('@graph')
    webpage = graph.find { |node| node['@type'] == 'WebPage' }
    article = graph.find { |node| node['@type'] == 'Article' }

    assert_equal 'https://example.com/docs/guide/#article', webpage.dig('mainEntity', '@id')
    assert_equal webpage['@id'], article.dig('mainEntityOfPage', '@id')
    assert_equal 'Docs Team', article.dig('author', 'name')
  end

  def test_noindex_pages_and_404_are_excluded_from_sitemap
    noindex = item(data: { 'title' => 'Private', 'noindex' => true })
    not_found = item(data: { 'title' => 'Not found' }, url: '/404.html')

    noindex_metadata = SEO.metadata_for(noindex)
    not_found_metadata = SEO.metadata_for(not_found)

    assert_equal 'noindex,follow', noindex_metadata['robots']
    refute SEO.sitemap_candidate?(noindex, noindex_metadata)
    refute SEO.sitemap_candidate?(not_found, not_found_metadata)
  end

  def test_site_wide_noindex_disables_sitemap_discovery
    page_site = build_site('jekyll_vitepress' => { 'seo' => { 'index' => false } })
    metadata = SEO.metadata_for(item(site: page_site, data: { 'title' => 'Preview' }))

    assert_equal 'noindex,follow', metadata['robots']
    assert_nil metadata['sitemap_url']
    assert_equal "User-agent: *\nDisallow: /\n", SEO.robots_txt(page_site, SEO.config_for(page_site), nil)
  end

  def test_robots_blocks_generated_markdown_duplicates
    page_site = build_site
    robots = SEO.robots_txt(page_site, SEO.config_for(page_site), SEO.absolute_url(page_site, '/'))

    assert_includes robots, "Disallow: /*.md$\n"
    assert_includes robots, "Sitemap: https://example.com/docs/sitemap.xml\n"
  end

  def test_robots_allows_markdown_when_copy_page_is_disabled
    page_site = build_site('jekyll_vitepress' => {
                             'copy_page' => { 'enabled' => false },
                             'seo' => {}
                           })
    robots = SEO.robots_txt(page_site, SEO.config_for(page_site), SEO.absolute_url(page_site, '/'))

    refute_includes robots, '/*.md$'
  end

  def test_nested_documents_generate_nested_breadcrumbs
    page_site = build_site
    collection = FakeCollection.new('guides', [], { 'output' => true })
    parent = item(site: page_site, data: { 'title' => 'Parent' }, url: '/parent/', path: '_guides/parent.md',
                  collection: collection)
    child = item(site: page_site, data: { 'title' => 'Child', 'parent' => 'Parent' }, url: '/child/',
                 path: '_guides/child.md', collection: collection)
    collection.docs.push(parent, child)

    graph = JSON.parse(SEO.metadata_for(child)['json_ld']).fetch('@graph')
    breadcrumb = graph.find { |node| node['@type'] == 'BreadcrumbList' }
    names = breadcrumb.fetch('itemListElement').map { |entry| entry['name'] }

    assert_equal ['Example Docs', 'Parent', 'Child'], names
  end

  def test_json_ld_escapes_script_terminators
    page = item(data: { 'title' => '</script><script>alert(1)</script>' })
    json_ld = SEO.metadata_for(page)['json_ld']
    unsafe_json = SEO.safe_json('value' => '</script>')

    refute_includes json_ld, '</script>'
    assert_includes unsafe_json, '\\u003c/script\\u003e'
    JSON.parse(json_ld)
  end

  def test_sitemap_uses_only_canonical_indexable_urls_and_explicit_dates
    first = item(data: { 'title' => 'A', 'date_modified' => '2026-08-01' }, url: '/a/')
    second = item(data: { 'title' => 'B', 'noindex' => true }, url: '/b/')
    [first, second].each { |page| page.data['_seo'] = SEO.metadata_for(page) }

    sitemap = SEO.sitemap_xml([second, first])

    assert_includes sitemap, '<loc>https://example.com/docs/a/</loc>'
    assert_includes sitemap, '<lastmod>2026-08-01</lastmod>'
    refute_includes sitemap, '/b/'
  end

  def test_verifications_and_language_alternates_use_standard_config
    page_site = build_site(
      'webmaster_verifications' => { 'google' => 'google-token', 'bing' => 'bing-token' },
      'jekyll_vitepress' => { 'seo' => {} }
    )
    page = item(site: page_site, data: {
                  'title' => 'Localized',
                  'lang' => 'de-DE',
                  'alternates' => [{ 'lang' => 'en', 'url' => '/en/guide/' }]
                })

    metadata = SEO.metadata_for(page)

    assert_equal 'de_DE', metadata['locale']
    assert_equal 'https://example.com/docs/en/guide/', metadata.dig('alternates', 0, 'url')
    names = metadata['verifications'].map { |entry| entry['name'] }
    assert_equal %w[google-site-verification msvalidate.01], names
  end

  def test_full_title_true_keeps_the_page_title_whole
    page = item(url: '/', data: { 'seo' => { 'title' => 'Example: docs for everything', 'full_title' => true } })

    metadata = SEO.metadata_for(page)

    assert_equal 'Example: docs for everything', metadata['title']
    assert_equal 'Example: docs for everything', metadata['page_title']
  end

  def test_full_title_string_is_the_whole_title
    page = item(data: { 'title' => 'Install', 'seo' => { 'full_title' => 'Install Example on Linux' } })

    metadata = SEO.metadata_for(page)

    assert_equal 'Install Example on Linux', metadata['title']
    assert_equal 'Install', metadata['page_title']
  end

  def test_without_full_title_the_site_name_is_still_appended
    page = item(data: { 'seo' => { 'title' => 'Example: docs' } })

    assert_equal 'Example: docs | Example Docs', SEO.metadata_for(page)['title']
  end

  def test_share_title_and_description_override_link_previews_only
    page = item(data: {
                  'title' => 'Install',
                  'description' => 'Search description.',
                  'seo' => { 'share_title' => 'Example: install in a minute', 'share_description' => 'For previews.' }
                })

    metadata = SEO.metadata_for(page)

    assert_equal 'Install | Example Docs', metadata['title']
    assert_equal 'Search description.', metadata['description']
    assert_equal 'Example: install in a minute', metadata['share_title']
    assert_equal 'For previews.', metadata['share_description']
  end

  def test_share_fields_default_to_the_page_title_and_description
    page = item(data: { 'title' => 'Install', 'description' => 'Search description.' })

    metadata = SEO.metadata_for(page)

    assert_equal 'Install', metadata['share_title']
    assert_equal 'Search description.', metadata['share_description']
  end

  def test_software_node_on_the_home_page
    software_site = build_site('jekyll_vitepress' => { 'seo' => { 'software' => {
                                 'repository' => 'https://github.com/example/project',
                                 'language' => 'Ruby', 'license' => 'https://opensource.org/licenses/MIT',
                                 'keywords' => %w[docs jekyll]
                               } } })
    home = item(site: software_site, url: '/', data: { 'description' => 'Home description.' })

    graph = JSON.parse(SEO.metadata_for(home)['json_ld']).fetch('@graph')
    software = graph.find { |node| node['@type'] == 'SoftwareSourceCode' }
    webpage = graph.find { |node| node['@type'] == 'WebPage' }

    assert_equal 'Example Docs', software['name']
    assert_equal 'https://example.com/docs/#software', software['@id']
    assert_equal 'https://github.com/example/project', software['codeRepository']
    assert_equal 'Ruby', software['programmingLanguage']
    assert_equal 'docs, jekyll', software['keywords']
    assert_equal 'Home description.', software['description']
    assert_equal({ '@id' => software['@id'] }, webpage['about'])
  end

  def test_software_node_only_on_the_home_page_unless_a_page_asks
    software_site = build_site('jekyll_vitepress' => { 'seo' => { 'software' => { 'language' => 'Ruby' } } })
    guide = item(site: software_site)
    asked = item(site: software_site, data: { 'seo' => { 'software' => { 'name' => 'Plugin', 'type' => 'SoftwareApplication' } } })
    off = item(site: software_site, url: '/', data: { 'seo' => { 'software' => false } })

    types = ->(page) { JSON.parse(SEO.metadata_for(page)['json_ld']).fetch('@graph').map { |node| node['@type'] } }

    refute_includes types.call(guide), 'SoftwareSourceCode'
    assert_includes types.call(asked), 'SoftwareApplication'
    refute_includes types.call(off), 'SoftwareSourceCode'
  end

  def test_no_software_node_without_config
    graph = JSON.parse(SEO.metadata_for(item(url: '/'))['json_ld']).fetch('@graph')

    refute(graph.any? { |node| node['@type'].to_s.start_with?('Software') })
  end

  def test_svg_social_image_falls_back_to_a_raster_one
    svg_site = build_site('logo' => '/logo.svg',
                          'jekyll_vitepress' => { 'seo' => { 'image' => { 'path' => '/card.png', 'width' => 1200 } } })
    page = item(site: svg_site, data: { 'image' => '/page-card.svg' })

    image = SEO.metadata_for(page)['image']

    assert_equal 'https://example.com/docs/card.png', image['url']
    assert_equal 1200, image['width']
  end

  def test_svg_logo_alone_gives_no_social_image
    page = item(site: build_site('logo' => '/assets/logo.SVG?v=2'))

    assert_nil SEO.metadata_for(page)['image']
  end

  def test_publisher_logo_is_the_last_fallback
    publisher_site = build_site('logo' => '/logo.svg',
                                'jekyll_vitepress' => { 'seo' => { 'publisher' => { 'name' => 'Example', 'logo' => '/icon-512.png' } } })

    assert_equal 'https://example.com/docs/icon-512.png', SEO.metadata_for(item(site: publisher_site))['image']['url']
  end

  def test_software_application_fields_for_apps
    app_site = build_site('jekyll_vitepress' => { 'seo' => { 'software' => {
                            'type' => 'SoftwareApplication', 'category' => 'MultimediaApplication',
                            'operating_system' => 'Linux, macOS, Windows', 'version' => '1.2.3',
                            'download_url' => '/download/', 'screenshot' => ['/a.png', '/b.png'],
                            'features' => %w[Fast Native], 'free' => true
                          } } })
    graph = JSON.parse(SEO.metadata_for(item(site: app_site, url: '/'))['json_ld']).fetch('@graph')
    app = graph.find { |node| node['@type'] == 'SoftwareApplication' }

    assert_equal 'MultimediaApplication', app['applicationCategory']
    assert_equal 'Linux, macOS, Windows', app['operatingSystem']
    assert_equal '1.2.3', app['softwareVersion']
    assert_equal 'https://example.com/docs/download/', app['downloadUrl']
    assert_equal ['https://example.com/docs/a.png', 'https://example.com/docs/b.png'], app['screenshot']
    assert_equal %w[Fast Native], app['featureList']
    assert app['isAccessibleForFree']
    assert_equal({ '@type' => 'Offer', 'price' => 0, 'priceCurrency' => 'USD' }, app['offers'])
  end
end
