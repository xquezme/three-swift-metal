---
title: "UniformsUtils"
sidebar_label: "UniformsUtils"
description: "Utilities for cloning and merging shader uniform definitions."
---

```swift title="Declaration"
public enum UniformsUtils
```

Utilities for cloning and merging shader uniform definitions.

```js
const merged = THREE.UniformsUtils.mergeUniforms( [ uniformsA, uniformsB ] );
```

```swift
let merged = UniformsUtils.mergeUniforms([["color": Uniform(Color(0xffffff))]])
```

## Methods

### cloneUniforms

```swift title="Declaration"
public static func cloneUniforms(_ source: [String: Uniform]) -> [String: Uniform]
```

Returns a deep copy of uniform definitions.

### mergeUniforms

```swift title="Declaration"
public static func mergeUniforms(_ groups: [[String: Uniform]]) -> [String: Uniform]
```

Merges uniform definitions into a single deep-copied dictionary.

### cloneUniformsGroups

```swift title="Declaration"
public static func cloneUniformsGroups(_ source: [UniformsGroup]) -> [UniformsGroup]
```

Returns deep copies of a list of uniforms groups.

Defined in `Sources/ThreeCore/Uniforms/UniformsUtils.swift` and module `ThreeCore`.

