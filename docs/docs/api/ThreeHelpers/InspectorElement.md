---
title: "InspectorElement"
sidebar_label: "InspectorElement"
description: "A native view node for the inspector interface."
---

```swift title="Declaration"
public class InspectorElement
```

A native view node for the inspector interface.

## Initializers

### init

```swift title="Declaration"
public init(tag: String = "div", className: String = "")
```

Creates an element.

## Properties

### tagName

```swift title="Declaration"
public let tagName: String
```

The element tag name.

### id

```swift title="Declaration"
public var id: String?
```

The optional element identifier.

### classList

```swift title="Declaration"
public let classList: InspectorClassList
```

The CSS class list.

### style

```swift title="Declaration"
public let style: InspectorStyleDeclaration
```

The inline styles.

### dataset

```swift title="Declaration"
public var dataset: [String: String] = [:]
```

The data attributes.

### attributes

```swift title="Declaration"
public var attributes: [String: String] = [:]
```

The general attributes.

### textContent

```swift title="Declaration"
public var textContent: String?
```

The text content.

### innerHTML

```swift title="Declaration"
public var innerHTML: String?
```

Raw markup stored for icon content.

### value

```swift title="Declaration"
public var value: String = ""
/// The checkbox state.
```

The form control value.

### isChecked

```swift title="Declaration"
public var isChecked: Bool = false
```

### title

```swift title="Declaration"
public var title: String?
```

The title attribute.

### children

```swift title="Declaration"
public private(set) var children: [InspectorElement] = []
```

The child elements.

### parent

```swift title="Declaration"
public weak var parent: InspectorElement?
```

The parent element.

### className

```swift title="Declaration"
public var className: String
```

The CSS class name string.

### firstChild

```swift title="Declaration"
public var firstChild: InspectorElement?
```

The first child element.

### childNodes

```swift title="Declaration"
public var childNodes: [InspectorElement]
```

The child elements.

### isHidden

```swift title="Declaration"
public var isHidden: Bool
```

Whether the element is hidden.

### offsetWidth

```swift title="Declaration"
public var offsetWidth: Double
```

The element width in pixels from the inline style.

### offsetHeight

```swift title="Declaration"
public var offsetHeight: Double
```

The element height in pixels from the inline style.

## Methods

### appendChild

```swift title="Declaration"
public func appendChild(_ child: InspectorElement)
```

Appends a child element.

### insertBefore

```swift title="Declaration"
public func insertBefore(_ child: InspectorElement, _ reference: InspectorElement?)
```

Inserts a child element before a reference child.

### prepend

```swift title="Declaration"
public func prepend(_ child: InspectorElement)
```

Prepends a child element.

### removeChild

```swift title="Declaration"
public func removeChild(_ child: InspectorElement)
```

Removes a child element.

### remove

```swift title="Declaration"
public func remove()
```

Removes this element from its parent.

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

### querySelector

```swift title="Declaration"
public func querySelector(_ selector: String) -> InspectorElement?
```

Returns the first descendant that matches a class or tag selector.

### querySelectorAll

```swift title="Declaration"
public func querySelectorAll(_ selector: String) -> [InspectorElement]
```

Returns all descendants that match a class or tag selector.

### addEventListener

```swift title="Declaration"
public func addEventListener(_ type: String, _ handler: @escaping (InspectorEvent) -> Void) -> UUID
```

Adds an event listener and returns its token.

### removeEventListener

```swift title="Declaration"
public func removeEventListener(_ type: String, _ token: UUID)
```

Removes an event listener by token.

### dispatchEvent

```swift title="Declaration"
public func dispatchEvent(_ event: InspectorEvent)
```

Dispatches an event to this element and its ancestors.

### click

```swift title="Declaration"
public func click()
```

Dispatches a click event.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

