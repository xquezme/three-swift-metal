---
title: "TSWTextureSource"
sidebar_label: "TSWTextureSource"
description: "Public class TSWTextureSource in ThreeObjC."
---

```swift title="Declaration"
public class TSWTextureSource: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(data: TSWImageSource?)
```

## Properties

### id

```swift title="Declaration"
@objc public var id: Int
```

### uuid

```swift title="Declaration"
@objc public var uuid: String
```

### data

```swift title="Declaration"
@objc public var data: TSWImageSource?
```

### dataReady

```swift title="Declaration"
@objc public var dataReady: Bool
```

### version

```swift title="Declaration"
@objc public var version: Int
```

### needsUpdate

```swift title="Declaration"
@objc public var needsUpdate: Bool
```

## Methods

### getSize

```swift title="Declaration"
public func getSize(_ target: TSWVector3) -> TSWVector3
```

Defined in `Sources/ThreeObjC/Materials/TSWTextureControlsFacades.swift` and module `ThreeObjC`.

