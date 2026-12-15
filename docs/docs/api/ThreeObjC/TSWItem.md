---
title: "TSWItem"
sidebar_label: "TSWItem"
description: "Public class TSWItem in ThreeObjC."
---

```swift title="Declaration"
public class TSWItem: NSObject
```

## Properties

### children

```swift title="Declaration"
@objc public var children: [TSWItem]
```

### isOpen

```swift title="Declaration"
@objc public var isOpen: Bool
```

### isCollapsible

```swift title="Declaration"
@objc public var isCollapsible: Bool
```

### childrenContainer

```swift title="Declaration"
@objc public var childrenContainer: TSWInspectorElement?
```

### parent

```swift title="Declaration"
@objc public var parent: AnyObject?
```

### domElement

```swift title="Declaration"
@objc public var domElement: TSWInspectorElement
```

### itemRow

```swift title="Declaration"
@objc public var itemRow: TSWInspectorElement
```

### userData

```swift title="Declaration"
@objc public var userData: [String: Any]
```

### isHidden

```swift title="Declaration"
@objc public var isHidden: Bool
```

## Methods

### onItemClick

```swift title="Declaration"
@objc(onItemClick:) public func onItemClick(_ event: TSWInspectorEvent?)
```

### add

```swift title="Declaration"
@objc(add:at:) @discardableResult public func add(_ item: TSWItem, at index: NSNumber?) -> TSWItem
```

### remove

```swift title="Declaration"
@objc(remove:) @discardableResult public func remove(_ item: TSWItem) -> TSWItem
```

### updateToggler

```swift title="Declaration"
@objc(updateToggler) public func updateToggler()
```

### setCollapsible

```swift title="Declaration"
@objc(setCollapsible:) @discardableResult public func setCollapsible(_ collapsible: Bool) -> TSWItem
```

### toggle

```swift title="Declaration"
@objc(toggle) @discardableResult public func toggle() -> TSWItem
```

### close

```swift title="Declaration"
@objc(close) @discardableResult public func close() -> TSWItem
```

### show

```swift title="Declaration"
@objc(show) @discardableResult public func show() -> TSWItem
```

### hide

```swift title="Declaration"
@objc(hide) @discardableResult public func hide() -> TSWItem
```

### setValue

```swift title="Declaration"
@objc(setValue:value:) @discardableResult public func setValue(_ index: Int, _ value: Any?) -> TSWItem
```

### getValue

```swift title="Declaration"
@objc(getValue:) public func getValue(_ index: Int) -> Any?
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

