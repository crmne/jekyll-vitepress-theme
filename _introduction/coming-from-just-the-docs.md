---
title: Coming from Just the Docs
nav_order: 5
description: "A Just the Docs alternative with VitePress's design: your callouts, labels and nav_order, parent and has_children front matter carry over, and you gain an outline, page changes without reloads, versions and llms.txt."
seo:
  title: A Just the Docs alternative with VitePress's design
---

[Just the Docs](https://just-the-docs.com) is the Jekyll documentation theme most sites start with: built-in search, nested navigation, callouts, colour schemes and a build that runs on GitHub Pages without plugins. Jekyll VitePress Theme gives the same kind of site [VitePress](https://vitepress.dev)'s design and reading experience, and keeps the Markdown you already wrote working.

## What carries over

- **Callouts.** `{: .note }`, `{: .warning }` and the rest render as VitePress-style custom blocks, written exactly as before. See [Callouts, Labels, and Buttons]({% link _core_features/callouts-labels-buttons.md %}).
- **Labels.** `{: .label .label-green }` and the other colours render as badges.
- **Navigation front matter.** `nav_order`, `parent`, `grand_parent` and `has_children` build the sidebar tree, so your pages keep their order and nesting. See [Nested Sidebar Items]({% link _core_features/nested-sidebar-items.md %}).
- **Kramdown and Liquid.** Pages are still plain Jekyll: the same Markdown, includes and data files.

Site settings move to the theme's `jekyll_vitepress:` block and `_data/navigation.yml` and `_data/sidebar.yml`. The [Configuration Reference]({% link _reference/configuration-reference.md %}) lists them all.

## What you gain

- **VitePress's layout**: top navigation, a sidebar grouped by collection, and an "On this page" outline that follows your scroll.
- **Page changes without reloads.** Turbo swaps the page content while the navigation and sidebar stay in place.
- **Dark mode with a switch** that follows the reader's system setting.
- **Versions**: the latest release at the root, the default branch at `/next/`, and older major versions kept online, with a version menu. See [Deployment]({% link _advanced/deployment.md %}).
- **llms.txt**, `llms-full.txt` and a Markdown copy of every page, with Copy page and View as Markdown buttons.
- **SEO built in**: canonical links, Open Graph cards, JSON-LD, a sitemap, and a drawn social card for every page. See [SEO and Discovery]({% link _advanced/seo-and-discovery.md %}).
- **Project buttons**: GitHub stars, sponsors and gem downloads, in the hero or on any page.

## What to know first

Jekyll VitePress Theme is a theme and a plugin, so GitHub Pages' classic branch build can't run it: build with GitHub Actions instead, as the theme's [reusable workflow]({% link _advanced/deployment.md %}) does. Set the repository's Pages source to GitHub Actions and the rest is one workflow file.

[Getting Started]({% link _introduction/getting-started.md %}) sets up a site in a few minutes.
