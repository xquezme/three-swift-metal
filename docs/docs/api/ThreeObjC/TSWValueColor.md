---
title: "TSWValueColor"
sidebar_label: "TSWValueColor"
description: "Public class TSWValueColor in ThreeObjC."
---

```swift title="Declaration"
public class TSWValueColor: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWValueColorOptions)
```

### init (3)

```swift title="Declaration"
@objc(initWithValue:) public init(value: TSWColor)
```

### init (4)

```swift title="Declaration"
@objc(initWithValue2:) public init(value: Int)
```

### init (5)

```swift title="Declaration"
@objc(initWithValue3:) public init(value: String)
```

## Properties

### colorInput

```swift title="Declaration"
@objc public var colorInput: TSWInspectorElement
```

### colorValue

```swift title="Declaration"
@objc public var colorValue: TSWInspectorColorValue
```

## Methods

### setValue

```swift title="Declaration"
@objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueColor
```

### setValue (2)

```swift title="Declaration"
@objc(setValue2:) @discardableResult public func setValue(_ val: TSWColor) -> TSWValueColor
```

### setValue (3)

```swift title="Declaration"
@objc(setValue3:) @discardableResult public func setValue(_ val: Int) -> TSWValueColor
```

### setValue (4)

```swift title="Declaration"
@objc(setValue4:) @discardableResult public func setValue(_ val: String) -> TSWValueColor
```

### getValue

```swift title="Declaration"
@objc(getValue) public func getValue() -> Any?
```

### getValue2

```swift title="Declaration"
@objc(getValue2) public func getValue2() -> Int
```

### getColor

```swift title="Declaration"
@objc(getColor) public func getColor() -> TSWColor
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

