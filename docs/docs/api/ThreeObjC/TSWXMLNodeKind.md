---
title: "TSWXMLNodeKind"
sidebar_label: "TSWXMLNodeKind"
description: "Objective-C facade for fallback XML node kinds."
---

```swift title="Declaration"
@objc(TSWXMLNodeKind) public final class TSWXMLNodeKind: NSObject
```

Objective-C facade for fallback XML node kinds.

## Initializers

### init

```swift title="Declaration"
public init(kind: XMLNodeKind)
```

Creates a facade around a node kind.

## Properties

### kind

```swift title="Declaration"
public let kind: XMLNodeKind
```

The wrapped kind.

### element

```swift title="Declaration"
@objc public static var element: TSWXMLNodeKind
```

The element kind constant.

Defined in `Sources/ThreeObjC/Helpers/TSWXMLFallbackFacades.swift` and module `ThreeObjC`.

