---
title: Frontmatter Reference
nav_order: 2
description: Page-level frontmatter options used by the theme.
---

{% capture vitepress_parity_link %}{% link _reference/vitepress-parity.md %}{% endcapture %}
{% capture extensions_link %}{% link _reference/extensions-to-vitepress.md %}{% endcapture %}

## Layouts

- `layout: default`: standard docs page with sidebar and outline.
- `layout: home`: VitePress-style landing page with hero and feature cards. Sidebar and outline are hidden. This belongs to [VitePress Parity]({{ vitepress_parity_link }}); optional additions beyond VitePress are documented in [Extensions to VitePress]({{ extensions_link }}).

## Home layout keys

The home layout supports a `hero` section and a `features` list:

```yaml
layout: home
hero:
  name: Project Name
  text: Project Tagline
  tagline: Supporting sentence
  image:
    src: /path/to/image.svg
    alt: Logo
    width: 320
    height: 320
  actions:
    - theme: brand
      text: Get Started
      link: /getting-started/
    - theme: alt
      text: GitHub
      link: https://github.com/you/project
features:
  - icon: ⚡
    title: Fast
    details: Feature description
    link_text: Learn more
    link: /getting-started/
```
{: data-title="index.md"}

Action buttons support two themes: `brand` (solid, primary color) and `alt` (outlined, secondary).

An action with `star: true` is the GitHub Star button from `jekyll_vitepress.github_star`, with the live star count, in that position. Use it in place of a plain GitHub action:

```yaml
  actions:
    - theme: brand
      text: Get Started
      link: /getting-started/
    - star: true
```
{: data-title="index.md"}

If the star button is disabled or has no repository, a `star: true` action with a `link` shows as an ordinary button, and one without a `link` is left out.

### The recommended hero

Keep "Get started" in the header (`jekyll_vitepress.nav_cta`) and give the hero one call to action: the install command, large, with a Copy button. Under it, a quiet row shows the Star button (with its count) and the Sponsor button.

```yaml
hero:
  name: Project
  text: What it does, in a few words
  tagline: One or two sentences on why.
  install: bundle add project
```

- `hero.install`: the command, `{ command:, label: }` to name its Copy button for screen readers, or a list of either for several steps, shown in one box with one Copy button that copies every line. Phones wrap a command only between words.
- `hero.download`: for apps, in place of `install`: one install block with a tab for each system, the visitor's own selected. `linux_command` is the Linux tab's command, with Copy. `macos` and `windows` are download addresses for a "Download for Mac" or "Download for Windows" button (`windows_arm` is used on Windows on Arm), and `macos_command` and `windows_command` add a Homebrew or winget line with Copy. Only the systems you set get a tab. `macos_label` and `windows_label` change the buttons' words. `{version}` anywhere in these becomes `version`, or else the site's own version (`jekyll_vitepress.version`, or `current` in `_data/versions.yml`), without a leading "v", so release addresses never need editing by hand. To put the same block elsewhere on a page, for example at its end, keep the keys under another front matter key and include it with an id of its own: `{% raw %}{% include hero_download.html download=page.download id="closing-download" %}{% endraw %}`.
- `hero.install_next`: replaces `install` in the unreleased (Next) build of versioned docs, for example an install from the main branch.
- `hero.note`: a short line under the Star and Sponsor row, in Markdown, such as what an install script does.
- `hero.badges`: one quiet line of small links under the row and the note, separated by dots. Each entry is `gem_downloads` (the `jekyll_vitepress.gem_downloads` link with its live count), a text badge `{ text, value, link, label }`, or an image badge `{ image, link, alt, height }`.
- `hero.sponsor_text`: the hero Sponsor button's words, when `github_sponsor.text` suits the header button but not the hero, for example "Support" there and "Sponsor" here.
- Highlighting: in `hero.name`, `hero.text` and `hero.tagline`, `==words==` marks a highlighted part. It takes the brand colour on a soft brand background in the headline, and brand-coloured italics in the tagline; `--vp-hero-highlight-color` and `--vp-hero-highlight-bg` recolour it.
- `hero.social`: the Star and Sponsor row shows under `install` or `download` when either button is configured; `false` hides it, `true` shows it without them. Star and Sponsor entries in `hero.actions` are left out then, so neither appears twice.
- `hero.align`: a hero with `install` or `download` and no image is centred; `left` keeps it left-aligned, and `center` centres any hero.
- `hero.logo.size`: the logo's height in pixels. In a hero with `install` or `download` the logo is an icon above the name, 88 px tall unless this says otherwise.

An action with `sponsor: true` is a quiet Sponsor button with a heart, linking to `jekyll_vitepress.github_sponsor` or, without one, to the `github:` account in `.github/FUNDING.yml`. Use it in heroes without `install` or `download` (those already show Sponsor in the row under the call to action), after the star; `text` and `link` override its label and address:

