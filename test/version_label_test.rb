require_relative 'test_helper'
require 'tmpdir'

class VersionLabelTest < Minitest::Test
  VersionLabel = Jekyll::VitePressTheme::VersionLabel
  FakeSite = Struct.new(:config, :data, :source)

  def site(config: {}, current: 'auto', source: Dir.pwd)
    FakeSite.new(config, { 'versions' => { 'current' => current } }, source)
  end

  def test_auto_value_matches_case_insensitively
    assert VersionLabel.auto_value?('auto')
    assert VersionLabel.auto_value?('AUTO')
    assert VersionLabel.auto_value?(' auto ')
  end

  def test_auto_value_rejects_other_values
    refute VersionLabel.auto_value?('v1.2.3')
    refute VersionLabel.auto_value?(nil)
    refute VersionLabel.auto_value?('')
  end

  # A Next build's {version} names the newest release, never "next".
  def test_next_build_exposes_the_newest_release
    subject = site(config: { 'vitepress_version' => { 'id' => 'next', 'kind' => 'next', 'release' => '0.21.3' } },
                   current: 'next')
    VersionLabel.apply(subject)

    assert_equal '0.21.3', subject.config['jekyll_vitepress_site_version']
  end

  def test_a_label_that_is_not_a_version_is_never_exposed
    %w[next stable main].each do |label|
      subject = site(current: label)
      VersionLabel.apply(subject)

      assert_nil subject.config['jekyll_vitepress_site_version'], label
    end
  end

  def test_a_plain_build_exposes_the_menu_version
    subject = site(current: 'v1.2.3')
    VersionLabel.apply(subject)

    assert_equal '1.2.3', subject.config['jekyll_vitepress_site_version']
  end

  def test_auto_uses_the_configured_literal_version
    subject = site(config: { 'jekyll_vitepress' => { 'version' => { 'value' => '2.0.0' } } })
    VersionLabel.apply(subject)

    assert_equal 'v2.0.0', subject.data['versions']['current']
  end

  def test_configured_literal_tolerates_a_leading_v
    subject = site(config: { 'jekyll_vitepress' => { 'version' => { 'value' => 'v3.1' } } })
    VersionLabel.apply(subject)

    assert_equal 'v3.1', subject.data['versions']['current']
  end

  def test_auto_reads_the_version_from_a_file_relative_to_the_site_source
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, 'lib', 'my_gem'))
      File.write(File.join(dir, 'lib', 'my_gem', 'version.rb'), "module MyGem\n  VERSION = '4.5.6'\nend\n")

      subject = site(
        config: { 'jekyll_vitepress' => { 'version' => { 'file' => 'lib/my_gem/version.rb' } } },
        source: dir
      )
      VersionLabel.apply(subject)

      assert_equal 'v4.5.6', subject.data['versions']['current']
    end
  end

  def test_auto_falls_back_to_the_theme_version_without_configuration
    subject = site
    VersionLabel.apply(subject)

    assert_equal "v#{Jekyll::VitePressTheme::VERSION}", subject.data['versions']['current']
  end

  def test_a_missing_version_file_falls_back_rather_than_raising
    subject = site(config: { 'jekyll_vitepress' => { 'version' => { 'file' => 'nope/version.rb' } } })
    VersionLabel.apply(subject)

    assert_equal "v#{Jekyll::VitePressTheme::VERSION}", subject.data['versions']['current']
  end

  def test_a_non_auto_current_is_left_alone
    subject = site(config: { 'jekyll_vitepress' => { 'version' => { 'value' => '2.0.0' } } }, current: 'next')
    VersionLabel.apply(subject)

    assert_equal 'next', subject.data['versions']['current']
  end

  def test_without_current_the_sites_own_version_labels_the_menu
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, 'lib', 'my_gem'))
      File.write(File.join(dir, 'lib', 'my_gem', 'version.rb'), "module MyGem\n  VERSION = '1.1.1'\nend\n")
      subject = FakeSite.new({ 'jekyll_vitepress' => { 'version' => { 'file' => 'lib/my_gem/version.rb' } } },
                             { 'versions' => { 'items' => [{ 'title' => 'Releases' }] } }, dir)

      VersionLabel.apply(subject)

      assert_equal 'v1.1.1', subject.data['versions']['current']
    end
  end

  def test_without_current_or_a_site_version_nothing_is_set
    subject = FakeSite.new({}, { 'versions' => { 'items' => [] } }, Dir.pwd)

    VersionLabel.apply(subject)

    refute subject.data['versions'].key?('current')
  end
end
