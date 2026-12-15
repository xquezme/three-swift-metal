---
title: "TSWMathUtils"
sidebar_label: "TSWMathUtils"
description: "Public class TSWMathUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMathUtils: NSObject
```

## Methods

### generateUUID

```swift title="Declaration"
@objc public static func generateUUID() -> String
```

### clamp

```swift title="Declaration"
@objc public static func clamp(_ value: CGFloat, min: CGFloat, max: CGFloat) -> CGFloat
```

### euclideanModulo

```swift title="Declaration"
@objc public static func euclideanModulo(_ n: CGFloat, m: CGFloat) -> CGFloat
```

### lerp

```swift title="Declaration"
@objc public static func lerp(_ x: CGFloat, y: CGFloat, t: CGFloat) -> CGFloat
```

### degToRad

```swift title="Declaration"
@objc public static func degToRad(_ degrees: CGFloat) -> CGFloat
```

### radToDeg

```swift title="Declaration"
@objc public static func radToDeg(_ radians: CGFloat) -> CGFloat
```

### smoothstep

```swift title="Declaration"
@objc public static func smoothstep(_ x: CGFloat, min: CGFloat, max: CGFloat) -> CGFloat
```

### randFloat

```swift title="Declaration"
@objc public static func randFloat(low: CGFloat, high: CGFloat) -> CGFloat
```

Defined in `Sources/ThreeObjC/Helpers/TSWEssentials.swift` and module `ThreeObjC`.

