---
title: "InspectorStyleDeclaration"
sidebar_label: "InspectorStyleDeclaration"
description: "Inline style properties for an inspector element."
---

```swift title="Declaration"
public final class InspectorStyleDeclaration
```

Inline style properties for an inspector element.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty style declaration.

## Properties

### properties

```swift title="Declaration"
public var properties: [String: String] = [:]
```

The stored CSS properties.

### display

```swift title="Declaration"
public var display: String
```

### width

```swift title="Declaration"
public var width: String
```

### height

```swift title="Declaration"
public var height: String
```

### minWidth

```swift title="Declaration"
public var minWidth: String
```

### minHeight

```swift title="Declaration"
public var minHeight: String
```

### maxWidth

```swift title="Declaration"
public var maxWidth: String
```

### maxHeight

```swift title="Declaration"
public var maxHeight: String
```

### left

```swift title="Declaration"
public var left: String
```

### top

```swift title="Declaration"
public var top: String
```

### right

```swift title="Declaration"
public var right: String
```

### bottom

```swift title="Declaration"
public var bottom: String
```

### padding

```swift title="Declaration"
public var padding: String
```

### cursor

```swift title="Declaration"
public var cursor: String
```

### opacity

```swift title="Declaration"
public var opacity: String
```

### transform

```swift title="Declaration"
public var transform: String
```

### transition

```swift title="Declaration"
public var transition: String
```

### outline

```swift title="Declaration"
public var outline: String
```

### pointerEvents

```swift title="Declaration"
public var pointerEvents: String
```

### backgroundColor

```swift title="Declaration"
public var backgroundColor: String
```

### flexBasis

```swift title="Declaration"
public var flexBasis: String
```

### flexShrink

```swift title="Declaration"
public var flexShrink: String
```

### gridColumn

```swift title="Declaration"
public var gridColumn: String
```

### zIndex

```swift title="Declaration"
public var zIndex: String
```

## Methods

### setProperty

```swift title="Declaration"
public func setProperty(_ name: String, _ value: String)
```

Sets a CSS property.

### getPropertyValue

```swift title="Declaration"
public func getPropertyValue(_ name: String) -> String
```

Returns a CSS property value.

### removeProperty

```swift title="Declaration"
public func removeProperty(_ name: String)
```

Removes a CSS property.

## Subscripts

### subscript

```swift title="Declaration"
public subscript(name: String) -> String
```

Gets or sets a CSS property. An empty value removes the property.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

