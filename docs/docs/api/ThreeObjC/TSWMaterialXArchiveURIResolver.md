---
title: "TSWMaterialXArchiveURIResolver"
sidebar_label: "TSWMaterialXArchiveURIResolver"
description: "Public class TSWMaterialXArchiveURIResolver in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXArchiveURIResolver: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(handler: @escaping @MainActor @Sendable (String) -> String?)
```

## Methods

### resolve

```swift title="Declaration"
@objc(resolveURI:) public func resolve(_ uri: String) -> String?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

