---
title: "TSWCurveSet"
sidebar_label: "TSWCurveSet"
description: "Public class TSWCurveSet in ThreeObjC."
---

```swift title="Declaration"
public class TSWCurveSet: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithRgb:red:green:blue:) public init(
    rgb: [TSWCurvePoint],
    red: [TSWCurvePoint],
    green: [TSWCurvePoint],
    blue: [TSWCurvePoint],
)
```

## Properties

### rgb

```swift title="Declaration"
@objc public var rgb: [TSWCurvePoint]
```

### red

```swift title="Declaration"
@objc public var red: [TSWCurvePoint]
```

### green

```swift title="Declaration"
@objc public var green: [TSWCurvePoint]
```

### blue

```swift title="Declaration"
@objc public var blue: [TSWCurvePoint]
```

### identity

```swift title="Declaration"
@objc public static var identity: TSWCurveSet
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

