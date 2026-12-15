---
title: "MaterialXArchiveResolver"
sidebar_label: "MaterialXArchiveResolver"
description: "Resolves files stored inside a MaterialX archive."
---

```swift title="Declaration"
public final class MaterialXArchiveResolver
```

Resolves files stored inside a MaterialX archive.

## Initializers

### init

```swift title="Declaration"
public init(files: [String: Data])
```

## Methods

### resolve

```swift title="Declaration"
public func resolve(_ uri: String) -> Data?
```

Returns file bytes matching a URI path.

### dispose

```swift title="Declaration"
public func dispose()
```

Clears cached resolution state.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXArchive.swift` and module `ThreeLoaders`.

