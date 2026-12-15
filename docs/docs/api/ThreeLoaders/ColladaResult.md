---
title: "ColladaResult"
sidebar_label: "ColladaResult"
description: "The result of loading a Collada document."
---

```swift title="Declaration"
public struct ColladaResult
```

The result of loading a Collada document.

```js
const loader = new ColladaLoader();
const result = await loader.loadAsync( 'models/collada/elf/elf.dae' );
scene.add( result.scene );
```

```swift
let loader = ColladaLoader()
let result = try await loader.loadAsync("models/collada/elf/elf.dae")
scene.add(result.scene)
```

## Properties

### scene

```swift title="Declaration"
public let scene: Group
```

The composed scene group.

### animations

```swift title="Declaration"
public let animations: [AnimationClip]
```

Animation clips defined by the document.

### kinematics

```swift title="Declaration"
public let kinematics: [String: Any]
```

Kinematics metadata defined by the document.

### library

```swift title="Declaration"
public let library: [String: Any]
```

Identifiers of the parsed library entries.

Defined in `Sources/ThreeLoaders/Models/ColladaLoader.swift` and module `ThreeLoaders`.

