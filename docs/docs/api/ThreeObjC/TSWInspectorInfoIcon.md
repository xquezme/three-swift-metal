---
title: "TSWInspectorInfoIcon"
sidebar_label: "TSWInspectorInfoIcon"
description: "Public class TSWInspectorInfoIcon in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorInfoIcon: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithTooltipText:) public init(tooltipText: String)
```

## Properties

### tooltipText

```swift title="Declaration"
@objc public var tooltipText: String
```

### isTooltipVisible

```swift title="Declaration"
@objc public var isTooltipVisible: Bool
```

### isClickedOpen

```swift title="Declaration"
@objc public var isClickedOpen: Bool
```

### tooltip

```swift title="Declaration"
@objc public var tooltip: TSWInspectorElement?
```

### tooltipLeft

```swift title="Declaration"
@objc public var tooltipLeft: Double
```

### tooltipTop

```swift title="Declaration"
@objc public var tooltipTop: Double
```

### parentSpan

```swift title="Declaration"
@objc public var parentSpan: TSWInspectorValueSpan?
```

### viewportWidth

```swift title="Declaration"
@objc public var viewportWidth: Double
```

## Methods

### tooltipHTML

```swift title="Declaration"
@objc(tooltipHTMLFrom:) public static func tooltipHTML(from text: String) -> String
```

### showTooltip

```swift title="Declaration"
@objc(showTooltip) public func showTooltip()
```

### hideTooltip

```swift title="Declaration"
@objc(hideTooltip) public func hideTooltip()
```

### toggleClicked

```swift title="Declaration"
@objc(toggleClicked) public func toggleClicked()
```

### handlePointerDownOutside

```swift title="Declaration"
@objc(handlePointerDownOutside) public func handlePointerDownOutside()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

