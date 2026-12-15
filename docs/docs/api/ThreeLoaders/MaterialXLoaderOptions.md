---
title: "MaterialXLoaderOptions"
sidebar_label: "MaterialXLoaderOptions"
description: "Options passed to MaterialXLoader parsing methods."
---

```swift title="Declaration"
public struct MaterialXLoaderOptions
```

Options passed to `MaterialXLoader` parsing methods.

## Properties

### path

```swift title="Declaration"
public var path: String?
```

Base path used for resource resolution.

### materialName

```swift title="Declaration"
public var materialName: String?
```

Restricts translation to one material name.

### uvSpace

```swift title="Declaration"
public var uvSpace: String?
```

Texture UV space, `"bottom-left"` or `"top-left"`.

### interfaceValidator

```swift title="Declaration"
public var interfaceValidator: MaterialXInterfaceValidator?
```

Validates node interfaces before translation.

### nodeResolver

```swift title="Declaration"
public var nodeResolver: MaterialXNodeResolver?
```

Resolves TSL nodes before the built-in library.

### throwOnErrors

```swift title="Declaration"
public var throwOnErrors: Bool = true
```

Throws translation errors instead of only reporting them.

### archiveResolver

```swift title="Declaration"
public var archiveResolver: MaterialXArchiveURIResolver?
```

Optional archive resolver for `.mtlx.zip` resources.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXLoader.swift` and module `ThreeLoaders`.

