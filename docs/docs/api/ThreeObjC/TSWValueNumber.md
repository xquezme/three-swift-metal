---
title: "TSWValueNumber"
sidebar_label: "TSWValueNumber"
description: "Public class TSWValueNumber in ThreeObjC."
---

```swift title="Declaration"
public class TSWValueNumber: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWValueNumberOptions)
```

### init (2)

```swift title="Declaration"
@objc(initWithValue:step:min:max:) public init(value: Double, step: Double, min: Double, max: Double)
```

## Properties

### input

```swift title="Declaration"
@objc public var input: TSWInspectorElement
```

### step

```swift title="Declaration"
@objc public var step: Double
```

### min

```swift title="Declaration"
@objc public var min: Double
```

### max

```swift title="Declaration"
@objc public var max: Double
```

## Methods

### commitInput

```swift title="Declaration"
@objc(commitInput) public func commitInput()
```

### handleDragMove

```swift title="Declaration"
@objc(handleDragMoveX:y:) public func handleDragMove(x: Double, y: Double)
```

### handleDragEnd

```swift title="Declaration"
@objc(handleDragEnd) public func handleDragEnd()
```

### setValue

```swift title="Declaration"
@objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueNumber
```

### setValue (2)

```swift title="Declaration"
@objc(setValue2:) @discardableResult public func setValue(_ val: Double) -> TSWValueNumber
```

### getValue

```swift title="Declaration"
@objc(getValue) public func getValue() -> Any?
```

### getValue2

```swift title="Declaration"
@objc(getValue2) public func getValue2() -> Double
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

