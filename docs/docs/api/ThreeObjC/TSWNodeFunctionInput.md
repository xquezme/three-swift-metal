---
title: "TSWNodeFunctionInput"
sidebar_label: "TSWNodeFunctionInput"
description: "Public class TSWNodeFunctionInput in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNodeFunctionInput: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(type: String, name: String, count: Int, qualifier: String, isConst: Bool)
```

### init (2)

```swift title="Declaration"
public convenience init(type: String, name: String, qualifier: String, isConst: Bool)
```

## Properties

### type

```swift title="Declaration"
@objc public var type: String
```

### name

```swift title="Declaration"
@objc public var name: String
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### hasCount

```swift title="Declaration"
@objc public var hasCount: Bool
```

### qualifier

```swift title="Declaration"
@objc public var qualifier: String
```

### isConst

```swift title="Declaration"
@objc public var isConst: Bool
```

## Methods

### setCount

```swift title="Declaration"
@objc(setCount:) public func setCount(_ count: Int)
```

### clearCount

```swift title="Declaration"
@objc public func clearCount()
```

Defined in `Sources/ThreeObjC/Nodes/TSWNodeFacades.swift` and module `ThreeObjC`.

