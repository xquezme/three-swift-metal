---
title: "TSWShapeUtils"
sidebar_label: "TSWShapeUtils"
description: "Public class TSWShapeUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWShapeUtils: NSObject
```

## Methods

### area

```swift title="Declaration"
@objc(area:) public static func area(_ contour: [TSWVector2]) -> CGFloat
```

### isClockWise

```swift title="Declaration"
@objc(isClockWise:) public static func isClockWise(_ pts: [TSWVector2]) -> Bool
```

### triangulateShape

```swift title="Declaration"
@objc(triangulateShape:holes:) public static func triangulateShape(
    _ contour: [TSWVector2],
    holes: [[TSWVector2]],
) -> [NSNumber]
```

Defined in `Sources/ThreeObjC/Core/TSWMathAndCoreExtras.swift` and module `ThreeObjC`.

