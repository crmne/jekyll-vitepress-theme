---
layout: home
title: Jekyll VitePress Theme
description: "A Ruby gem that gives Jekyll docs the VitePress look: sidebar, search, dark mode, pages that change without a reload, SEO and llms.txt."
permalink: /
markdown_styles: false
seo:
  title: Jekyll Documentation Theme
  image:
    path: /docs/assets/home/social-card.png
    alt: "Jekyll VitePress Theme: Ruby Deserves Beautiful Documentation, beside a docs page built with it"
    width: 1200
    height: 630
hero:
  name: Jekyll VitePress Theme
  text: Ruby Deserves Beautiful Documentation
  tagline: Add one gem and your Jekyll docs get the VitePress sidebar, search, outline and dark mode, and pages change without reloading the whole page.
  actions:
    - theme: brand
      text: Get started
      link: /getting-started/
    - theme: alt
      text: Compare with VitePress
      link: /vitepress-parity/
    - star: true
---

{::nomarkdown}
{% include jvp/home_top.html %}
{:/nomarkdown}

<section class="jvp-sec jvp-code vp-doc" markdown="1">

<h2 id="three-files">Three files, then publish</h2>

<p class="jvp-lede">Everything lives in files Jekyll already reads. There is no app to build and no second config format.</p>

```ruby
gem "jekyll-vitepress-theme"
```
{: data-title="Gemfile"}

```yaml
theme: jekyll-vitepress-theme
plugins:
  - jekyll-vitepress-theme

jekyll_vitepress:
  branding:
    site_title: My Docs
```
{: data-title="_config.yml"}

```yaml
- title: Guide
  collection: guides
```
{: data-title="_data/sidebar.yml"}

```sh
bundle exec jekyll serve --livereload
```

</section>

{::nomarkdown}
{% include jvp/home_bottom.html %}
{:/nomarkdown}
