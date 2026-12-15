---
title: "TSLGraphLoaderError"
sidebar_label: "TSLGraphLoaderError"
description: "An error raised while parsing or loading a TSL graph."
---

```swift title="Declaration"
public struct TSLGraphLoaderError: Error, LocalizedError, Sendable, Equatable
```

An error raised while parsing or loading a TSL graph.

```js
loader.load( 'tsl-graphs.json', onLoad, onProgress, ( error ) => console.error( error ) );
```

```swift
do {
    let applier = try await loader.loadAsync("tsl-graphs.json")
    applier.apply(scene)
} catch {
    print(error.localizedDescription)
}
```

## Properties

### message

```swift title="Declaration"
public let message: String
```

The diagnostic message.

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

The localized error description.

Defined in `Sources/ThreeHelpers/Utilities/TSLGraphLoader.swift` and module `ThreeHelpers`.

