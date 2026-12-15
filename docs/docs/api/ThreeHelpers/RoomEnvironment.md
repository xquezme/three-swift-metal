---
title: "RoomEnvironment"
sidebar_label: "RoomEnvironment"
description: "A scene that contains a basic room setup for image-based lighting."
---

```swift title="Declaration"
public final class RoomEnvironment: Scene
```

A scene that contains a basic room setup for image-based lighting.

```js
const environment = new RoomEnvironment();
const pmremGenerator = new THREE.PMREMGenerator( renderer );
const envMap = pmremGenerator.fromScene( environment ).texture;
scene.environment = envMap;
```

```swift
let environment = RoomEnvironment()
let environmentMap = pmremGenerator.fromScene(environment).texture
scene.environment = environmentMap
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Methods

### dispose

```swift title="Declaration"
public override func dispose()
```

Frees internal resources when the environment is no longer required.

Defined in `Sources/ThreeHelpers/Lights/RoomEnvironment.swift` and module `ThreeHelpers`.

