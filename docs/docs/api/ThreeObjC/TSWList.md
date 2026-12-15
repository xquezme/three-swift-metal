---
title: "TSWList"
sidebar_label: "TSWList"
description: "Public class TSWList in ThreeObjC."
---

```swift title="Declaration"
public class TSWList: NSObject
```

## Properties

### headers

```swift title="Declaration"
@objc public var headers: [String]
```

### children

```swift title="Declaration"
@objc public var children: [TSWItem]
```

### domElement

```swift title="Declaration"
@objc public var domElement: TSWInspectorElement
```

### id

```swift title="Declaration"
@objc public var id: String
```

### headerRow

```swift title="Declaration"
@objc public var headerRow: TSWInspectorElement
```

### gridTemplate

```swift title="Declaration"
@objc public var gridTemplate: String?
```

### viewMode

```swift title="Declaration"
@objc public var viewMode: String
```

## Methods

### setGridStyle

```swift title="Declaration"
@objc(setGridStyle:) public func setGridStyle(_ gridTemplate: String)
```

### setViewMode

```swift title="Declaration"
@objc(setViewMode2:) public func setViewMode(_ mode: String)
```

### add

```swift title="Declaration"
@objc(add:) @discardableResult public func add(_ item: TSWItem) -> TSWList
```

### remove

```swift title="Declaration"
@objc(remove:) @discardableResult public func remove(_ item: TSWItem) -> TSWList
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

