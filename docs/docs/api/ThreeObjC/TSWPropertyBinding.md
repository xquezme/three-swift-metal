---
title: "TSWPropertyBinding"
sidebar_label: "TSWPropertyBinding"
description: "Public class TSWPropertyBinding in ThreeObjC."
---

```swift title="Declaration"
public final class TSWPropertyBinding: NSObject
```

## Initializers

### init

```swift title="Declaration"
public convenience init(rootObject: TSWObject3D, path: String)
```

### init (2)

```swift title="Declaration"
public convenience init(
    rootObject: TSWObject3D,
    path: String,
    parsedPath: TSWPropertyBindingParsedPath,
)
```

### init (3)

```swift title="Declaration"
public convenience init(rootGroup: TSWAnimationObjectGroup, path: String)
```

## Properties

### bindingTypeDirect

```swift title="Declaration"
@objc public static let bindingTypeDirect: Int = PropertyBinding.BindingType.direct.rawValue
```

### bindingTypeEntireArray

```swift title="Declaration"
@objc public static let bindingTypeEntireArray: Int = PropertyBinding.BindingType.entireArray.rawValue
```

### bindingTypeArrayElement

```swift title="Declaration"
@objc public static let bindingTypeArrayElement: Int = PropertyBinding.BindingType.arrayElement.rawValue
```

### bindingTypeHasFromToArray

```swift title="Declaration"
@objc public static let bindingTypeHasFromToArray: Int = PropertyBinding.BindingType.hasFromToArray.rawValue
```

### versioningNone

```swift title="Declaration"
@objc public static let versioningNone: Int = PropertyBinding.Versioning.none.rawValue
```

### versioningNeedsUpdate

```swift title="Declaration"
@objc public static let versioningNeedsUpdate: Int = PropertyBinding.Versioning.needsUpdate.rawValue
```

### versioningMatrixWorldNeedsUpdate

```swift title="Declaration"
@objc public static let versioningMatrixWorldNeedsUpdate: Int = PropertyBinding.Versioning.matrixWorldNeedsUpdate
```

### path

```swift title="Declaration"
@objc public var path: String
```

### parsedPath

```swift title="Declaration"
@objc public var parsedPath: TSWPropertyBindingParsedPath
```

### rootNode

```swift title="Declaration"
@objc public var rootNode: TSWAnimationRoot
```

### node

```swift title="Declaration"
@objc public var node: TSWObject3D?
```

### bindingType

```swift title="Declaration"
@objc public var bindingType: Int
```

### versioning

```swift title="Declaration"
@objc public var versioning: Int
```

### propertyName

```swift title="Declaration"
@objc public var propertyName: String?
```

### targetObject

```swift title="Declaration"
@objc public var targetObject: AnyObject?
```

## Methods

### bind

```swift title="Declaration"
public func bind()
```

### unbind

```swift title="Declaration"
public func unbind()
```

### getValue

```swift title="Declaration"
public func getValue(_ buffer: [CGFloat], offset: Int) -> [NSNumber]
```

### setValue

```swift title="Declaration"
public func setValue(_ buffer: [CGFloat], offset: Int)
```

### sanitizeNodeName

```swift title="Declaration"
public static func sanitizeNodeName(_ name: String) -> String
```

### parseTrackName

```swift title="Declaration"
public static func parseTrackName(_ trackName: String) throws -> TSWPropertyBindingParsedPath
```

### findNode

```swift title="Declaration"
public static func findNode(_ root: TSWObject3D, nodeName: String?) -> TSWObject3D?
```

Defined in `Sources/ThreeObjC/Helpers/TSWAnimationPostEffectsFacades.swift` and module `ThreeObjC`.

