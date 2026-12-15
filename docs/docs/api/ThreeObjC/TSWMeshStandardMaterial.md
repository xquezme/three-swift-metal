---
title: "TSWMeshStandardMaterial"
sidebar_label: "TSWMeshStandardMaterial"
description: "An Objective-C compatible standard PBR material."
---

```swift title="Declaration"
public final class TSWMeshStandardMaterial: TSWMaterial
```

An Objective-C compatible standard PBR material.

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(colorHex: UInt32, metalness: CGFloat, roughness: CGFloat)
```

## Properties

### roughness

```swift title="Declaration"
@objc public var roughness: CGFloat
```

### metalness

```swift title="Declaration"
@objc public var metalness: CGFloat
```

### wireframe

```swift title="Declaration"
@objc public var wireframe: Bool
```

### map

```swift title="Declaration"
@objc public var map: TSWTexture?
```

### emissiveHex

```swift title="Declaration"
@objc public var emissiveHex: UInt32
```

Defined in `Sources/ThreeObjC/Helpers/ThreeObjC.swift` and module `ThreeObjC`.

