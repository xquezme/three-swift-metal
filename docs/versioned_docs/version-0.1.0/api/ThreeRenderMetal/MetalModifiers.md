---
title: "MetalModifiers"
sidebar_label: "MetalModifiers"
description: "Keyboard and pointer modifier flags."
---

```swift title="Declaration"
public struct MetalModifiers: OptionSet, Sendable, Equatable
```

Keyboard and pointer modifier flags.

## Initializers

### init

```swift title="Declaration"
public init(rawValue: Int)
```

Creates a modifier set from a raw value.

## Properties

### rawValue

```swift title="Declaration"
public let rawValue: Int
```

The raw option bitmask.

### shift

```swift title="Declaration"
public static let shift = MetalModifiers(rawValue: 1 << 0)
```

Shift is held.

### control

```swift title="Declaration"
public static let control = MetalModifiers(rawValue: 1 << 1)
```

Control is held.

### option

```swift title="Declaration"
public static let option = MetalModifiers(rawValue: 1 << 2)
```

Option or Alt is held.

### command

```swift title="Declaration"
public static let command = MetalModifiers(rawValue: 1 << 3)
```

Command or Meta is held.

### capsLock

```swift title="Declaration"
public static let capsLock = MetalModifiers(rawValue: 1 << 4)
```

Caps Lock is active.

### function

```swift title="Declaration"
public static let function = MetalModifiers(rawValue: 1 << 5)
```

Function is held.

Defined in `Sources/ThreeRenderMetal/MetalPlatformEvents.swift` and module `ThreeRenderMetal`.

