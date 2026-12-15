---
title: "BVHLoader"
sidebar_label: "BVHLoader"
description: "Loads BVH skeleton and animation files."
---

```swift title="Declaration"
open class BVHLoader: Loader
```

Loads BVH skeleton and animation files.

```js
const loader = new BVHLoader();
const result = await loader.loadAsync( 'models/bvh/pirouette.bvh' );
```

```swift
let loader = BVHLoader()
let result = try await loader.loadAsync("models/bvh/pirouette.bvh") as? BVHLoader.Result
```

## Nested Types

### Result

```swift title="Declaration"
public struct Result
```

The skeleton and animation clip parsed from a BVH file.

#### Properties

##### skeleton

```swift title="Declaration"
public let skeleton: Skeleton
```

The parsed skeleton.

##### clip

```swift title="Declaration"
public let clip: AnimationClip
```

The parsed animation clip.

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### animateBonePositions

```swift title="Declaration"
public var animateBonePositions = true
```

Whether to animate bone positions. Defaults to `true`.

### animateBoneRotations

```swift title="Declaration"
public var animateBoneRotations = true
```

Whether to animate bone rotations. Defaults to `true`.

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((Result) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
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

### parse

```swift title="Declaration"
public func parse(_ text: String) -> Result
```

Parses BVH text into a skeleton and animation clip.

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Defined in `Sources/ThreeLoaders/Models/BVHLoader.swift` and module `ThreeLoaders`.

