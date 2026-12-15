---
title: "MaterialXNodeDef"
sidebar_label: "MaterialXNodeDef"
description: "A MaterialX standard library node definition."
---

```swift title="Declaration"
public struct MaterialXNodeDef: Sendable, Equatable
```

A MaterialX standard library node definition.

## Properties

### name

```swift title="Declaration"
public let name: String
```

### node

```swift title="Declaration"
public let node: String
```

### version

```swift title="Declaration"
public let version: String?
```

### isdefaultversion

```swift title="Declaration"
public let isdefaultversion: Bool
```

### inputs

```swift title="Declaration"
public let inputs: [String: MaterialXNodeDefInput]
```

### outputs

```swift title="Declaration"
public let outputs: [String: String]
```

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXNodeDefs.swift` and module `ThreeLoaders`.

