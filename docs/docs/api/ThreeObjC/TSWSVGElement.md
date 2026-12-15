---
title: "TSWSVGElement"
sidebar_label: "TSWSVGElement"
description: "Public class TSWSVGElement in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSVGElement: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithTagName:) public convenience init(tagName: String)
```

### init (2)

```swift title="Declaration"
@objc public override init()
```

## Properties

### tagName

```swift title="Declaration"
@objc public var tagName: String
```

### childCount

```swift title="Declaration"
@objc public var childCount: Int
```

### outerHTML

```swift title="Declaration"
@objc public var outerHTML: String
```

## Methods

### setAttribute

```swift title="Declaration"
@objc(setAttributeValue:value:) public func setAttribute(_ name: String, _ value: String)
```

### getAttribute

```swift title="Declaration"
@objc(attributeNamed:) public func getAttribute(_ name: String) -> String?
```

### appendChild

```swift title="Declaration"
@objc(appendChild:) public func appendChild(_ child: TSWSVGElement)
```

### removeChild

```swift title="Declaration"
@objc(removeChild:) public func removeChild(_ child: TSWSVGElement)
```

Defined in `Sources/ThreeObjC/Render/TSWSVGRenderer.swift` and module `ThreeObjC`.

