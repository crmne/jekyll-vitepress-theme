---
layout: home
title: Versioned download hero
permalink: /download-version/
hero:
  name: App
  download:
    version: v2.1.0
    linux_command: curl -fsSL https://example.test/{version}/install | sh
    macos: https://example.test/download/v{version}/app-v{version}.dmg
    macos_label: Download {version} for Mac
    windows: https://example.test/download/v{version}/app-v{version}-x64.msi
    windows_arm: https://example.test/download/v{version}/app-v{version}-arm64.msi
download:
  macos: https://example.test/download/v{version}/app-v{version}.dmg
  windows: https://example.test/download/v{version}/app-v{version}-x64.msi
---

{% include hero_download.html download=page.download id="closing-download" %}
