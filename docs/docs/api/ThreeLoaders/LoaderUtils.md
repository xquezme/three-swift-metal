---
title: "LoaderUtils"
sidebar_label: "LoaderUtils"
description: "Utility functions shared by asset loaders."
---

```swift title="Declaration"
public enum LoaderUtils: Sendable
```

Utility functions shared by asset loaders.

```js
const base = THREE.LoaderUtils.extractUrlBase( 'models/gltf/scene.glb' );
const path = THREE.LoaderUtils.resolveURL( 'textures/skin.png', base );
```

```swift
let base = LoaderUtils.extractUrlBase("models/gltf/scene.glb")
let path = LoaderUtils.resolveURL("textures/skin.png", base)
```

## Methods

### extractUrlBase

```swift title="Declaration"
public static func extractUrlBase(_ url: String) -> String
```

Extracts the base URL from the given URL.

```js
const base = THREE.LoaderUtils.extractUrlBase( '/path/to/model.glb' );
```

```swift
let base = LoaderUtils.extractUrlBase("/path/to/model.glb")
```

### resolveURL

```swift title="Declaration"
public static func resolveURL(_ url: String, _ path: String) -> String
```

Resolves a relative URL against the given base path.

Absolute URLs, protocol-relative URLs, data URIs, and blob URLs are returned
unchanged. Invalid or empty URLs return an empty string.

```js
const resolved = THREE.LoaderUtils.resolveURL( '/img.png', 'https://example.com/assets/scene.json' );
```

```swift
let resolved = LoaderUtils.resolveURL("/img.png", "https://example.com/assets/scene.json")
```

### decodeText

```swift title="Declaration"
public static func decodeText(_ data: Data, _ mimeType: String = "") -> String
```

Decodes text from binary data using the charset declared in the MIME type.

Browser `TextDecoder` label lookup is replaced with Foundation string
encodings. UTF-8 is used when no charset is declared or the label is unknown.

```js
const text = new TextDecoder( 'utf-8' ).decode( bytes );
```

```swift
let text = LoaderUtils.decodeText(data, "text/plain; charset=utf-8")
```

Defined in `Sources/ThreeLoaders/Utilities/LoaderUtils.swift` and module `ThreeLoaders`.

