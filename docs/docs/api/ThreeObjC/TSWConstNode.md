---
title: "TSWConstNode"
sidebar_label: "TSWConstNode"
description: "Public class TSWConstNode in ThreeObjC."
---

```swift title="Declaration"
public class TSWConstNode: TSWNode
```

## Initializers

### init

```swift title="Declaration"
public convenience init(value: Any)
```

### init (2)

```swift title="Declaration"
public init(value: Any, nodeType: String?)
```

## Properties

### value

```swift title="Declaration"
@objc public var value: Any
```

### precision

```swift title="Declaration"
@objc public var precision: String?
```

### isConstNode

```swift title="Declaration"
@objc public var isConstNode: Bool
```

### isWeak

```swift title="Declaration"
@objc public var isWeak: Bool
```

## Methods

### floatConst

```swift title="Declaration"
public static func floatConst(_ value: CGFloat) -> TSWConstNode
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

