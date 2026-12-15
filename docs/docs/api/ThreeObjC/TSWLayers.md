---
title: "TSWLayers"
sidebar_label: "TSWLayers"
description: "Public class TSWLayers in ThreeObjC."
---

```swift title="Declaration"
public final class TSWLayers: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### mask

```swift title="Declaration"
@objc public var mask: UInt32
```

## Methods

### setLayer

```swift title="Declaration"
@objc(setLayer:) public func setLayer(_ layer: Int)
```

### enableLayer

```swift title="Declaration"
@objc(enableLayer:) public func enableLayer(_ layer: Int)
```

### disableLayer

```swift title="Declaration"
@objc(disableLayer:) public func disableLayer(_ layer: Int)
```

### toggleLayer

```swift title="Declaration"
@objc(toggleLayer:) public func toggleLayer(_ layer: Int)
```

### enableAll

```swift title="Declaration"
@objc public func enableAll()
```

### disableAll

```swift title="Declaration"
@objc public func disableAll()
```

### test

```swift title="Declaration"
@objc(test:) public func test(_ layers: TSWLayers) -> Bool
```

### isEnabled

```swift title="Declaration"
@objc(isEnabled:) public func isEnabled(_ layer: Int) -> Bool
```

Defined in `Sources/ThreeObjC/Core/TSWMathAndCoreExtras.swift` and module `ThreeObjC`.

