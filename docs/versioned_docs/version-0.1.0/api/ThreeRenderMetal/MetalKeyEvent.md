---
title: "MetalKeyEvent"
sidebar_label: "MetalKeyEvent"
description: "A keyboard event delivered by a platform view."
---

```swift title="Declaration"
public struct MetalKeyEvent: Sendable, Equatable
```

A keyboard event delivered by a platform view.

## Nested Types

### Phase

```swift title="Declaration"
public enum Phase: Sendable, Equatable
```

The key event phase.

#### Enumeration Cases

##### down

```swift title="Declaration"
case down
```

A key was pressed.

##### up

```swift title="Declaration"
case up
```

A key was released.

## Initializers

### init

```swift title="Declaration"
public init(
    phase: Phase,
    keyCode: Int,
    characters: String = "",
    isRepeat: Bool = false,
    modifiers: MetalModifiers = [],
    timestamp: TimeInterval = 0
)
```

Creates a key event.

## Properties

### phase

```swift title="Declaration"
public let phase: Phase
```

The event phase.

### keyCode

```swift title="Declaration"
public let keyCode: Int
```

The platform key code or key identifier.

### characters

```swift title="Declaration"
public let characters: String
```

The characters produced by the key, if any.

### isRepeat

```swift title="Declaration"
public let isRepeat: Bool
```

Whether this is an auto-repeat key event.

### modifiers

```swift title="Declaration"
public let modifiers: MetalModifiers
```

The active modifier keys.

### timestamp

```swift title="Declaration"
public let timestamp: TimeInterval
```

The event timestamp in seconds.

Defined in `Sources/ThreeRenderMetal/MetalPlatformEvents.swift` and module `ThreeRenderMetal`.

