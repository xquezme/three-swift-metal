---
title: "SceneFog"
sidebar_label: "SceneFog"
description: "A fog implementation that can be assigned to a scene."
---

```swift title="Declaration"
public protocol SceneFog: AnyObject
```

A fog implementation that can be assigned to a scene.

Both `Fog` and `FogExp2` conform to this protocol.

## Properties

### name

```swift title="Declaration"
var name: String
```

The name of the fog.

### color

```swift title="Declaration"
var color: Color
```

The fog color.

## Methods

### cloneFog

```swift title="Declaration"
func cloneFog() -> any SceneFog
```

Returns a copy of the fog.

### toJSON

```swift title="Declaration"
func toJSON() -> [String: Any]
```

Serializes the fog into a JSON-compatible dictionary.

Defined in `Sources/ThreeObjects/Scene/Scene.swift` and module `ThreeObjects`.

