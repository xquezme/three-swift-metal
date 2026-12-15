---
title: "TSWParameterEditor"
sidebar_label: "TSWParameterEditor"
description: "Public class TSWParameterEditor in ThreeObjC."
---

```swift title="Declaration"
public class TSWParameterEditor: NSObject
```

## Properties

### control

```swift title="Declaration"
@objc public var control: TSWValue
```

### label

```swift title="Declaration"
@objc public var label: TSWInspectorValueSpan
```

### item

```swift title="Declaration"
@objc public var item: TSWItem
```

### infoIcon

```swift title="Declaration"
@objc public var infoIcon: TSWInspectorInfoIcon?
```

### domElement

```swift title="Declaration"
@objc public var domElement: TSWInspectorElement
```

## Methods

### name

```swift title="Declaration"
@objc(name:) @discardableResult public func name(_ name: String) -> TSWParameterEditor
```

### info

```swift title="Declaration"
@objc(info:) @discardableResult public func info(_ text: String) -> TSWParameterEditor
```

### listen

```swift title="Declaration"
@objc(listen) @discardableResult public func listen() -> TSWParameterEditor
```

### stopListening

```swift title="Declaration"
@objc(stopListening) @discardableResult public func stopListening() -> TSWParameterEditor
```

### onChange

```swift title="Declaration"
@objc(onChange:) @discardableResult public func onChange(_ callback: @escaping (Any?) -> Void) -> TSWParameterEditor
```

### setValue

```swift title="Declaration"
@objc(setValue:) @discardableResult public func setValue(_ value: Any?) -> TSWParameterEditor
```

### getValue

```swift title="Declaration"
@objc(getValue) public func getValue() -> Any?
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

