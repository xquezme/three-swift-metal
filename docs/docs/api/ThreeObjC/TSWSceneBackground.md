---
title: "TSWSceneBackground"
sidebar_label: "TSWSceneBackground"
description: "Public class TSWSceneBackground in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSceneBackground: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(color: TSWColor)
```

### init (3)

```swift title="Declaration"
public init(texture: TSWTexture)
```

## Properties

### isColor

```swift title="Declaration"
@objc public var isColor: Bool
```

### isTexture

```swift title="Declaration"
@objc public var isTexture: Bool
```

### color

```swift title="Declaration"
@objc public var color: TSWColor?
```

### texture

```swift title="Declaration"
@objc public var texture: TSWTexture?
```

## Methods

### cloneBackground

```swift title="Declaration"
@objc public func cloneBackground() -> TSWSceneBackground
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

