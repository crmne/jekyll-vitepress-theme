# frozen_string_literal: true

require 'tmpdir'
require 'fileutils'
require 'yaml'
require_relative 'test_helper'

class LlmsAreasTest < Minitest::Test
  FIXTURE = File.expand_path('fixtures/seo_site', __dir__)

  def test_intro_markdown_links_and_area_files
    llms = {
      'intro' => '_includes/llms_intro.md',
      'markdown_links' => true,
      'areas' => [
        { 'id' => 'guides', 'title' => 'Guides', 'description' => 'How to use it.', 'pages' => ['guide'] },
        { 'id' => 'more', 'title' => 'Everything else', 'description' => 'The rest.' }
      ]
    }
    build(llms) do |dest|
      index = File.read(File.join(dest, 'llms.txt'))
      guides = File.read(File.join(dest, 'llms-guides.txt'))
      more = File.read(File.join(dest, 'llms-more.txt'))

      assert_includes index, "These docs cover Downstream Docs.\n\n## Quick Reference"
      assert_includes index, '- [Guides](https://docs.example.test/manual/llms-guides.txt): How to use it.'
      assert_includes index, '- [Complete documentation](https://docs.example.test/manual/llms-full.txt): Every page in one file.'
      assert_includes index, '[Public Guide](https://docs.example.test/manual/guide.md)'
      refute_includes index, '## Full Documentation'

      assert_match(/\A# Downstream Docs: Guides\n\n> How to use it\.\n/, guides)
      assert_includes guides, 'Canonical URL: https://docs.example.test/manual/guide/'
      refute_includes guides, '# Extra Page'
      assert_includes more, '# Extra Page'
      refute_includes more, '# Downstream Docs\n'
      refute_includes more, '# Left Out'
      refute File.exist?(File.join(dest, 'llms-empty.txt'))
    end
  end

  def test_without_areas_the_index_keeps_its_shape
    build({}) do |dest|
      index = File.read(File.join(dest, 'llms.txt'))
      assert_includes index, '## Full Documentation'
      assert_includes index, '[Public Guide](https://docs.example.test/manual/guide/)'
      assert_empty Dir[File.join(dest, 'llms-*.txt')] - [File.join(dest, 'llms-full.txt')]
    end
  end

  private

  def build(llms)
    Dir.mktmpdir('jekyll-vitepress-llms') do |root|
      source = File.join(root, 'site')
      FileUtils.cp_r(FIXTURE, source)
      FileUtils.mkdir_p(File.join(source, '_includes'))
      File.write(File.join(source, '_includes/llms_intro.md'), "These docs cover {{ site.title }}.\n\n## Quick Reference\n")
      page(source, 'extra', 'Extra Page', '')
      page(source, 'left-out', 'Left Out', "llms_area: false\n")
      overrides = File.join(source, '_llms.yml')
      File.write(overrides, { 'jekyll_vitepress' => { 'llms' => llms } }.to_yaml)
      dest = File.join(root, '_site')
      config = Jekyll.configuration(
        'config' => [File.join(source, '_config.yml'), overrides],
        'source' => source, 'destination' => dest, 'quiet' => true, 'disable_disk_cache' => true
      )
      Jekyll::Site.new(config).process
      yield dest
    end
  end

  def page(source, name, title, extra)
    File.write(File.join(source, "#{name}.md"), <<~MD)
      ---
      title: #{title}
      description: #{title} description.
      permalink: /#{name}/
      #{extra}---

      #{title} body.
    MD
  end
end
