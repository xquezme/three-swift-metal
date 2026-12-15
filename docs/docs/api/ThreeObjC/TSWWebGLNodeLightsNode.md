---
title: "TSWWebGLNodeLightsNode"
sidebar_label: "TSWWebGLNodeLightsNode"
description: "Public class TSWWebGLNodeLightsNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodeLightsNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### lights

```swift title="Declaration"
@objc public var lights: [TSWWebGLNodeLightInfo]
```

### shadowNodes

```swift title="Declaration"
@objc public var shadowNodes: [TSWWebGLNodeShadowNode]
```

### ambientColorUniform

```swift title="Declaration"
@objc public var ambientColorUniform: TSWUniformNode
```

### uniformNodes

```swift title="Declaration"
@objc public var uniformNodes: [TSWUniformNode]
```

### ambientLights

```swift title="Declaration"
@objc public var ambientLights: [TSWWebGLNodeLightInfo]
```

### directionalLights

```swift title="Declaration"
@objc public var directionalLights: [TSWWebGLNodeLightInfo]
```

### pointLights

```swift title="Declaration"
@objc public var pointLights: [TSWWebGLNodeLightInfo]
```

### spotLights

```swift title="Declaration"
@objc public var spotLights: [TSWWebGLNodeLightInfo]
```

### hemisphereLights

```swift title="Declaration"
@objc public var hemisphereLights: [TSWWebGLNodeLightInfo]
```

## Methods

### setLights

```swift title="Declaration"
public func setLights(_ lights: [TSWObject3D])
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

