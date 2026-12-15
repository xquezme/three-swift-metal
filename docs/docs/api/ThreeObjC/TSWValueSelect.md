---
title: "TSWValueSelect"
sidebar_label: "TSWValueSelect"
description: "Public class TSWValueSelect in ThreeObjC."
---

```swift title="Declaration"
public class TSWValueSelect: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWValueSelectConfiguration)
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:value:) public init(options: TSWValueSelectOptions, value: String)
```

## Properties

### options

```swift title="Declaration"
@objc public var options: TSWValueSelectOptions
```

### select

```swift title="Declaration"
@objc public var select: TSWInspectorElement
```

## Methods

### setValue

```swift title="Declaration"
@objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValueSelect
```

### setValue (2)

```swift title="Declaration"
@objc(setValue2:) @discardableResult public func setValue(_ val: String) -> TSWValueSelect
```

### getValue

```swift title="Declaration"
@objc(getValue) public func getValue() -> Any?
```

### getValue2

```swift title="Declaration"
@objc(getValue2) public func getValue2() -> String?
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

