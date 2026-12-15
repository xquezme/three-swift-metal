---
title: "TSWValueCheckbox"
sidebar_label: "TSWValueCheckbox"
description: "Public class TSWValueCheckbox in ThreeObjC."
---

```swift title="Declaration"
public class TSWValueCheckbox: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWValueCheckboxOptions)
```

### init (3)

```swift title="Declaration"
@objc(initWithValue:) public init(value: Bool)
```

## Properties

### checkbox

```swift title="Declaration"
@objc public var checkbox: TSWInspectorElement
```

### label

```swift title="Declaration"
@objc public var label: TSWInspectorElement
```

## Methods

### setValue

```swift title="Declaration"
@objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueCheckbox
```

### setValue (2)

```swift title="Declaration"
@objc(setValue2:) @discardableResult public func setValue(_ val: Bool) -> TSWValueCheckbox
```

### getValue

```swift title="Declaration"
@objc(getValue) public func getValue() -> Any?
```

### getValue2

```swift title="Declaration"
@objc(getValue2) public func getValue2() -> Bool
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

