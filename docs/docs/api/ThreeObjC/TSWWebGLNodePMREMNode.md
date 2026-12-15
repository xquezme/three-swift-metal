---
title: "TSWWebGLNodePMREMNode"
sidebar_label: "TSWWebGLNodePMREMNode"
description: "Public class TSWWebGLNodePMREMNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodePMREMNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(texture: TSWTexture, environmentTexture: TSWTexture?)
```

### init (2)

```swift title="Declaration"
public convenience init(texture: TSWTexture)
```

## Properties

### texture

```swift title="Declaration"
@objc public var texture: TSWTexture
```

### environmentTexture

```swift title="Declaration"
@objc public var environmentTexture: TSWTexture?
```

### usesRendererPMREM

```swift title="Declaration"
@objc public var usesRendererPMREM: Bool
```

## Methods

### connectRendererGeneratorIfNeeded

```swift title="Declaration"
@objc public func connectRendererGeneratorIfNeeded() -> Bool
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

