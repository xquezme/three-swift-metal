---
title: "TSWValueSlider"
sidebar_label: "TSWValueSlider"
description: "Public class TSWValueSlider in ThreeObjC."
---

```swift title="Declaration"
public class TSWValueSlider: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWValueSliderOptions)
```

### init (2)

```swift title="Declaration"
@objc(initWithValue:min:max:step:) public init(value: Double, min: Double, max: Double, step: Double)
```

## Properties

### slider

```swift title="Declaration"
@objc public var slider: TSWInspectorElement
```

### numberInput

```swift title="Declaration"
@objc public var numberInput: TSWInspectorElement
```

## Methods

### setValue

```swift title="Declaration"
@objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueSlider
```

### setValue (2)

```swift title="Declaration"
@objc(setValue2:) @discardableResult public func setValue(_ val: Double) -> TSWValueSlider
```

### getValue

```swift title="Declaration"
@objc(getValue) public func getValue() -> Any?
```

### getValue2

```swift title="Declaration"
@objc(getValue2) public func getValue2() -> Double
```

### step

```swift title="Declaration"
@objc(step:) @discardableResult public func step(_ value: Double) -> TSWValueSlider
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

