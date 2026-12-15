---
title: "TSWUniformNode"
sidebar_label: "TSWUniformNode"
description: "Public class TSWUniformNode in ThreeObjC."
---

```swift title="Declaration"
public class TSWUniformNode: TSWInputNode
```

## Initializers

### init

```swift title="Declaration"
public convenience init(uniformValue: Any)
```

### init (2)

```swift title="Declaration"
public init(uniformValue: Any, nodeType: String?)
```

### init (3)

```swift title="Declaration"
public init(uniformValue: Any, nodeType: String?, group: TSWUniformGroupNode?)
```

## Properties

### isUniformNode

```swift title="Declaration"
@objc public var isUniformNode: Bool
```

### uniformName

```swift title="Declaration"
@objc public var uniformName: String
```

### groupNode

```swift title="Declaration"
@objc public var groupNode: TSWUniformGroupNode
```

## Methods

### setName

```swift title="Declaration"
@objc(assignUniformName:) public func setName(_ name: String) -> TSWUniformNode
```

### setGroup

```swift title="Declaration"
@objc(setGroup:) public func setGroup(_ group: TSWUniformGroupNode) -> TSWUniformNode
```

### getGroup

```swift title="Declaration"
@objc public func getGroup() -> TSWUniformGroupNode
```

### setValue

```swift title="Declaration"
@objc(setUniformValue:) public func setValue(_ value: Any)
```

### getValue

```swift title="Declaration"
@objc public func getValue() -> Any
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades2.swift` and module `ThreeObjC`.

