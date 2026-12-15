---
title: "TSWPropertyBindingTarget"
sidebar_label: "TSWPropertyBindingTarget"
description: "Public class TSWPropertyBindingTarget in ThreeObjC."
---

```swift title="Declaration"
public final class TSWPropertyBindingTarget: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### path

```swift title="Declaration"
@objc public var path: String
```

### parsedPath

```swift title="Declaration"
@objc public var parsedPath: TSWPropertyBindingParsedPath?
```

### rootNode

```swift title="Declaration"
@objc public var rootNode: TSWAnimationRoot?
```

## Methods

### getValue

```swift title="Declaration"
public func getValue(_ buffer: [CGFloat], offset: Int) -> [NSNumber]
```

### setValue

```swift title="Declaration"
public func setValue(_ buffer: [CGFloat], offset: Int)
```

### bind

```swift title="Declaration"
@objc public func bind()
```

### unbind

```swift title="Declaration"
@objc public func unbind()
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimationPostEffectsFacades.swift` and module `ThreeObjC`.

