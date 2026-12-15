---
title: "TSWDynamicLightsNode"
sidebar_label: "TSWDynamicLightsNode"
description: "Public class TSWDynamicLightsNode in ThreeObjC."
---

```swift title="Declaration"
public class TSWDynamicLightsNode: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### type

```swift title="Declaration"
@objc public static var type: String
```

### maxDirectionalLights

```swift title="Declaration"
@objc public var maxDirectionalLights: Int
```

### maxPointLights

```swift title="Declaration"
@objc public var maxPointLights: Int
```

### maxSpotLights

```swift title="Declaration"
@objc public var maxSpotLights: Int
```

### maxHemisphereLights

```swift title="Declaration"
@objc public var maxHemisphereLights: Int
```

### camera

```swift title="Declaration"
@objc public var camera: TSWCamera?
```

### lights

```swift title="Declaration"
@objc public var lights: [TSWLight]
```

### builtinLights

```swift title="Declaration"
@objc public var builtinLights: [TSWLight]
```

### hasLights

```swift title="Declaration"
@objc public var hasLights: Bool
```

## Methods

### setLights

```swift title="Declaration"
@objc(setLights2:) @discardableResult public func setLights(_ lights: [TSWLight]) -> TSWDynamicLightsNode
```

### getBuiltinLights

```swift title="Declaration"
@objc(getBuiltinLights) public func getBuiltinLights() -> [TSWLight]
```

### update

```swift title="Declaration"
@objc(updateCamera:) public func update(camera: TSWCamera?)
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

