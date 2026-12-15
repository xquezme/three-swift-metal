---
title: "TSWFont"
sidebar_label: "TSWFont"
description: "Public class TSWFont in ThreeObjC."
---

```swift title="Declaration"
public final class TSWFont: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override convenience init()
```

### init (2)

```swift title="Declaration"
@objc(initWithData:) public init(data: [String: Any])
```

### init (3)

```swift title="Declaration"
@objc(initWithDictionary:) public init(dictionary: [String: Any])
```

## Properties

### isFont

```swift title="Declaration"
@objc public var isFont: Bool
```

### type

```swift title="Declaration"
@objc public var type: String
```

### data

```swift title="Declaration"
@objc public var data: [String: Any]
```

## Methods

### generateShapes

```swift title="Declaration"
public func generateShapes(_ text: String, size: CGFloat, direction: String) -> [TSWShape]
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

