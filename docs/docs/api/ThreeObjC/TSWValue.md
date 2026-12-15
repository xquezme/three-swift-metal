---
title: "TSWValue"
sidebar_label: "TSWValue"
description: "Public class TSWValue in ThreeObjC."
---

```swift title="Declaration"
public class TSWValue: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### domElement

```swift title="Declaration"
@objc public var domElement: TSWInspectorElement
```

### isVisible

```swift title="Declaration"
@objc public var isVisible: Bool
```

## Methods

### setValue

```swift title="Declaration"
@objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValue
```

### getValue

```swift title="Declaration"
@objc(getValue) public func getValue() -> Any?
```

### dispatchChange

```swift title="Declaration"
@objc(dispatchChange) public func dispatchChange()
```

### onChange

```swift title="Declaration"
@objc(onChange:) @discardableResult public func onChange(_ callback: @escaping (Any?) -> Void) -> TSWValue
```

### debounce

```swift title="Declaration"
@objc(debounce:) @discardableResult public func debounce(_ time: Double) -> TSWValue
```

### show

```swift title="Declaration"
@objc(show) @discardableResult public func show() -> TSWValue
```

### hide

```swift title="Declaration"
@objc(hide) @discardableResult public func hide() -> TSWValue
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades4.swift` and module `ThreeObjC`.

