---
title: "AnimationLoader"
sidebar_label: "AnimationLoader"
description: "Loads animation clips from JSON files."
---

```swift title="Declaration"
open class AnimationLoader: Loader
```

Loads animation clips from JSON files.

The files are loaded through `FileLoader` and parsed with
`AnimationClip.parse(_:)`.

```js
const loader = new THREE.AnimationLoader();
const animations = await loader.loadAsync( 'animations/animation.json' );
```

```swift
let loader = AnimationLoader()
let animations = try await loader.loadAsync("animations/animation.json") as? [AnimationClip]
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: (([AnimationClip]) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading animation clips from the given URL.

```js
loader.load( 'animations/animation.json', ( animations ) => console.log( animations ) );
```

```swift
loader.load("animations/animation.json") { animations in
    print(animations.count)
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

Loads animation clips asynchronously.

```js
const animations = await loader.loadAsync( 'animations/animation.json' );
```

```swift
let animations = try await loader.loadAsync("animations/animation.json") as? [AnimationClip]
```

### parse

```swift title="Declaration"
public func parse(_ json: [[String: Any]]) throws -> [AnimationClip]
```

Parses an array of serialized animation clips.

```js
const animations = loader.parse( json );
```

```swift
let animations = try loader.parse(jsonArray)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses serialized animation clips through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/AnimationLoader.swift` and module `ThreeLoaders`.

