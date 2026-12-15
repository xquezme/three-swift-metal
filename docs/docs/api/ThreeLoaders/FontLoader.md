---
title: "FontLoader"
sidebar_label: "FontLoader"
description: "Loads typeface JSON files and creates a Font."
---

```swift title="Declaration"
public final class FontLoader: Loader
```

Loads typeface JSON files and creates a `Font`.

```js
const loader = new FontLoader();
const font = await loader.loadAsync( 'fonts/helvetiker_regular.typeface.json' );
```

```swift
let loader = FontLoader()
let font = try await loader.loadAsync("fonts/helvetiker_regular.typeface.json")
```

## Nested Types

### FontError

```swift title="Declaration"
public enum FontError: Error, Sendable
```

#### Enumeration Cases

##### invalidData

```swift title="Declaration"
case invalidData
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### load

```swift title="Declaration"
public override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### loadAsync

```swift title="Declaration"
public override func loadAsync(_ url: String, _ onProgress: ((Loader.Progress) -> Void)? = nil) async throws -> Any
```

### parse

```swift title="Declaration"
public override func parse(_ data: Any) -> Any?
```

### parseFont

```swift title="Declaration"
public func parseFont(_ data: Any) throws -> Font
```

Defined in `Sources/ThreeLoaders/Models/FontLoader.swift` and module `ThreeLoaders`.

