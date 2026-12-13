---
title: Getting Started
nav_order: 2
description: "Set up a Jekyll documentation site with VitePress's design in a few minutes: add the gem, configure the sidebar and run it locally."
seo:
  title: Set up a Jekyll documentation site
---

{% capture vitepress_parity_link %}{% link _reference/vitepress-parity.md %}{% endcapture %}
{% capture extensions_link %}{% link _reference/extensions-to-vitepress.md %}{% endcapture %}

This guide walks you through installing the theme and getting a working documentation site running locally. By the end, you'll have a Jekyll site with VitePress-style navigation, a persistent sidebar, Turbo-powered internal page changes, polished default styling, and optional features beyond baseline VitePress. See [VitePress Parity]({{ vitepress_parity_link }}) and [Extensions to VitePress]({{ extensions_link }}) for the full scope.

## Add the gem

Add the theme to your `Gemfile`:

```ruby
gem "jekyll-vitepress-theme"
```
{: data-title="Gemfile"}

Then install it:

```sh
bundle install
```

## Enable theme and plugin

The gem serves double duty. It provides layouts and assets as a **theme**, and registers Jekyll hooks as a **plugin**. You need to enable both:

```yaml
theme: jekyll-vitepress-theme
plugins:
  - jekyll-vitepress-theme
```
{: data-title="_config.yml"}

Set the production identity used by canonical URLs, structured data, the sitemap, and social cards:

```yaml
title: My Project Docs
description: Learn how to install, configure, and use My Project.
url: https://docs.example.com
lang: en-US
logo: /assets/images/social-card.png
```
{: data-title="_config.yml"}

`url` must be the absolute public origin, without `baseurl`. If the site is published below a path, set that path separately with `baseurl`. The build warns when it cannot produce absolute indexing URLs.

## Define your collections

Jekyll VitePress Theme uses [collections](https://jekyllrb.com/docs/collections/) to organize your documentation into groups. Define them in `_config.yml`:

```yaml
collections:
  guides:
    output: true
    permalink: "/:name/"
  reference:
    output: true
    permalink: "/:name/"

defaults:
  - scope:
      path: ""
    values:
      layout: default
```
{: data-title="_config.yml"}

Each collection becomes a folder (e.g., `_guides/`, `_reference/`) where you place your Markdown files. The `permalink: "/:name/"` setting gives each document a clean URL based on its filename.

## Configure branding and data files

Theme behavior lives in `_config.yml` under `jekyll_vitepress`:

```yaml
jekyll_vitepress:
  branding:
    site_title: My Project
  seo:
    image:
      path: /assets/images/social-card.png
      alt: My Project documentation
      width: 1200
      height: 630
  syntax:
    light_theme: github
    dark_theme: github.dark
```
{: data-title="_config.yml"}

Navigation and sidebar structure live in `_data/` files. The **navigation** defines your top navbar links and maps them to collections (so the correct nav item highlights when viewing pages from those collections):

```yaml
- title: Guide
  url: /getting-started/
  collections: [guides]
- title: Reference
  url: /api-reference/
  collections: [reference]
```
{: data-title="_data/navigation.yml"}

The **sidebar** defines the left-hand navigation groups. Each group pulls its entries from a collection, sorted by `nav_order` frontmatter:

```yaml
- title: Guides
  collection: guides
- title: Reference
  collection: reference
```
{: data-title="_data/sidebar.yml"}

## Create your first page

Create a document inside one of your collection folders:

```markdown
---
title: Introduction
nav_order: 1
---

Welcome to My Project! This is your first documentation page.
```
{: data-title="_guides/introduction.md"}

The `nav_order` value controls the sort order in the sidebar. Lower numbers appear first.

## Run locally

```sh
bundle exec jekyll serve --livereload
```

Open `http://127.0.0.1:4000`. You should see the VitePress-style layout: top nav, sidebar, content area, right outline, local search, and fast doc-to-doc navigation. From there, enable the Jekyll-first extras documented in [Extensions to VitePress]({{ extensions_link }}) as needed.

{% include alert.html type="tip" content="To add a VitePress-style landing page with a hero section and feature cards, set `layout: home` in your `index.md` frontmatter. See [VitePress Parity](/vitepress-parity/) for the mirrored baseline, the [Frontmatter Reference](/frontmatter-reference/) for home layout keys, and [Extensions to VitePress](/extensions-to-vitepress/) for features beyond VitePress." %}
