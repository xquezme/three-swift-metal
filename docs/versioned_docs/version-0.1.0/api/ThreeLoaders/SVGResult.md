---
title: "SVGResult"
sidebar_label: "SVGResult"
description: "The parsed result of an SVG document."
---

```swift title="Declaration"
public struct SVGResult
```

The parsed result of an SVG document.

`paths` contains one `ShapePath` per drawable element with its color, style,
and transform stored in `userData`. `xml` contains the source XML text; a
live DOM is not exposed.

```js
const loader = new SVGLoader();
const data = await loader.loadAsync( 'data/svgSample.svg' );
const paths = data.paths;
```

```swift
let loader = SVGLoader()
let data = try await loader.loadAsync("data/svgSample.svg") as? SVGResult
let paths = data?.paths ?? []
```

## Initializers

### init

```swift title="Declaration"
public init(paths: [ShapePath] = [], xml: String = "")
```

## Properties

### paths

```swift title="Declaration"
public let paths: [ShapePath]
```

The shape paths extracted from drawable SVG elements.

### xml

```swift title="Declaration"
public let xml: String
```

The SVG source XML text.

Defined in `Sources/ThreeLoaders/SVGLoader.swift` and module `ThreeLoaders`.

