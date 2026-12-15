---
title: "TileShadowNodeHelperError"
sidebar_label: "TileShadowNodeHelperError"
description: "Errors raised by TileShadowNodeHelper."
---

```swift title="Declaration"
public enum TileShadowNodeHelperError: Error, LocalizedError, Sendable
```

Errors raised by `TileShadowNodeHelper`.

```js
throw new Error( 'THREE.TileShadowNode instance is required for TileShadowNodeHelper.' );
```

```swift
do {
    _ = try TileShadowNodeHelper(tileShadowNode: nil)
} catch {
    // handle the missing node
}
```

## Enumeration Cases

### missingTileShadowNode

```swift title="Declaration"
case missingTileShadowNode
```

The tile shadow node is missing.

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

The error description.

Defined in `Sources/ThreeHelpers/Pipeline/TileShadowNodeHelper.swift` and module `ThreeHelpers`.

