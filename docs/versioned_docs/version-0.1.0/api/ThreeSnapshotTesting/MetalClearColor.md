---
title: "MetalClearColor"
sidebar_label: "MetalClearColor"
description: "Linear RGBA clear color values for an offscreen Metal pass."
---

```swift title="Declaration"
public struct MetalClearColor: Sendable, Equatable
```

Linear RGBA clear color values for an offscreen Metal pass.

## Initializers

### init

```swift title="Declaration"
public init(red: Double, green: Double, blue: Double, alpha: Double = 1.0)
```

Creates a clear color from normalized channel values.

## Properties

### red

```swift title="Declaration"
public var red: Double
```

Red component in the range 0...1.

### green

```swift title="Declaration"
public var green: Double
```

Green component in the range 0...1.

### blue

```swift title="Declaration"
public var blue: Double
```

Blue component in the range 0...1.

### alpha

```swift title="Declaration"
public var alpha: Double
```

Alpha component in the range 0...1.

Defined in `Sources/ThreeSnapshotTesting/MetalOffscreenTarget.swift` and module `ThreeSnapshotTesting`.

