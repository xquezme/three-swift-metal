---
title: "ColorNode"
sidebar_label: "ColorNode"
description: "A node holding a color constant."
---

```swift title="Declaration"
public final class ColorNode: ConstNode
```

A node holding a color constant.

## Initializers

### init

```swift title="Declaration"
public init(_ color: Color)
```

Creates a color node from a color value.

### init (2)

```swift title="Declaration"
public init(_ hex: Int)
```

Creates a color node from a hexadecimal sRGB color.

### init (3)

```swift title="Declaration"
public init(r: CGFloat, g: CGFloat, b: CGFloat)
```

Creates a color node from linear RGB components.

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

