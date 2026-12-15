---
title: "TSWSceneFog"
sidebar_label: "TSWSceneFog"
description: "Public class TSWSceneFog in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSceneFog: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public init(fog: TSWFog)
```

### init (3)

```swift title="Declaration"
public init(fogExp2: TSWFogExp2)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### color

```swift title="Declaration"
@objc public var color: TSWColor
```

### json

```swift title="Declaration"
@objc public var json: [String: Any]
```

## Methods

### cloneFog

```swift title="Declaration"
@objc public func cloneFog() -> TSWSceneFog?
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

