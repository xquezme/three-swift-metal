---
title: "InspectorCycle"
sidebar_label: "InspectorCycle"
description: "A timed display refresh cycle."
---

```swift title="Declaration"
public final class InspectorCycle
```

A timed display refresh cycle.

## Initializers

### init

```swift title="Declaration"
public init(duration: Double)
```

Creates a cycle.

## Properties

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool = false
```

Whether the display must refresh.

### duration

```swift title="Declaration"
public var duration: Double
```

The cycle duration in seconds.

### time

```swift title="Declaration"
public var time: Double = 0
```

The accumulated time in seconds.

Defined in `Sources/ThreeHelpers/Inspector/InspectorCore.swift` and module `ThreeHelpers`.

