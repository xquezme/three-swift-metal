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
@objc public init(colorHex: UInt32, metalness: Float, roughness: Float)
```

## Properties

### roughness

```swift title="Declaration"
@objc public var roughness: Float
```

### metalness

```swift title="Declaration"
@objc public var metalness: Float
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

Defined in `Sources/ThreeObjC/ThreeObjC.swift` and module `ThreeObjC`.