```yaml
hero:
  actions:
    - theme: brand
      text: Get started
      link: /getting-started/
    - star: true
    - sponsor: true
```

Feature cards can optionally include `link` and `link_text` to make them clickable.

## Optional page keys

These keys can be set in any page's frontmatter to control theme behavior on a per-page basis:

- `description`: used in `<meta name="description">` and search results.
- `canonical_url`: overrides the page's self-referential canonical URL. A page canonicalized to another URL is omitted from the generated sitemap.
- `image`: social/structured-data image as a path or an object with `path` (or `src`), `alt`, `width`, and `height`.
- `author`: page author as a name or an object with `name`, `url`, and optional `twitter`.
- `lang` or `locale`: overrides the page language, HTML `lang`, and Open Graph locale.
- `robots`: overrides the complete robots directive; `noindex: true` and `nofollow: true` are convenient boolean alternatives.
- `alternates`: language variants, each with `lang` (or `hreflang`) and `url`.
- `date_published`, `date_modified`, or `last_modified_at`: explicit structured-data dates. The sitemap's `lastmod` uses an explicit modification date, or else the last commit that touched the page's source file (build with the full Git history, `fetch-depth: 0` on GitHub Actions). It never uses build-time file timestamps, so a page Git cannot date has no `lastmod`.
- `seo.title`, `seo.description`, `seo.canonical_url`, `seo.image`, `seo.author`, `seo.robots`, `seo.noindex`, `seo.nofollow`, `seo.type`, and `seo.alternates`: grouped forms of the page-level SEO overrides.
- `seo.full_title`: `true` uses the page's title (`seo.title` or `title`) as the whole `<title>`, without the site name appended; a string is the whole `<title>` itself. Use it when the title already names the project, as a home page's often does.
- `seo.share_title` and `seo.share_description`: what link previews show (`og:title`, `twitter:title`, `og:description`, `twitter:description`), when it should differ from the search title and description. They default to the page title and description.
- `seo: false`: disables theme-owned metadata for the page, so a custom head integration can take over.
- `sitemap: false`: omits the URL from `sitemap.xml` without changing its robots directive.
- `llms: false`: excludes the page from both `llms.txt` and `llms-full.txt` without changing normal search indexing.
- `llms_area`: the `llms.areas` id this page belongs to, or `false` to keep it out of the area files while `llms.txt` still links it.
- `stylesheets` and `scripts`: this page's own stylesheets and scripts, loaded after the site's.
- `turbo: false`: links to this page load it in full, for pages whose scripts expect a fresh page.
- `social_card`: `false` for no generated social card (the page uses `seo.image` instead), or `title`, `description` and `label` to change what its card shows.
- `nav_order`: controls sort order within sidebar groups. Lower numbers appear first.
- `parent`: nests the page under another page in the same collection, matched by title.
- `grand_parent`: disambiguates `parent` when the same parent title appears in more than one branch.
- `has_children`: optional compatibility marker for parent pages. Child pages are discovered from their `parent` value.
- `collapsed: true`: renders this page's child branch closed by default, unless the active page is inside it.
- `markdown_styles: false`: renders body content without the `.vp-doc` markdown wrapper styles. Useful for home pages with custom HTML.
- `jekyll_vitepress.auto_title: false`: disables the automatic `<h1>` injection. By default, if a page has a `title` but no `<h1>` in its content, the theme renders one automatically.
- `jekyll_vitepress.footer: false`: hides the global footer on this page.
- `jekyll_vitepress.doc_footer: false`: hides the entire doc footer (prev/next pager, edit link, last updated).
- `jekyll_vitepress.edit_link: false`: hides the edit link for this page only.
- `jekyll_vitepress.last_updated: false`: hides the last-updated timestamp for this page only.
- `jekyll_vitepress.last_updated_at`: manually override the last-updated timestamp instead of using the page's last Git commit date.
- `jekyll_vitepress.prev: false` / `jekyll_vitepress.next: false`: disables one side of the pager navigation.

## SEO example

```yaml
---
title: API Authentication
description: Authenticate API requests with scoped access tokens.
image:
  path: /assets/images/api-auth-card.png
  alt: API authentication flow
  width: 1200
  height: 630
seo:
  type: Article
alternates:
  - lang: en
    url: /api/authentication/
  - lang: de
    url: /de/api/authentifizierung/
  - lang: x-default
    url: /api/authentication/
---
```
{: data-title="page frontmatter"}

## Custom prev / next links

You can override the auto-computed pager links with custom titles and URLs:

```yaml
jekyll_vitepress:
  prev:
    text: Custom previous title
    link: /some/page/
  next:
    text: Custom next title
    link: /another/page/
```
{: data-title="example-page.md"}
