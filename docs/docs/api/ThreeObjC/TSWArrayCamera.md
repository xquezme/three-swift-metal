---
title: "TSWArrayCamera"
sidebar_label: "TSWArrayCamera"
description: "Public class TSWArrayCamera in ThreeObjC."
---

```swift title="Declaration"
public final class TSWArrayCamera: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(cameras: [TSWPerspectiveCamera])
```

## Properties

### isMultiViewCamera

```swift title="Declaration"
@objc public var isMultiViewCamera: Bool
```

### cameras

```swift title="Declaration"
@objc public var cameras: [TSWPerspectiveCamera]
```

### subCameras

```swift title="Declaration"
@objc public var subCameras: [TSWPerspectiveCamera]
```

### perCameraFrustumCulled

```swift title="Declaration"
@objc public var perCameraFrustumCulled: Bool
```

### fov

```swift title="Declaration"
@objc public var fov: CGFloat
```

### aspect

```swift title="Declaration"
@objc public var aspect: CGFloat
```

### near

```swift title="Declaration"
@objc public var near: CGFloat
```

### far

```swift title="Declaration"
@objc public var far: CGFloat
```

### zoom

```swift title="Declaration"
@objc public var zoom: CGFloat
```

## Methods

### updateProjectionMatrix

```swift title="Declaration"
@objc public func updateProjectionMatrix()
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

