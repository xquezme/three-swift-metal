---
title: "LoaderError"
sidebar_label: "LoaderError"
description: "An error raised while loading or parsing an asset."
---

```swift title="Declaration"
public struct LoaderError: Error, LocalizedError, Sendable, Equatable
```

An error raised while loading or parsing an asset.

Three.js reports loader failures as `Error` instances with a message. This
value type keeps the same message-oriented behaviour while remaining
`Sendable` across loader tasks.

```js
loader.load( 'missing.json', onLoad, onProgress, ( error ) => console.error( error.message ) );
```

```swift
loader.load("missing.json", onLoad, onProgress: nil) { error in
    print(error.localizedDescription)
}
```

## Initializers

### init

```swift title="Declaration"
public init(_ message: String)
```

Creates a loader error with the given message.

## Properties

### message

```swift title="Declaration"
public let message: String
```

The human-readable error message.

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

The localized description of the error.

Defined in `Sources/ThreeLoaders/InternalSupport.swift` and module `ThreeLoaders`.

