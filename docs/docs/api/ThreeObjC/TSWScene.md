---
title: "TSWScene"
sidebar_label: "TSWScene"
description: "An Objective-C compatible scene."
---

```swift title="Declaration"
public final class TSWScene: TSWObject3D
```

An Objective-C compatible scene.

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### backgroundIntensity

```swift title="Declaration"
@objc public var backgroundIntensity: CGFloat
```

### backgroundBlurriness

```swift title="Declaration"
@objc public var backgroundBlurriness: CGFloat
```

### environmentIntensity

```swift title="Declaration"
@objc public var environmentIntensity: CGFloat
```

### autoUpdate

```swift title="Declaration"
@objc public var autoUpdate: Bool
```

## Methods

### setBackgroundHex

```swift title="Declaration"
@objc public func setBackgroundHex(_ hex: UInt32)
```

Sets the background clear color from an RGB hex value.

### setFog

```swift title="Declaration"
@objc(setFog:) public func setFog(_ fog: TSWFog?)
```

### setFogExp2

```swift title="Declaration"
@objc(setFogExp2:) public func setFogExp2(_ fog: TSWFogExp2?)
```

### clearFog

```swift title="Declaration"
@objc public func clearFog()
```

### setBackground

```swift title="Declaration"
@objc(setBackgroundColor:) public func setBackground(_ color: TSWColor)
```

### clearBackground

```swift title="Declaration"
@objc public func clearBackground()
```

### setEnvironment

```swift title="Declaration"
@objc(setEnvironment:) public func setEnvironment(_ texture: TSWTexture?)
```

### setOverrideMaterial

```swift title="Declaration"
@objc(setOverrideMaterial:) public func setOverrideMaterial(_ material: TSWMaterial?)
```

Defined in `Sources/ThreeObjC/Helpers/ThreeObjC.swift` and module `ThreeObjC`.

