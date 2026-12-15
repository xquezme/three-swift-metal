---
title: "TSWInspectorStyleDeclaration"
sidebar_label: "TSWInspectorStyleDeclaration"
description: "Public class TSWInspectorStyleDeclaration in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorStyleDeclaration: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### properties

```swift title="Declaration"
@objc public var properties: [String: String]
```

### display

```swift title="Declaration"
@objc public var display: String
```

### width

```swift title="Declaration"
@objc public var width: String
```

### height

```swift title="Declaration"
@objc public var height: String
```

### minWidth

```swift title="Declaration"
@objc public var minWidth: String
```

### minHeight

```swift title="Declaration"
@objc public var minHeight: String
```

### maxWidth

```swift title="Declaration"
@objc public var maxWidth: String
```

### maxHeight

```swift title="Declaration"
@objc public var maxHeight: String
```

### left

```swift title="Declaration"
@objc public var left: String
```

### top

```swift title="Declaration"
@objc public var top: String
```

### right

```swift title="Declaration"
@objc public var right: String
```

### bottom

```swift title="Declaration"
@objc public var bottom: String
```

### padding

```swift title="Declaration"
@objc public var padding: String
```

### cursor

```swift title="Declaration"
@objc public var cursor: String
```

### opacity

```swift title="Declaration"
@objc public var opacity: String
```

### transform

```swift title="Declaration"
@objc public var transform: String
```

### transition

```swift title="Declaration"
@objc public var transition: String
```

### outline

```swift title="Declaration"
@objc public var outline: String
```

### pointerEvents

```swift title="Declaration"
@objc public var pointerEvents: String
```

### backgroundColor

```swift title="Declaration"
@objc public var backgroundColor: String
```

### flexBasis

```swift title="Declaration"
@objc public var flexBasis: String
```

### flexShrink

```swift title="Declaration"
@objc public var flexShrink: String
```

### gridColumn

```swift title="Declaration"
@objc public var gridColumn: String
```

### zIndex

```swift title="Declaration"
@objc public var zIndex: String
```

## Methods

### setProperty

```swift title="Declaration"
@objc(setProperty:value:) public func setProperty(_ name: String, _ value: String)
```

### getPropertyValue

```swift title="Declaration"
@objc(getPropertyValue:) public func getPropertyValue(_ name: String) -> String
```

### removeProperty

```swift title="Declaration"
@objc(removeProperty:) public func removeProperty(_ name: String)
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

