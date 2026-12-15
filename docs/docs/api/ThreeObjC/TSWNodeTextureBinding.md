---
title: "TSWNodeTextureBinding"
sidebar_label: "TSWNodeTextureBinding"
description: "Public class TSWNodeTextureBinding in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNodeTextureBinding: NSObject
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### samplerName

```swift title="Declaration"
@objc public var samplerName: String
```

### index

```swift title="Declaration"
@objc public var index: Int
```

### node

```swift title="Declaration"
@objc public var node: TSWTextureNode
```

### stages

```swift title="Declaration"
@objc public var stages: [String]
```

### stageCount

```swift title="Declaration"
@objc(stageCount) public var stageCount: Int
```

## Methods

### hasStage

```swift title="Declaration"
@objc(hasStage:) public func hasStage(_ stage: String) -> Bool
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades.swift` and module `ThreeObjC`.

