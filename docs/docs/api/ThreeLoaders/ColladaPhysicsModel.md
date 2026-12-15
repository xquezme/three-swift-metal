---
title: "ColladaPhysicsModel"
sidebar_label: "ColladaPhysicsModel"
description: "A parsed physics model."
---

```swift title="Declaration"
public struct ColladaPhysicsModel: Sendable, Equatable
```

A parsed physics model.

## Properties

### name

```swift title="Declaration"
public var name: String = ""
/// Rigid bodies keyed by name.
```

The model name.

### rigidBodies

```swift title="Declaration"
public var rigidBodies: [String: ColladaPhysicsRigidBody] = [:]
```

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

