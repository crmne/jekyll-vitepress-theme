---
title: Configuration Reference
nav_order: 1
description: Complete `jekyll_vitepress` and `_data/*` reference with practical examples.
---

This theme follows a Jekyll-native split:

- Behavior and rendering options in `_config.yml` under `jekyll_vitepress`
- Navigation/social/version/sidebar content in `_data/*.yml`

{% capture vitepress_parity_link %}{% link _reference/vitepress-parity.md %}{% endcapture %}
{% capture extensions_link %}{% link _reference/extensions-to-vitepress.md %}{% endcapture %}
For parity notes compared to VitePress core, see [VitePress Parity]({{ vitepress_parity_link }}). For optional extras, see [Extensions to VitePress]({{ extensions_link }}).

## Minimal setup

```yaml
jekyll_vitepress:
  branding:
    site_title: My Docs
```
{: data-title="_config.yml"}

```yaml
- title: Guide
  url: /getting-started/
  collections: [introduction, core_features, advanced]
```
{: data-title="_data/navigation.yml"}

```yaml
- title: Getting Started
  collection: introduction
```
{: data-title="_data/sidebar.yml"}

## `_config.yml` (`jekyll_vitepress`)

### Branding

- `branding.site_title`
- `branding.logo.default`
- `branding.logo.light`
- `branding.logo.dark`
- `branding.logo.alt`
- `branding.logo.width`
- `branding.logo.height`

```yaml
jekyll_vitepress:
  branding:
    site_title: My Project
    logo:
      default: /assets/images/logo.svg
      light: /assets/images/logo-light.svg
      dark: /assets/images/logo-dark.svg
      alt: My Project
      width: 24
      height: 24
```
{: data-title="_config.yml"}

The browser tab uses the logo unless you give `branding.favicon`, the full set of icons: `svg`, `png` (a path, or `path` and `sizes`), `ico`, `apple_touch_icon`, `manifest` and `app_title` (the name iOS shows under a saved icon).

```yaml
jekyll_vitepress:
  branding:
    favicon:
      svg: /assets/images/logo.svg
      png: { path: /assets/images/favicon-96x96.png, sizes: 96x96 }
      ico: /assets/images/favicon.ico
      apple_touch_icon: /assets/images/apple-touch-icon.png
      manifest: /assets/images/site.webmanifest
      app_title: My Project
```
{: data-title="_config.yml"}

### Typography and Tokens

- `typography.body_font_family`
- `typography.code_font_family`
- `typography.heading_font_family` (defaults to the body font; used for the headings of every page)
- `typography.google_fonts_url` (unset: the bundled Inter, served with the site and preloaded; a URL: that Google Fonts stylesheet; `false`: no web font)
- `typography.fonts`: fonts you serve yourself. Each has a `family`, a `src`, a `weight` (a number, or a range such as `400 700` for a variable font), and optionally `style`, `format` (defaults to `woff2`) and `preload: true` for the fonts the first screen needs. The theme writes their `@font-face` rules.
- `tokens.light`
- `tokens.dark`

```yaml
jekyll_vitepress:
  typography:
    body_font_family: "'Inter', ui-sans-serif, system-ui, sans-serif"
    code_font_family: "'JetBrains Mono', ui-monospace, monospace"
    heading_font_family: "'Space Grotesk', 'Inter', sans-serif"
    fonts:
      - { family: Space Grotesk, src: /assets/fonts/space-grotesk-latin.woff2, weight: 500 700, preload: true }
      - { family: JetBrains Mono, src: /assets/fonts/jetbrains-mono-latin.woff2, weight: 100 800 }
  tokens:
    light:
      --vp-c-brand-1: "#3451b2"
      --vp-c-brand-2: "#3a5ccc"
    dark:
      --vp-c-brand-1: "#a8b1ff"
      --vp-c-brand-2: "#bac2ff"
```
{: data-title="_config.yml"}

### Syntax Highlighting (Rouge)

- `syntax.light_theme`
- `syntax.dark_theme`

These values map directly to installed Rouge theme names.

