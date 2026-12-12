# Tools to build and test the theme. The checkout is mounted at run time.
FROM ruby:3.4

# libvips draws the social cards; Node runs the linters.
RUN apt-get update \
 && apt-get install -y --no-install-recommends git libvips42 nodejs npm \
 && rm -rf /var/lib/apt/lists/*

ENV BUNDLE_PATH=/usr/local/bundle
