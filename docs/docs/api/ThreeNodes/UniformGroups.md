---
title: "UniformGroups"
sidebar_label: "UniformGroups"
description: "Shared uniform group definitions."
---

```swift title="Declaration"
public enum UniformGroups
```

Shared uniform group definitions.

## Properties

### frame

```swift title="Declaration"
public static let frame = UniformGroupNode(name: "frame", shared: true, order: 0, updateType: .frame)
```

Shared frame-updated uniforms.

### render

```swift title="Declaration"
public static let render = UniformGroupNode(name: "render", shared: true, order: 0, updateType: .render)
```

Shared render-updated uniforms.

### object

```swift title="Declaration"
public static let object = UniformGroupNode(name: "object", shared: false, order: 1, updateType: .object)
```

Object-scoped uniforms.

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

