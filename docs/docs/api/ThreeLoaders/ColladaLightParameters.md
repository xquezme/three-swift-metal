---
title: "ColladaLightParameters"
sidebar_label: "ColladaLightParameters"
description: "Parsed light parameters."
---

```swift title="Declaration"
public struct ColladaLightParameters: Sendable, Equatable
```

Parsed light parameters.

## Properties

### color

```swift title="Declaration"
public var color: Color?
```

The linear working-space light color.

### falloffAngle

```swift title="Declaration"
public var falloffAngle: CGFloat?
```

The spot light falloff angle.

### distance

```swift title="Declaration"
public var distance: CGFloat?
```

The light distance.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

