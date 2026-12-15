---
title: "TSWCSM"
sidebar_label: "TSWCSM"
description: "Public class TSWCSM in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCSM: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWCSMOptions)
```

## Properties

### cascades

```swift title="Declaration"
@objc public var cascades: Int
```

### breaks

```swift title="Declaration"
@objc public var breaks: [CGFloat]
```

### lightCount

```swift title="Declaration"
@objc public var lightCount: Int
```

### fade

```swift title="Declaration"
@objc public var fade: Bool
```

## Methods

### update

```swift title="Declaration"
@objc public func update()
```

### setupMaterial

```swift title="Declaration"
@objc(setupMaterial:) public func setupMaterial(_ material: TSWMaterial)
```

### remove

```swift title="Declaration"
@objc public func remove()
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWCSM.swift` and module `ThreeObjC`.