```yaml
jekyll_vitepress:
  syntax:
    light_theme: github
    dark_theme: github.dark
```
{: data-title="_config.yml"}

### SEO and Discovery

Core SEO is enabled by default. The theme generates page metadata, Open Graph and Twitter cards, JSON-LD, `sitemap.xml`, and `robots.txt` without `jekyll-seo-tag` or `jekyll-sitemap`.

- `seo.enabled` (defaults to `true`; `false` disables the theme's SEO output)
- `seo.index` (defaults to `true`; `false` emits site-wide `noindex` and disallows crawling)
- `seo.title_separator` (defaults to ` | `)
- `seo.title_template` (optional; supports `:page` and `:site`)
- `seo.robots` (default indexable-page directive)
- `seo.image.path`, `alt`, `width`, `height` (default social and structured-data image; use a 1200 x 630 PNG or JPEG. Link previews don't show SVG, so an SVG image is skipped with a build warning and the next one is used: the page's image, then `seo.image`, then `logo`, then `seo.publisher.logo`)
- `seo.page_type` (defaults to `WebPage`; article-style documentation may use `Article`)
- `seo.publisher.type` (`Organization` or `Person`), `name`, `url`, `logo`, `same_as`
- `seo.schema.enabled` (defaults to `true`)
- `seo.software` (optional): adds a `SoftwareSourceCode` node about your project to the home page's JSON-LD. Keys: `name` (defaults to the site title), `description` (defaults to the page description), `repository`, `language`, `runtime`, `license`, `version`, `keywords` (a list or a string), `same_as`, and `type`. Apps set `type: SoftwareApplication` with `category` (applicationCategory), `operating_system`, `download_url`, `screenshot` (one or a list), `features` (featureList) and `free: true` (isAccessibleForFree and an Offer at price 0), or `price` and `currency`. A page's own `seo.software` adds or changes it there; `seo.software: false` leaves it out.
- `seo.sitemap` and `seo.robots_txt` (both default to `true`)
- `seo.robots_txt_rules` (optional extra literal rules)
- `seo.index_versions` (defaults to `false`; `true` lets search engines index `/next/` and older versions built by `jekyll-vitepress build`, which are otherwise `noindex` and left out of the sitemaps)

```yaml
title: My Project Docs
description: Install, configure, and use My Project.
url: https://docs.example.com
baseurl: ""
lang: en-US
author:
  name: Your Name
  url: https://example.com

jekyll_vitepress:
  seo:
    page_type: Article
    title_template: ":page | :site"
    image:
      path: /assets/images/social-card.png
      alt: My Project documentation
      width: 1200
      height: 630
    publisher:
      type: Organization
      name: My Project
      url: https://example.com
      logo: /assets/images/logo.png
      same_as:
        - https://github.com/example/project
```
{: data-title="_config.yml"}

The theme also understands the standard Jekyll `twitter`, `facebook`, `webmaster_verifications`, `author`, `locale`, and `logo` keys. A source `sitemap.xml` or `robots.txt` takes precedence over generated output. `seo: false` in page frontmatter disables all theme metadata for that page, which is useful when a custom head include owns it instead.

### Social Cards

`seo.social_cards` draws a 1200×630 link preview image for every page that has a title and no image of its own. Each card shows the page title, its description, the sidebar group it sits in, its address and your logo, in your site's colours. A page's own `image` (or `seo.image`) still wins, and `social_card: false` in a page's frontmatter skips it. A page can also give its card a `social_card.title`, `description` or `label` (`false` for none); otherwise the card uses the page's `seo.share_description`, then its `description`. Cards are written to `/assets/images/social/` and cached in `.jekyll-cache/social-cards/`, so a build only draws the cards whose content changed.

Drawing needs libvips and the `ruby-vips` gem: add `gem "ruby-vips"` to your Gemfile and install libvips (`apt-get install libvips42`, `brew install vips`). Without them the build warns and uses `seo.image` as before.

- `seo.social_cards: true` turns them on with the defaults
- `logo` (defaults to `branding.logo.light`, then `branding.logo.default`, then `logo`; SVG or PNG; `false` for none) and `logo_height` (defaults to `60`)
- `home_title`: the home page card's headline instead of its title. Wrap words in `==` to highlight them, and start a new line with a line break.
- `colors`: `background`, `grid`, `title`, `heading`, `text`, `muted`, `label`, `highlight`, `bar_start`, `bar_end`, as hex. They default to your `tokens.light` colours (`--vp-c-bg`, `--vp-c-divider`, `--vp-c-brand-1`, `--vp-c-text-1`, and so on), then to VitePress's.
- `fonts`: `title`, `headline`, `text`, `label` and `code`, each a `name` and, for a font that isn't installed, the `file` it comes from. The defaults are Inter, which the theme ships, and the system monospace for the address.
- `output` (defaults to `assets/images/social`)

```yaml
jekyll_vitepress:
  seo:
    social_cards:
      home_title: "The\n==Ruby AI framework=="
      colors:
        bar_start: "#e24a2f"
        bar_end: "#9f1406"
      fonts:
        title:
          name: Lora SemiBold
          file: assets/fonts/Lora-SemiBold.ttf
```
{: data-title="_config.yml"}

### LLM Discovery

The theme generates two AI-readable files without an additional plugin:

- `/llms.txt`: a concise index grouped in sidebar/collection order, with canonical URLs and page descriptions
- `/llms-full.txt`: the complete Markdown content of every eligible page in one file

Redirects, `404` pages, `noindex` pages, and pages canonicalized to another URL are excluded. A page can be excluded independently with `llms: false`. Source files named `llms.txt` or `llms-full.txt` override the corresponding generated output.

- `llms.enabled` (defaults to `true`)
- `llms.full` (defaults to `true`; set to `false` to omit `llms-full.txt`)
- `llms.title` and `llms.description` (default to the site values)
- `llms.details` (optional introductory Markdown without headings)
- `llms.intro` (optional Markdown placed right after the title, or the path of a file that holds it, such as `_includes/llms_intro.md`; Liquid in it is rendered, so it can name the release or show a quick reference with headings)
- `llms.markdown_links` (defaults to `false`; `true` links each page's Markdown copy, `/guide.md`, instead of its HTML, for agents that read Markdown best)
- `llms.areas` (optional; splits the full text into one `llms-<id>.txt` file per area, each listed in `llms.txt`, so an agent can read one area at a time. Give a list, or the name of a data file that holds it)
- `llms.inline_limit` (defaults to `100000`; a page longer than this many characters is linked from its area file instead of copied in)

Each area has an `id`, a `title`, a `description`, and the pages it holds: `pages` lists file names and `collections` lists collections. A page goes to the area its `llms_area` frontmatter names, else to the first area that lists it, else to the last area. The home page and pages with `llms_area: false`, such as a long catalogue, stay out of the area files but keep their link in `llms.txt`.

```yaml
jekyll_vitepress:
  llms:
    enabled: true
    full: true
    details: >-
      Start with the installation and API reference sections.
    intro: _includes/llms_intro.md
    markdown_links: true
    areas:
      - id: guides
        title: Guides
        description: Installation, configuration and everyday use.
        collections: [guides]
      - id: reference
        title: Reference
        description: Every option and command.
        collections: [reference]
```
{: data-title="_config.yml"}

`llms.txt` is an emerging convention intended to help agents find authoritative documentation at inference time; it is not a search-ranking control or a replacement for `robots.txt` and `sitemap.xml`.

### Stylesheets, Scripts and Analytics

- `stylesheets`: stylesheets every page loads after the theme's, as paths in your site or full URLs
- `scripts`: scripts every page loads, deferred
- `analytics.plausible`: the address of your [Plausible](https://plausible.io) script, which the theme loads and starts on every page

A page loads its own with `stylesheets` and `scripts` in its frontmatter, so a home page or a catalogue brings its styles only where they're used. A page whose scripts must run on a fresh page sets `turbo: false`, and links to it then load it in full instead of swapping it in.

```yaml
jekyll_vitepress:
  stylesheets: [/assets/css/site.css]
  scripts: [/assets/js/site.js]
  analytics:
    plausible: https://plausible.io/js/pa-XXXXXXXX.js
```
{: data-title="_config.yml"}

```yaml
---
layout: home
stylesheets: [/assets/css/home.css]
scripts: [/assets/js/home.js]
---
```
{: data-title="index.md"}

### Footer and Doc Footer

- `footer.enabled`
- `footer.show_on_docs` (defaults to `false`; footer only shows on home page unless set to `true`)
- `footer.message`
- `footer.brands`: logo links shown after the message, each with a `name`, a `url`, a `logo` (a path or URL, or `light` and `dark`) and an optional `height` in pixels (defaults to 32)
- `footer.more`: a closing text link after the brands: `text` (defaults to "and more"), `url` and an optional `label` for screen readers
- `footer.copyright` (with `built_with`, it starts the "Docs built with" line)
- `footer.built_with: true` adds "Docs built with Jekyll VitePress"
- `doc_footer.enabled`
- `doc_footer.previous_label`
- `doc_footer.next_label`

```yaml
jekyll_vitepress:
  footer:
    enabled: true
    message: Released under the MIT License.
    copyright: © 2026-present You
    show_on_docs: false
    brands:
      - name: My Product
        url: https://product.example.com
        logo: { light: /assets/images/product.svg, dark: /assets/images/product-dark.svg }
        height: 32
    more: { text: and more, url: https://example.com/projects }
    built_with: true
  doc_footer:
    enabled: true
    previous_label: Previous page
    next_label: Next page
```
{: data-title="_config.yml"}

### Edit Link, Last Updated, GitHub Star, GitHub Sponsor, and Gem Downloads

- `edit_link.enabled`
- `edit_link.pattern`
- `edit_link.text`
- `last_updated.enabled`
- `last_updated.text`
- `last_updated.format` (`vitepress` for browser-local VitePress-style formatting, or a Jekyll strftime string)
- `github_star.enabled`
- `github_star.repository` (`owner/repo`)
- `github_star.text`
- `github_star.show_count`
- `github_star.count` (optional): a star count to show when it can't be read. The build reads the count from GitHub once (set `GITHUB_TOKEN` in CI so GitHub's rate limit doesn't apply) and bakes it into the page; browsers update it when GitHub answers. If the build can't read it, a count kept in `_data/github.yml` (`stars: 11262`) is used. With none of these, the button reads "Star" with no number, never "Star ...". The reusable `publish-docs.yml` workflow passes `GITHUB_TOKEN` to the build.
- `github_star.fetch_count` (defaults to `true`): `false` skips the build-time read. `JEKYLL_VITEPRESS_OFFLINE=1` skips it for one build.
- The count the build found is `site.jekyll_vitepress_github_star_count` for custom heroes: `value` (11262), `exact` ("11,262") and `compact` ("11.3k"), or `nil` when there is none. Put it in the button's count element so the browser's live count replaces it.
- `github_sponsor.enabled`
- `github_sponsor.user` (GitHub Sponsors account name)
- `github_sponsor.url` (optional custom sponsorship URL)
- Without `github_sponsor.user` or `url`, Sponsor buttons link to the first `github:` account in `.github/FUNDING.yml`, found in the site folder or a folder above it in the repository. The navbar button still needs `github_sponsor` set; `github_sponsor: false` turns the fallback off.
- `github_sponsor.text`
- `github_sponsor.label`
- `gem_downloads.enabled`
- `gem_downloads.name` or `gem_downloads.gem`
- `gem_downloads.url` (optional custom downloads URL)
- `gem_downloads.text`
- `gem_downloads.label`
- `gem_downloads.show_count`

```yaml
jekyll_vitepress:
  edit_link:
    enabled: true
    pattern: "https://github.com/you/project/edit/main/docs/:path"
    text: Edit this page on GitHub
  last_updated:
    enabled: true
    text: Last updated
    format: vitepress
  github_star:
    enabled: true
    repository: you/project
    text: Star
    show_count: true
  github_sponsor:
    enabled: true
    user: you
    text: Sponsor
  gem_downloads:
    enabled: true
    name: your_gem
    text: Gem downloads
    url: https://rubygems.org/gems/your_gem
    label: View gem downloads
    show_count: true
```
{: data-title="_config.yml"}

If `github_sponsor.url` is omitted, the theme links to `https://github.com/sponsors/:user`.
If `gem_downloads.url` is omitted, the page-level downloads include links to `https://rubygems.org/gems/:name`.
The last-updated date is the time of the last commit that touched the page's source file, read from Git once per build. A file that is untracked, has uncommitted changes, or lives outside a Git repository uses its file modification time, so a local preview shows the page you are editing as just updated. A moved or renamed page reports the commit that moved it. Set `jekyll_vitepress.last_updated_at` in a page's frontmatter to pin a date.

CI checkouts are often shallow, which hides older history. In a shallow clone, pages whose last change is older than the fetched history use their file modification time, which is the checkout time, and the build prints a warning. Fetch the full history so every page gets its real date. With GitHub Actions:

```yaml
- uses: actions/checkout@v6
  with:
    fetch-depth: 0
```
{: data-title=".github/workflows/docs.yml"}

If `last_updated.format` is `vitepress`, the static fallback is replaced in the browser using `Intl.DateTimeFormat` with medium date and medium time, matching VitePress. Use a Jekyll strftime string such as `"%b %-d, %Y, %-I:%M:%S %p"` for a static custom format.

### Copy Page

- `copy_page.enabled` (defaults to `true`)

Copy page adds a split button to each doc page header. The main button copies the page as Markdown, with Liquid rendered and any HTML from the page or its includes converted to Markdown. The dropdown includes a "View as Markdown" link that opens the page as a plain `.md` file (generated alongside the HTML at build time). The link is marked `nofollow`, and the generated `robots.txt` excludes `.md` files so search engines favor the canonical HTML pages.

To disable:

```yaml
jekyll_vitepress:
  copy_page:
    enabled: false
```
{: data-title="_config.yml"}

Per-page disable via frontmatter:

```yaml
jekyll_vitepress:
  copy_page: false
```
{: data-title="page frontmatter"}

### Labels and Behavior

- `labels.outline`
- `labels.sidebar_menu`
- `labels.return_to_top`
- `labels.skip_to_content`
- `labels.appearance_menu`
- `labels.switch_to_dark`
- `labels.switch_to_light`
- `labels.version_banner_next`, `labels.version_banner_older`, and
  `labels.version_banner_link` (see [Banner text](/deployment/#banner-text))
- `behavior.scroll_offset`

```yaml
jekyll_vitepress:
  labels:
    outline: On this page
    sidebar_menu: Menu
    return_to_top: Return to top
    skip_to_content: Skip to content
    appearance_menu: Appearance
    switch_to_dark: Switch to dark theme
    switch_to_light: Switch to light theme
  behavior:
    scroll_offset: 134
```
{: data-title="_config.yml"}

### Versions and Build Hooks

`versions` publishes the latest release at `/`, the default branch at
`/next/`, and any older major versions you keep. `build` runs commands around
each build. Both are used by `jekyll-vitepress build`; see
[Deployment](/deployment/) for every key.

```yaml
jekyll_vitepress:
  versions:
    next: true
    keep:
      - major: 1
        redirect_missing: true
  build:
    after_build: bin/build-api-docs
```
{: data-title="_config.yml"}

## `_data` files

### Navigation (`_data/navigation.yml`)

Top navbar links:

```yaml
- title: Guide
  url: /what-is-jekyll-vitepress-theme/
  collections: [introduction, core_features, advanced]
- title: Reference
  url: /configuration-reference/
  collections: [reference]
```
{: data-title="_data/navigation.yml"}

#### Header call to action

One button at the end of the top navbar links, and at the top of the mobile
menu. It uses the brand colour unless you give it one:

```yaml
jekyll_vitepress:
  nav_cta:
    text: Get started
    url: /getting-started/
    color: "#c2410c"      # optional; defaults to --vp-c-brand-1
    text_color: "#ffffff" # optional
```
{: data-title="_config.yml"}

`label` and `link` work as aliases for `text` and `url`. External URLs open in
a new tab, like other theme links; set `target` or `rel` to change that.
`enabled: false` hides it.

### Sidebar (`_data/sidebar.yml`)

Collection-driven sidebar groups:

```yaml
- title: Introduction
  collection: introduction
- title: Core Features
  collection: core_features
- title: Advanced
  collection: advanced
- title: Reference
  collection: reference
```
{: data-title="_data/sidebar.yml"}

Within each collection, page frontmatter controls hierarchy:

```yaml
---
title: Tools
nav_order: 2
has_children: true
---
```

```yaml
---
title: Tool Parameters
parent: Tools
nav_order: 1
---
```

The theme supports nested items using `parent`, optional `grand_parent`, and `nav_order`, matching common Jekyll documentation conventions while rendering a VitePress-style sidebar tree. Set `collapsed: true` on a parent page to close that branch by default.

### Social links (`_data/social_links.yml`)

- `icon`: built-in icon slug
- `url`: link target
- `label`: aria label
- `icon_svg`: optional custom inline SVG

```yaml
- icon: github
  url: https://github.com/you/project
  label: GitHub
- icon: x
  url: https://x.com/you
  label: X
- icon: custom
  url: https://bsky.app/profile/you
  label: Bluesky
  icon_svg: '<svg role="img" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg"><path d="M12 11.388c0-.756 1.676-3.35 3.43-4.594 2.296-1.627 3.726-1.348 4.3-.225.672 1.316-.53 4.77-2.257 6.48-.958.949-1.786 1.433-2.84 1.356-.67-.05-1.167-.35-1.586-.824-.49-.554-.732-1.346-1.047-2.193-.315.847-.557 1.64-1.047 2.193-.419.474-.916.775-1.586.824-1.054.077-1.882-.407-2.84-1.356C5.8 11.339 4.6 7.885 5.271 6.57c.574-1.124 2.004-1.402 4.3.225 1.754 1.243 3.43 3.838 3.43 4.594Z"/></svg>'
```
{: data-title="_data/social_links.yml"}

Built-in icon slugs are:
`github`, `gitlab`, `bitbucket`, `discord`, `slack`, `x`, `twitter`,
`mastodon`, `linkedin`, `youtube`, `facebook`, `instagram`, `reddit`,
`bluesky`, `telegram`, `twitch`, `npm`, `medium`, `devdotto`, `dribbble`,
`stackoverflow`, `rss`, and `blog` (alias of `rss`).

### Versions (`_data/versions.yml`)

With [versioned docs](/deployment/#versioned-docs), `jekyll-vitepress build`
fills in the version selector itself, and keeps any external links from this
file, such as a changelog:

```yaml
items:
  - title: Changelog
    url: https://github.com/you/project/releases
    external: true
```
{: data-title="_data/versions.yml"}

Without versioned docs, this file drives the selector on its own:

```yaml
current: auto
items:
  - id: v2.0.0
    title: v2.0.0 (latest)
    url: /
  - title: Changelog
    url: https://github.com/you/project/releases
    external: true
```
{: data-title="_data/versions.yml"}

`current: auto` resolves to the version set under `jekyll_vitepress.version`
(a `value`, or a `file` holding `VERSION = '...'`), and otherwise to the
theme's own version.

## Theme hooks (Jekyll include overrides)

Use these optional include files to inject custom markup without forking layouts:

- `_includes/jekyll_vitepress/head_end.html`
- `_includes/jekyll_vitepress/doc_footer_end.html`
- `_includes/jekyll_vitepress/layout_end.html`

If the files are absent in your site, the theme's empty defaults are used.

```html
<div class="my-doc-footer">
  Need help? <a href="/support/">Contact support</a>.
</div>
```
{: data-title="_includes/jekyll_vitepress/doc_footer_end.html"}
