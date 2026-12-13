---
layout: home
title: Jekyll VitePress Theme
description: "A Jekyll documentation theme with VitePress's design: sidebar, search, dark mode, pages that change without a reload, versions, SEO and llms.txt, from one Ruby gem."
permalink: /
markdown_styles: false
seo:
  title: "Jekyll VitePress Theme: a Jekyll documentation theme with VitePress's design"
  full_title: true
  image:
    path: /docs/assets/home/social-card.png
    alt: "Jekyll VitePress Theme: Ruby Deserves Beautiful Documentation, beside a docs page built with it"
    width: 1200
    height: 630
hero:
  name: Jekyll VitePress Theme
  text: Ruby Deserves Beautiful Documentation
  tagline: Add one gem and your Jekyll docs get the VitePress sidebar, search, outline and dark mode, and pages change without reloading the whole page.
  install: bundle add jekyll-vitepress-theme
  note: '[Compare with VitePress](/vitepress-parity/) · [Coming from Just the Docs?](/coming-from-just-the-docs/) · [Read the story](https://paolino.me/ruby-deserves-beautiful-documentation/){:target="_blank" rel="noreferrer"}'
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
