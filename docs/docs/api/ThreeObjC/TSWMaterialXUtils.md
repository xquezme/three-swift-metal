---
title: "TSWMaterialXUtils"
sidebar_label: "TSWMaterialXUtils"
description: "Public class TSWMaterialXUtils in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXUtils: NSObject
```

## Properties

### textureAddressModes

```swift title="Declaration"
@objc public static var textureAddressModes: [String]
```

## Methods

### normalizeSpaceName

```swift title="Declaration"
@objc(normalizeSpaceNameWithValue:fallback:) public static func normalizeSpaceName(
    _ value: String?,
    fallback: String,
) -> String
```

### isBooleanNode

```swift title="Declaration"
@objc public static func isBooleanNode(_ nodeType: String?) -> Bool
```

### toBooleanNode

```swift title="Declaration"
@objc public static func toBooleanNode(_ value: CGFloat) -> Bool
```

### getComponentCountForType

```swift title="Declaration"
@objc public static func getComponentCountForType(_ type: String) -> Int
```

### toVec3Channels

```swift title="Declaration"
@objc public static func toVec3Channels(_ input: TSWVector4) -> TSWVector3
```

### resolveTextureAddressMode

```swift title="Declaration"
@objc public static func resolveTextureAddressMode(_ value: String?) -> String?
```

Defined in `Sources/ThreeObjC/Materials/TSWMaterialXUtils.swift` and module `ThreeObjC`.

