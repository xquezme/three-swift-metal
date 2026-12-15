---
title: "SVGElement"
sidebar_label: "SVGElement"
description: "A lightweight SVG element tree produced by SVGRenderer and used by SVGObject."
---

```swift title="Declaration"
public final class SVGElement
```

A lightweight SVG element tree produced by `SVGRenderer` and used by `SVGObject`.

## Initializers

### init

```swift title="Declaration"
public init(tagName: String = "g")
```

Creates an SVG element with the given tag name.

## Properties

### tagName

```swift title="Declaration"
public let tagName: String
```

The SVG tag name.

### attributes

```swift title="Declaration"
public var attributes: [String: String] = [:]
```

The element attributes.

### children

```swift title="Declaration"
public var children: [SVGElement] = []
```

The child elements in document order.

### textContent

```swift title="Declaration"
public var textContent: String = ""
/// The parent element when attached to an SVG tree.
```

The text content for text-like elements.

### parent

```swift title="Declaration"
public weak var parent: SVGElement?
```

### childNodes

```swift title="Declaration"
public var childNodes: [SVGElement]
```

Returns the child elements.

### outerHTML

```swift title="Declaration"
public var outerHTML: String
```

Serializes the element and its descendants as XML.

## Methods

### setAttribute

```swift title="Declaration"
public func setAttribute(_ name: String, _ value: String)
```

Sets an attribute value.

### getAttribute

```swift title="Declaration"
public func getAttribute(_ name: String) -> String?
```

Returns an attribute value.

### appendChild

```swift title="Declaration"
public func appendChild(_ child: SVGElement)
```

Appends a child element, detaching it from its previous parent.

### removeChild

```swift title="Declaration"
public func removeChild(_ child: SVGElement)
```

Removes a child element.

### remove

```swift title="Declaration"
public func remove()
```

Removes this element from its parent.

Defined in `Sources/ThreeHelpers/Pipeline/SVGRenderer.swift` and module `ThreeHelpers`.

