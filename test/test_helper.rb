require 'minitest/autorun'
require_relative '../lib/jekyll-vitepress-theme'

# Builds in tests never call GitHub for star counts.
ENV['JEKYLL_VITEPRESS_OFFLINE'] = '1'
