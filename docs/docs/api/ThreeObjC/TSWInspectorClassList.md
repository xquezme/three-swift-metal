---
title: "TSWInspectorClassList"
sidebar_label: "TSWInspectorClassList"
description: "Public class TSWInspectorClassList in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorClassList: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithClassName:) public init(_ className: String)
```

## Properties

### value

```swift title="Declaration"
@objc public var value: String
```

## Methods

### set

```swift title="Declaration"
@objc(set:) public func set(_ className: String)
```

### contains

```swift title="Declaration"
@objc(contains:) public func contains(_ name: String) -> Bool
```

### toggle

```swift title="Declaration"
@objc(toggle:force:) public func toggle(_ name: String, _ force: NSNumber?) -> Bool
```

### all

```swift title="Declaration"
@objc(all) public func all() -> [String]
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

