---
title: "CSMHelper"
sidebar_label: "CSMHelper"
description: "Visual helper that displays cascade frustums for a CSM instance."
---

```swift title="Declaration"
public final class CSMHelper: Group
```

Visual helper that displays cascade frustums for a `CSM` instance.

```js
const helper = new CSMHelper( csm );
scene.add( helper );
```

```swift
let helper = CSMHelper(csm: csm)
scene.add(helper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public init(csm: CSM)
```

## Properties

### csm

```swift title="Declaration"
public var csm: CSM?
```

### displayFrustum

```swift title="Declaration"
public var displayFrustum = true
```

### displayPlanes

```swift title="Declaration"
public var displayPlanes = true
```

### displayShadowBounds

```swift title="Declaration"
public var displayShadowBounds = true
```

### frustumLines

```swift title="Declaration"
public var frustumLines: LineSegments
```

### cascadeLines

```swift title="Declaration"
public var cascadeLines: [LineSegments] = []
```

### cascadePlanes

```swift title="Declaration"
public var cascadePlanes: [Mesh] = []
```

### shadowLines

```swift title="Declaration"
public var shadowLines: [LineSegments] = []
```

## Methods

### updateVisibility

```swift title="Declaration"
public func updateVisibility()
```

Updates child visibility from the display flags.

### update

```swift title="Declaration"
public func update()
```

Updates the displayed cascade frustum geometry from the CSM state.

### dispose

```swift title="Declaration"
public override func dispose()
```

Releases helper geometry, materials, and child objects.

Defined in `Sources/ThreeHelpers/Lights/CSMHelper.swift` and module `ThreeHelpers`.

