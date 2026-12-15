---
title: "VRMLLoader"
sidebar_label: "VRMLLoader"
description: "Loads VRML 2.0 scene geometry into a scene graph group."
---

```swift title="Declaration"
open class VRMLLoader: Loader
```

Loads VRML 2.0 scene geometry into a scene graph group.

```js
const loader = new VRMLLoader();
const scene = loader.parse( text );
```

```swift
let scene = try VRMLLoader().parse(text)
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
    _ onLoad: ((Group) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Loads a VRML file from a URL.

### load (2)

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> Group
```

### parse (2)

```swift title="Declaration"
public func parse(_ text: String) throws -> Group
```

Parses VRML text into a `Group` of mesh shapes.

Defined in `Sources/ThreeLoaders/Models/VRMLLoader.swift` and module `ThreeLoaders`.

