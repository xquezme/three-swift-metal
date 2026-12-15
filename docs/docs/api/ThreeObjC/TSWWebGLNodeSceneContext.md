---
title: "TSWWebGLNodeSceneContext"
sidebar_label: "TSWWebGLNodeSceneContext"
description: "Public class TSWWebGLNodeSceneContext in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodeSceneContext: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(scene: TSWObject3D, renderer: TSWWebGLNodesRenderer?)
```

### init (2)

```swift title="Declaration"
public convenience init(scene: TSWObject3D)
```

## Properties

### scene

```swift title="Declaration"
@objc public var scene: TSWObject3D
```

### renderer

```swift title="Declaration"
@objc public var renderer: TSWWebGLNodesRenderer?
```

### lightsNode

```swift title="Declaration"
@objc public var lightsNode: TSWWebGLNodeLightsNode
```

### fogNode

```swift title="Declaration"
@objc public var fogNode: TSWWebGLNodeFogNode?
```

### environmentNode

```swift title="Declaration"
@objc public var environmentNode: TSWWebGLNodeEnvironmentNode?
```

### prevFog

```swift title="Declaration"
@objc public var prevFog: Any?
```

### prevEnvironment

```swift title="Declaration"
@objc public var prevEnvironment: TSWTexture?
```

## Methods

### getCacheKey

```swift title="Declaration"
@objc public func getCacheKey() -> Int
```

### update

```swift title="Declaration"
@objc public func update()
```

### getFogNode

```swift title="Declaration"
@objc public func getFogNode() -> TSWWebGLNodeFogNode?
```

### getEnvironmentNode

```swift title="Declaration"
@objc public func getEnvironmentNode() -> TSWWebGLNodeEnvironmentNode?
```

### refreshLightsFromScene

```swift title="Declaration"
@objc public func refreshLightsFromScene()
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

