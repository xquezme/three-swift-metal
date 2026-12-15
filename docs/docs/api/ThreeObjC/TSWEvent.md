---
title: "TSWEvent"
sidebar_label: "TSWEvent"
description: "Public class TSWEvent in ThreeObjC."
---

```swift title="Declaration"
public final class TSWEvent: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithType:) public init(type: String)
```

## Properties

### type

```swift title="Declaration"
@objc public var type: String
```

### detailCount

```swift title="Declaration"
@objc public var detailCount: Int
```

## Methods

### setDetail

```swift title="Declaration"
@objc(setDetailKey:value:) public func setDetail(key: String, value detail: Any)
```

### detail

```swift title="Declaration"
@objc(detailForKey:) public func detail(key: String) -> Any?
```

Defined in `Sources/ThreeObjC/Core/TSWMathAndCoreExtras.swift` and module `ThreeObjC`.

