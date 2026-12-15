---
title: "TSWValueButtonOptions"
sidebar_label: "TSWValueButtonOptions"
description: "Public class TSWValueButtonOptions in ThreeObjC."
---

```swift title="Declaration"
public class TSWValueButtonOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithText:value:) public init(text: String, value: @escaping () -> Void)
```

## Properties

### text

```swift title="Declaration"
@objc public var text: String
```

### value

```swift title="Declaration"
@objc public var value: () -> Void
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades5.swift` and module `ThreeObjC`.

