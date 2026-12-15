---
title: "LoadingManager"
sidebar_label: "LoadingManager"
description: "Tracks loaded and pending resources for loaders."
---

```swift title="Declaration"
public final class LoadingManager
```

Tracks loaded and pending resources for loaders.

```js
const manager = new THREE.LoadingManager();
manager.onLoad = () => console.log( 'Loading complete!' );
```

```swift
let manager = LoadingManager()
manager.onLoad = { print("Loading complete!") }
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ onLoad: (() -> Void)? = nil,
    _ onProgress: ((String, Int, Int) -> Void)? = nil,
    _ onError: ((String) -> Void)? = nil,
)
```

## Properties

### onStart

```swift title="Declaration"
public var onStart: ((String, Int, Int) -> Void)?
```

Called when an item starts loading.

### onLoad

```swift title="Declaration"
public var onLoad: (() -> Void)?
```

Called when all items have loaded.

### onProgress

```swift title="Declaration"
public var onProgress: ((String, Int, Int) -> Void)?
```

Called when a single item has loaded.

### onError

```swift title="Declaration"
public var onError: ((String) -> Void)?
```

Called when an error occurs.

### abortController

```swift title="Declaration"
public var abortController: AbortController
```

Lazily creates the abort controller used by loaders sharing this manager.

## Methods

### itemStart

```swift title="Declaration"
public func itemStart(_ url: String)
```

Called by a loader when an item starts loading.

### itemEnd

```swift title="Declaration"
public func itemEnd(_ url: String)
```

Called by a loader when an item finishes loading.

### itemError

```swift title="Declaration"
public func itemError(_ url: String)
```

Called by a loader when an item fails to load.

### resolveURL

```swift title="Declaration"
public func resolveURL(_ url: String) -> String
```

Resolves a URL through the configured URL modifier.

### setURLModifier

```swift title="Declaration"
public func setURLModifier(_ transform: @escaping (String) -> String) -> Self
```

Sets a callback that transforms resource URLs before requests.

### addHandler

```swift title="Declaration"
public func addHandler(_ regex: NSRegularExpression, _ loader: Loader) -> Self
```

Registers a loader for file names matching the given regular expression.

### removeHandler

```swift title="Declaration"
public func removeHandler(_ regex: NSRegularExpression) -> Self
```

Removes the handler registered for the given regular expression.

### getHandler

```swift title="Declaration"
public func getHandler(_ file: String) -> Loader?
```

Returns the registered loader for the given file name, or `nil`.

### abort

```swift title="Declaration"
public func abort() -> Self
```

Aborts ongoing requests and resets the abort controller.

Defined in `Sources/ThreeCore/Core/LoadingManager.swift` and module `ThreeCore`.

