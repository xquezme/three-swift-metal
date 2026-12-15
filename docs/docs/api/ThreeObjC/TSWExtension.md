---
title: "TSWExtension"
sidebar_label: "TSWExtension"
description: "Public class TSWExtension in ThreeObjC."
---

```swift title="Declaration"
public class TSWExtension: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithName:options:) public init(_ name: String, options: TSWTabOptions)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### isExtension

```swift title="Declaration"
@objc public var isExtension: Bool
```

## Methods

### initialize

```swift title="Declaration"
@objc(initializeInspector:) public func initialize(inspector: TSWInspector)
```

### serialize

```swift title="Declaration"
@objc(serialize) public func serialize() -> [String: Any]?
```

### deserialize

```swift title="Declaration"
@objc(deserialize:) public func deserialize(_ data: [String: Any])
```

### save

```swift title="Declaration"
@objc(save) public func save()
```

### onOrientationChange

```swift title="Declaration"
@objc(onOrientationChange:) public func onOrientationChange(_ event: TSWEvent?)
```

### onLayoutChange

```swift title="Declaration"
@objc(onLayoutChange:) public func onLayoutChange(_ event: TSWEvent?)
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

