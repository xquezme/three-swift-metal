---
title: "TSWColorWheel"
sidebar_label: "TSWColorWheel"
description: "Public class TSWColorWheel in ThreeObjC."
---

```swift title="Declaration"
public class TSWColorWheel: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithTitle:initialValues:onChange:onRemove:) public init(
    title: String,
    initialValues: TSWColorWheelValues,
    onChange: ((TSWColorWheelValues) -> Void)?,
    onRemove: (() -> Void)?,
)
```

## Properties

### title

```swift title="Declaration"
@objc public var title: String
```

### values

```swift title="Declaration"
@objc public var values: TSWColorWheelValues
```

### onChange

```swift title="Declaration"
@objc public var onChange: ((TSWColorWheelValues) -> Void)?
```

### onRemove

```swift title="Declaration"
@objc public var onRemove: (() -> Void)?
```

## Methods

### setValues

```swift title="Declaration"
@objc(setValues:g:b:y:) public func setValues(_ r: Double, _ g: Double, _ b: Double, _ y: NSNumber?)
```

### handlePosition

```swift title="Declaration"
@objc(handlePositionWidth:height:) public func handlePosition(width: Double, height: NSNumber?) -> CGPoint
```

### setValuesFromPointer

```swift title="Declaration"
@objc(setValuesFromPointerDx:dy:innerRadius:) public func setValuesFromPointer(
    dx: Double,
    dy: Double,
    innerRadius: Double,
) -> TSWColorWheelValues
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

