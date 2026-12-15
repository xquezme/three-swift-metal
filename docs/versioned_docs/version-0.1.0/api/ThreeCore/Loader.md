---
title: "Loader"
sidebar_label: "Loader"
description: "Abstract base class for asset loaders."
---

```swift title="Declaration"
open class Loader
```

Abstract base class for asset loaders.

```js
const loader = new THREE.Loader();
loader.setPath( 'assets/' ).setCrossOrigin( 'anonymous' );
```

```swift
let loader = Loader()
loader.setPath("assets/").setCrossOrigin("anonymous")
```

## Nested Types

### Progress

```swift title="Declaration"
public struct Progress: Sendable
```

A progress payload reported while loading.

```js
loader.load( 'model.glb', onLoad, ( event ) => console.log( event.loaded, event.total ) );
```

```swift
loader.load("model.glb", onLoad, { progress in print(progress.loaded, progress.total) })
```

#### Initializers

##### init

```swift title="Declaration"
public init(loaded: Double = 0, total: Double = 0, lengthComputable: Bool = false)
```

#### Properties

##### loaded

```swift title="Declaration"
public var loaded: Double
```

##### total

```swift title="Declaration"
public var total: Double
```

##### lengthComputable

```swift title="Declaration"
public var lengthComputable: Bool
```

## Initializers

### init

```swift title="Declaration"
public init(_ manager: LoadingManager? = nil)
```

## Properties

### DEFAULT_MATERIAL_NAME

```swift title="Declaration"
public static let DEFAULT_MATERIAL_NAME = "__DEFAULT"
```

The default material name used by loaders.

### manager

```swift title="Declaration"
public var manager: LoadingManager
```

The loading manager used by this loader.

### crossOrigin

```swift title="Declaration"
public var crossOrigin: String = "anonymous"
```

The cross-origin setting for requests.

### withCredentials

```swift title="Declaration"
public var withCredentials: Bool = false
```

Whether requests include credentials.

### path

```swift title="Declaration"
public var path: String = ""
```

The base path from which the asset is loaded.

### resourcePath

```swift title="Declaration"
public var resourcePath: String = ""
```

The base path for dependent resources such as textures.

### requestHeader

```swift title="Declaration"
public var requestHeader: [String: String] = [:]
```

Request headers sent with HTTP requests.

### priority

```swift title="Declaration"
public var priority: String = "auto"
```

A request priority hint.

### cache

```swift title="Declaration"
public var cache: String = "default"
```

The HTTP cache mode for fetch-style requests.

## Methods

### load

```swift title="Declaration"
open func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil
)
```

Loads an asset from a URL. Concrete loaders override this method.

### loadAsync

```swift title="Declaration"
open func loadAsync(
    _ url: String,
    _ onProgress: ((Progress) -> Void)? = nil
) async throws -> Any
```

An asynchronous version of `load(_:_:_:_:)`.

### parse

```swift title="Declaration"
open func parse(_ data: Any) -> Any?
```

Parses loaded data. Concrete loaders override this method.

### setCrossOrigin

```swift title="Declaration"
public func setCrossOrigin(_ crossOrigin: String) -> Self
```

Sets the `crossOrigin` value.

### setWithCredentials

```swift title="Declaration"
public func setWithCredentials(_ value: Bool) -> Self
```

Sets whether requests include credentials.

### setPath

```swift title="Declaration"
public func setPath(_ path: String) -> Self
```

Sets the base path for assets.

### setResourcePath

```swift title="Declaration"
public func setResourcePath(_ resourcePath: String) -> Self
```

Sets the base path for dependent resources.

### setRequestHeader

```swift title="Declaration"
public func setRequestHeader(_ requestHeader: [String: String]) -> Self
```

Sets request headers.

### setPriority

```swift title="Declaration"
public func setPriority(_ value: String) -> Self
```

Sets the request priority hint.

### setCache

```swift title="Declaration"
public func setCache(_ value: String) -> Self
```

Sets the HTTP cache mode.

### abort

```swift title="Declaration"
open func abort() -> Self
```

Cancels ongoing requests in concrete loaders.

Defined in `Sources/ThreeCore/Loader.swift` and module `ThreeCore`.

