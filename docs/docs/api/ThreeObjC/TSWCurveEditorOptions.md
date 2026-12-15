---
title: "TSWCurveEditorOptions"
sidebar_label: "TSWCurveEditorOptions"
description: "Public class TSWCurveEditorOptions in ThreeObjC."
---

```swift title="Declaration"
public class TSWCurveEditorOptions: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithCurves:activeChannel:onChange:) public init(
    curves: TSWCurveSet,
    activeChannel: String,
    onChange: ((TSWCurveSet) -> Void)?,
)
```

## Properties

### curves

```swift title="Declaration"
@objc public var curves: TSWCurveSet
```

### activeChannel

```swift title="Declaration"
@objc public var activeChannel: String
```

### onChange

```swift title="Declaration"
@objc public var onChange: ((TSWCurveSet) -> Void)?
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

