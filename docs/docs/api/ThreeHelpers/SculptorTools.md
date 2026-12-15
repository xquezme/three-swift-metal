---
title: "SculptorTools"
sidebar_label: "SculptorTools"
description: "Sculpting tools operating on SculptorMesh vertex arrays."
---

```swift title="Declaration"
public enum SculptorTools
```

Sculpting tools operating on `SculptorMesh` vertex arrays.

## Methods

### subdivisionPass

```swift title="Declaration"
public static func subdivisionPass(
    _ mesh: SculptorMesh,
    _ iTris: [Int],
    center: Vector3,
    radius2: CGFloat,
    detail2: CGFloat,
) -> [Int]
```

### decimationPass

```swift title="Declaration"
public static func decimationPass(
    _ mesh: SculptorMesh,
    _ iTris: [Int],
    center: Vector3,
    radius2: CGFloat,
    detail2: CGFloat,
) -> [Int]
```

### getFrontVertices

```swift title="Declaration"
public static func getFrontVertices(_ mesh: SculptorMesh, _ iVertsInRadius: [Int], _ eyeDir: Vector3) -> [Int]
```

### areaNormal

```swift title="Declaration"
public static func areaNormal(_ mesh: SculptorMesh, _ iVerts: [Int]) -> Vector3?
```

### areaCenter

```swift title="Declaration"
public static func areaCenter(_ mesh: SculptorMesh, _ iVerts: [Int]) -> Vector3
```

### toolBrush

```swift title="Declaration"
public static func toolBrush(
    _ mesh: SculptorMesh,
    _ iVerts: [Int],
    aNormal: Vector3?,
    center: Vector3,
    radiusSq: CGFloat,
    strength: CGFloat,
    negative: Bool,
)
```

### toolFlatten

```swift title="Declaration"
public static func toolFlatten(
    _ mesh: SculptorMesh,
    _ iVerts: [Int],
    aNormal: Vector3?,
    aCenter2: Vector3,
    center: Vector3,
    radiusSq: CGFloat,
    strength: CGFloat,
    negative: Bool,
)
```

### toolInflate

```swift title="Declaration"
public static func toolInflate(
    _ mesh: SculptorMesh,
    _ iVerts: [Int],
    center: Vector3,
    radiusSq: CGFloat,
    strength: CGFloat,
    negative: Bool,
)
```

### toolSmooth

```swift title="Declaration"
public static func toolSmooth(_ mesh: SculptorMesh, _ iVerts: [Int], strength: CGFloat)
```

### toolPinch

```swift title="Declaration"
public static func toolPinch(
    _ mesh: SculptorMesh,
    _ iVerts: [Int],
    center: Vector3,
    radiusSq: CGFloat,
    strength: CGFloat,
    negative: Bool,
)
```

### toolCrease

```swift title="Declaration"
public static func toolCrease(
    _ mesh: SculptorMesh,
    _ iVerts: [Int],
    aNormal: Vector3?,
    center: Vector3,
    radiusSq: CGFloat,
    strength: CGFloat,
    negative: Bool,
)
```

### toolDrag

```swift title="Declaration"
public static func toolDrag(
    _ mesh: SculptorMesh,
    _ iVerts: [Int],
    center: Vector3,
    radiusSq: CGFloat,
    dragDir: Vector3,
)
```

### toolScale

```swift title="Declaration"
public static func toolScale(
    _ mesh: SculptorMesh,
    _ iVerts: [Int],
    center: Vector3,
    radiusSq: CGFloat,
    deltaScale: CGFloat,
)
```

Defined in `Sources/ThreeHelpers/Generators/SculptorTools.swift` and module `ThreeHelpers`.

