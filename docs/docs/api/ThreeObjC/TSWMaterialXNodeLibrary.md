---
title: "TSWMaterialXNodeLibrary"
sidebar_label: "TSWMaterialXNodeLibrary"
description: "Public class TSWMaterialXNodeLibrary in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMaterialXNodeLibrary: NSObject
```

## Properties

### elements

```swift title="Declaration"
@objc public static var elements: [TSWMaterialXLibraryNode]
```

### mtlXLibrary

```swift title="Declaration"
@objc public static var mtlXLibrary: [String: TSWMaterialXLibraryNode]
```

## Methods

### install

```swift title="Declaration"
@objc(installInContext:) public static func install(in context: TSWMaterialXCompileContext)
```

### install (2)

```swift title="Declaration"
@objc(installInDocument:) public static func install(in document: TSWMaterialXDocument)
```

### makeCompileContext

```swift title="Declaration"
@objc(makeCompileContextWithUVSpace:) public static func makeCompileContext(
    uvSpace: String
) -> TSWMaterialXCompileContext
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades2.swift` and module `ThreeObjC`.

