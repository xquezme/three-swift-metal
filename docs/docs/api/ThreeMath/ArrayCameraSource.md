---
title: "ArrayCameraSource"
sidebar_label: "ArrayCameraSource"
description: "A multi-camera source that supplies its sub-cameras to FrustumArray."
---

```swift title="Declaration"
public protocol ArrayCameraSource
```

A multi-camera source that supplies its sub-cameras to `FrustumArray`.

The concrete `ArrayCamera` in ThreeObjects conforms to this protocol; the math module stays independent of the scene graph.

```js
frustumArray.setFromArrayCamera( cameraArray );
```

```swift
frustumArray.setFromArrayCamera(cameraArray)
```

## Properties

### cameraSources

```swift title="Declaration"
var cameraSources: [any CameraMatrixSource]
```

Defined in `Sources/ThreeMath/Camera/ArrayCameraSource.swift` and module `ThreeMath`.

