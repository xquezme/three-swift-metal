---
title: "TSWValueButton"
sidebar_label: "TSWValueButton"
description: "Public class TSWValueButton in ThreeObjC."
---

```swift title="Declaration"
public class TSWValueButton: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWValueButtonOptions)
```

### init (2)

```swift title="Declaration"
@objc(initWithText:value:) public init(text: String, value: @escaping () -> Void)
```

## Properties

### button

```swift title="Declaration"
@objc public var button: TSWInspectorElement
```

### action

```swift title="Declaration"
@objc public var action: () -> Void
```

### text

```swift title="Declaration"
@objc public var text: String
```

## Methods

### click

```swift title="Declaration"
@objc(click) public func click()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

