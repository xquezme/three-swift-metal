---
title: "AxesHelper"
sidebar_label: "AxesHelper"
description: "An axis object to visualize the 3 axes in a simple way."
---

```swift title="Declaration"
open class AxesHelper: LineSegments
```

An axis object to visualize the 3 axes in a simple way.

The X axis is red, the Y axis is green, and the Z axis is blue.

```js
const axesHelper = new THREE.AxesHelper( 5 );
scene.add( axesHelper );
```

```swift
let axesHelper = AxesHelper(5)
scene.add(axesHelper)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ size: CGFloat)
```

Creates an axes helper with lines of the given size.

## Methods

### setColors

```swift title="Declaration"
public func setColors(
    _ xAxisColor: any MaterialColorConvertible,
    _ yAxisColor: any MaterialColorConvertible,
    _ zAxisColor: any MaterialColorConvertible,
) -> Self
```

Defines the colors of the axes helper.

### dispose

```swift title="Declaration"
open override func dispose()
```

Frees the GPU-related resources allocated by this instance.

Defined in `Sources/ThreeHelpers/Helpers/AxesHelper.swift` and module `ThreeHelpers`.

