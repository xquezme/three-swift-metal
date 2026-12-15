---
title: "InspectorInfoIcon"
sidebar_label: "InspectorInfoIcon"
description: "A native info icon with an interactive tooltip."
---

```swift title="Declaration"
public final class InspectorInfoIcon: InspectorElement
```

A native info icon with an interactive tooltip.

```js
info( parentNode, '### Title\nDescription' );
```

```swift
info(parentNode, "### Title\nDescription")
```

## Initializers

### init

```swift title="Declaration"
public init(tooltipText: String)
```

Creates an info icon.

## Properties

### tooltipText

```swift title="Declaration"
public let tooltipText: String
```

The tooltip body text.

### isTooltipVisible

```swift title="Declaration"
public private(set) var isTooltipVisible: Bool = false
```

Whether the tooltip is visible.

### isClickedOpen

```swift title="Declaration"
public private(set) var isClickedOpen: Bool = false
```

Whether the icon was clicked open.

### tooltip

```swift title="Declaration"
public private(set) var tooltip: InspectorElement?
```

The tooltip element.

### tooltipLeft

```swift title="Declaration"
public private(set) var tooltipLeft: Double = 0
```

The tooltip horizontal position.

### tooltipTop

```swift title="Declaration"
public private(set) var tooltipTop: Double = 0
```

The tooltip vertical position.

### parentSpan

```swift title="Declaration"
public weak var parentSpan: InspectorValueSpan?
```

The parent span when the icon belongs to a value span.

### viewportWidth

```swift title="Declaration"
public var viewportWidth: Double = 1280
```

The viewport width used to constrain the tooltip.

## Methods

### tooltipHTML

```swift title="Declaration"
public static func tooltipHTML(from text: String) -> String
```

Converts the tooltip text to HTML.

### showTooltip

```swift title="Declaration"
public func showTooltip()
```

Shows the tooltip and constrains it to the containing bounds.

### hideTooltip

```swift title="Declaration"
public func hideTooltip()
```

Hides the tooltip.

### toggleClicked

```swift title="Declaration"
public func toggleClicked()
```

Toggles the clicked open state.

### handlePointerDownOutside

```swift title="Declaration"
public func handlePointerDownOutside()
```

Handles a pointer down outside the icon.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

