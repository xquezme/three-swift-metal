---
title: "TSWInspectorElement"
sidebar_label: "TSWInspectorElement"
description: "Public class TSWInspectorElement in ThreeObjC."
---

```swift title="Declaration"
public class TSWInspectorElement: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithTag:className:) public init(tag: String, className: String)
```

## Properties

### tagName

```swift title="Declaration"
@objc public var tagName: String
```

### id

```swift title="Declaration"
@objc public var id: String?
```

### classList

```swift title="Declaration"
@objc public var classList: TSWInspectorClassList
```

### style

```swift title="Declaration"
@objc public var style: TSWInspectorStyleDeclaration
```

### dataset

```swift title="Declaration"
@objc public var dataset: [String: String]
```

### attributes

```swift title="Declaration"
@objc public var attributes: [String: String]
```

### textContent

```swift title="Declaration"
@objc public var textContent: String?
```

### innerHTML

```swift title="Declaration"
@objc public var innerHTML: String?
```

### value

```swift title="Declaration"
@objc public var value: String
```

### isChecked

```swift title="Declaration"
@objc public var isChecked: Bool
```

### title

```swift title="Declaration"
@objc public var title: String?
```

### children

```swift title="Declaration"
@objc public var children: [TSWInspectorElement]
```

### parent

```swift title="Declaration"
@objc public var parent: TSWInspectorElement?
```

### firstChild

```swift title="Declaration"
@objc public var firstChild: TSWInspectorElement?
```

### childNodes

```swift title="Declaration"
@objc public var childNodes: [TSWInspectorElement]
```

### isHidden

```swift title="Declaration"
@objc public var isHidden: Bool
```

### offsetWidth

```swift title="Declaration"
@objc public var offsetWidth: Double
```

### offsetHeight

```swift title="Declaration"
@objc public var offsetHeight: Double
```

## Methods

### appendChild

```swift title="Declaration"
@objc(appendChild:) public func appendChild(_ child: TSWInspectorElement)
```

### insertBefore

```swift title="Declaration"
@objc(insertBefore:reference:) public func insertBefore(
    _ child: TSWInspectorElement,
    _ reference: TSWInspectorElement?,
)
```

### prepend

```swift title="Declaration"
@objc(prepend:) public func prepend(_ child: TSWInspectorElement)
```

### removeChild

```swift title="Declaration"
@objc(removeChild:) public func removeChild(_ child: TSWInspectorElement)
```

### remove

```swift title="Declaration"
@objc(remove) public func remove()
```

### setAttribute

```swift title="Declaration"
@objc(setAttribute:value:) public func setAttribute(_ name: String, _ value: String)
```

### getAttribute

```swift title="Declaration"
@objc(getAttribute:) public func getAttribute(_ name: String) -> String?
```

### querySelector

```swift title="Declaration"
@objc(querySelector:) public func querySelector(_ selector: String) -> TSWInspectorElement?
```

### querySelectorAll

```swift title="Declaration"
@objc(querySelectorAll:) public func querySelectorAll(_ selector: String) -> [TSWInspectorElement]
```

### dispatchEvent

```swift title="Declaration"
@objc(dispatchEvent:) public func dispatchEvent(_ event: TSWInspectorEvent)
```

### click

```swift title="Declaration"
@objc(click) public func click()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

