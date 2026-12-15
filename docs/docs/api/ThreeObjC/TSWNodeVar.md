---
title: "TSWNodeVar"
sidebar_label: "TSWNodeVar"
description: "Public class TSWNodeVar in ThreeObjC."
---

```swift title="Declaration"
public final class TSWNodeVar: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(name: String, type: String, count: Int)
```

### init (2)

```swift title="Declaration"
public convenience init(name: String, type: String)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### type

```swift title="Declaration"
@objc public var type: String
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### hasCount

```swift title="Declaration"
@objc public var hasCount: Bool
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

