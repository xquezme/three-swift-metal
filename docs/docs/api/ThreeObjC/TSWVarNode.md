---
title: "TSWVarNode"
sidebar_label: "TSWVarNode"
description: "Public class TSWVarNode in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVarNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public init(node wrapped: TSWNode, name: String?, readOnly: Bool)
```

### init (2)

```swift title="Declaration"
public convenience init(node wrapped: TSWNode)
```

## Properties

### node

```swift title="Declaration"
@objc public var node: TSWNode
```

### variableName

```swift title="Declaration"
@objc public var variableName: String?
```

### readOnly

```swift title="Declaration"
@objc public var readOnly: Bool
```

### isVarNode

```swift title="Declaration"
@objc public var isVarNode: Bool
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

