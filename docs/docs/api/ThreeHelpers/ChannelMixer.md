---
title: "ChannelMixer"
sidebar_label: "ChannelMixer"
description: "A channel mixer matrix with one row per output channel."
---

```swift title="Declaration"
public struct ChannelMixer: Sendable, Equatable, Codable
```

A channel mixer matrix with one row per output channel.

## Properties

### red

```swift title="Declaration"
public var red: RGBColor = RGBColor(r: 1, g: 0, b: 0)
```

The red output row.

### green

```swift title="Declaration"
public var green: RGBColor = RGBColor(r: 0, g: 1, b: 0)
```

The green output row.

### blue

```swift title="Declaration"
public var blue: RGBColor = RGBColor(r: 0, g: 0, b: 1)
```

The blue output row.

### identity

```swift title="Declaration"
public static let identity = ChannelMixer()
```

The identity channel mixer.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

