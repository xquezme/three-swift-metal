---
title: "TTFLoader"
sidebar_label: "TTFLoader"
description: "Loads TrueType fonts (.ttf) and converts them into typeface data."
---

```swift title="Declaration"
open class TTFLoader: Loader
```

Loads TrueType fonts (`.ttf`) and converts them into typeface data.

The loader reads the `head`, `maxp`, `hhea`, `hmtx`, `cmap`, `loca`, `glyf`,
`name`, and `post` tables and emits quadratic outline commands per Unicode
character using the same 1000-unit scaling as Three.js. Unicode `cmap`
formats 4 and 12, simple glyphs, and composite glyphs are supported. CFF
(`OTTO`) fonts and font collections are not supported.

```js
const loader = new TTFLoader();
const json = await loader.loadAsync( 'fonts/ttf/kenpixel.ttf' );
const font = new THREE.Font( json );
```

```swift
let loader = TTFLoader()
let font = try await loader.loadAsync("fonts/ttf/kenpixel.ttf") as? TTFFontData
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### reversed

```swift title="Declaration"
public var reversed: Bool = false
```

Whether outline commands are reversed before conversion.

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((TTFFontData) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a TTF file from the given URL.

```js
loader.load( 'font.ttf', ( json ) => console.log( json.glyphs ) );
```

```swift
loader.load("font.ttf") { font in
    print(font.glyphs.count)
}
```

### load (2)

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

Loads a TTF file asynchronously.

```js
const json = await loader.loadAsync( 'font.ttf' );
```

```swift
let font = try await loader.loadAsync("font.ttf") as? TTFFontData
```

### parse

```swift title="Declaration"
public func parse(_ buffer: Data) throws -> TTFFontData
```

Parses TrueType data and returns typeface data.

```js
const json = loader.parse( arraybuffer );
```

```swift
let font = try loader.parse(data)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses TTF data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/TTFLoader.swift` and module `ThreeLoaders`.

