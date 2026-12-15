---
title: "TimelineFrame"
sidebar_label: "TimelineFrame"
description: "One recorded timeline frame."
---

```swift title="Declaration"
public struct TimelineFrame: Sendable, Codable, Equatable
```

One recorded timeline frame.

## Properties

### id

```swift title="Declaration"
public var id: Int
```

The frame identifier.

### fps

```swift title="Declaration"
public var fps: Double
```

The frames per second.

### triangles

```swift title="Declaration"
public var triangles: Int
```

The triangle count.

### deltaTime

```swift title="Declaration"
public var deltaTime: Double
```

The frame duration in milliseconds.

### calls

```swift title="Declaration"
public var calls: [TimelineCall]
```

The recorded calls.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

