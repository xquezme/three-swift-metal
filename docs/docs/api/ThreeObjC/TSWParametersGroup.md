---
title: "TSWParametersGroup"
sidebar_label: "TSWParametersGroup"
description: "Public class TSWParametersGroup in ThreeObjC."
---

```swift title="Declaration"
public class TSWParametersGroup: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithParameters:name:) public init(parameters: TSWParameters?, name: String)
```

## Properties

### parameters

```swift title="Declaration"
@objc public var parameters: TSWParameters?
```

### paramList

```swift title="Declaration"
@objc public var paramList: TSWItem
```

### objects

```swift title="Declaration"
@objc public var objects: [TSWParameterRecord]
```

## Methods

### close

```swift title="Declaration"
@objc(close) @discardableResult public func close() -> TSWParametersGroup
```

### name

```swift title="Declaration"
@objc(name:) @discardableResult public func name(_ name: String) -> TSWParametersGroup
```

### show

```swift title="Declaration"
@objc(show) @discardableResult public func show() -> TSWParametersGroup
```

### hide

```swift title="Declaration"
@objc(hide) @discardableResult public func hide() -> TSWParametersGroup
```

### addFolder

```swift title="Declaration"
@objc(addFolder:) public func addFolder(_ name: String) -> TSWParametersGroup
```

### addString

```swift title="Declaration"
@objc(addStringName:get:set:) public func addString(
    name: String?,
    get: @escaping () -> String,
    set: @escaping (String) -> Void,
) -> TSWParameterEditor
```

### addBoolean

```swift title="Declaration"
@objc(addBooleanName:get:set:) public func addBoolean(
    name: String?,
    get: @escaping () -> Bool,
    set: @escaping (Bool) -> Void,
) -> TSWParameterEditor
```

### addNumber

```swift title="Declaration"
@objc(addNumberName:get:set:min:max:step:) public func addNumber(
    name: String?,
    get: @escaping () -> Double,
    set: @escaping (Double) -> Void,
    min: Double,
    max: Double,
    step: Double,
) -> TSWParameterEditor
```

### addSlider

```swift title="Declaration"
@objc(addSliderName:get:set:min:max:step:) public func addSlider(
    name: String?,
    get: @escaping () -> Double,
    set: @escaping (Double) -> Void,
    min: Double,
    max: Double,
    step: Double,
) -> TSWParameterEditor
```

### addSelect

```swift title="Declaration"
@objc(addSelectName:get:set:options:) public func addSelect(
    name: String?,
    get: @escaping () -> String,
    set: @escaping (String) -> Void,
    options: TSWValueSelectOptions,
) -> TSWParameterEditor
```

### addColor

```swift title="Declaration"
@objc(addColorName:get:set:) public func addColor(
    name: String?,
    get: @escaping () -> String,
    set: @escaping (String) -> Void,
) -> TSWParameterEditor
```

### addColorValue

```swift title="Declaration"
@objc(addColorValueName:get:set:) public func addColorValue(
    name: String?,
    get: @escaping () -> TSWColor,
    set: @escaping (TSWColor) -> Void,
) -> TSWParameterEditor
```

### addButton

```swift title="Declaration"
@objc(addButtonName:action:) public func addButton(
    name: String,
    action: @escaping () -> Void,
) -> TSWParameterEditor
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

