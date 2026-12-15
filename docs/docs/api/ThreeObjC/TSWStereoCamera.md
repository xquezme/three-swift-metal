---
title: "TSWStereoCamera"
sidebar_label: "TSWStereoCamera"
description: "Public class TSWStereoCamera in ThreeObjC."
---

```swift title="Declaration"
public final class TSWStereoCamera: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### type

```swift title="Declaration"
@objc public var type: String
```

### aspect

```swift title="Declaration"
@objc public var aspect: CGFloat
```

### eyeSep

```swift title="Declaration"
@objc public var eyeSep: CGFloat
```

### cameraL

```swift title="Declaration"
@objc public var cameraL: TSWPerspectiveCamera
```

### cameraR

```swift title="Declaration"
@objc public var cameraR: TSWPerspectiveCamera
```

## Methods

### update

```swift title="Declaration"
public func update(_ camera: TSWPerspectiveCamera)
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

