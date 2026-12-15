---
title: "TSWWebGLNodeBuilderContext"
sidebar_label: "TSWWebGLNodeBuilderContext"
description: "Public class TSWWebGLNodeBuilderContext in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWebGLNodeBuilderContext: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### getOutput

```swift title="Declaration"
@objc public var getOutput: ((TSWNode) -> TSWNode)?
```

### hasOutputCallback

```swift title="Declaration"
@objc public var hasOutputCallback: Bool
```

## Methods

### setOutputCallback

```swift title="Declaration"
public func setOutputCallback(_ callback: ((TSWNode) -> TSWNode)?)
```

### resolveOutput

```swift title="Declaration"
@objc(resolveOutput:) public func resolveOutput(_ node: TSWNode) -> TSWNode
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades3.swift` and module `ThreeObjC`.

