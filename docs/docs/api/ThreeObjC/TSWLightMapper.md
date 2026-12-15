---
title: "TSWLightMapper"
sidebar_label: "TSWLightMapper"
description: "Public class TSWLightMapper in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLightMapper: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithRenderer:size:) public init(renderer: TSWOffscreenRenderer, size: Int)
```

## Properties

### size

```swift title="Declaration"
@objc public var size: Int
```

### samples

```swift title="Declaration"
@objc public var samples: Int
```

### texture

```swift title="Declaration"
@objc public var texture: TSWTexture
```

## Methods

### addObjects

```swift title="Declaration"
@objc(addObjects:) public func addObjects(_ objects: [TSWMesh])
```

### update

```swift title="Declaration"
@objc(updateWithSamples:) public func update(_ samples: Int)
```

### reset

```swift title="Declaration"
@objc public func reset()
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWLightMapper.swift` and module `ThreeObjC`.

