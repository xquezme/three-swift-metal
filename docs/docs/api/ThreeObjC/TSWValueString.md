---
title: "TSWValueString"
sidebar_label: "TSWValueString"
description: "Public class TSWValueString in ThreeObjC."
---

```swift title="Declaration"
public class TSWValueString: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWValueStringOptions)
```

### init (3)

```swift title="Declaration"
@objc(initWithValue:) public init(value: String)
```

## Properties

### input

```swift title="Declaration"
@objc public var input: TSWInspectorElement
```

## Methods

### setValue

```swift title="Declaration"
@objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueString
```

### setValue (2)

```swift title="Declaration"
@objc(setValue2:) @discardableResult public func setValue(_ val: String) -> TSWValueString
```

### getValue

```swift title="Declaration"
@objc(getValue) public func getValue() -> Any?
```

### getValue2

```swift title="Declaration"
@objc(getValue2) public func getValue2() -> String
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

