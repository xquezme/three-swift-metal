---
title: "DebugEnvironment"
sidebar_label: "DebugEnvironment"
description: "A simple room environment for development lighting."
---

```swift title="Declaration"
public final class DebugEnvironment: Scene
```

A simple room environment for development lighting.

```js
const environment = new DebugEnvironment();
const envMap = pmremGenerator.fromScene( environment ).texture;
```

```swift
let environment = DebugEnvironment()
let environmentMap = pmremGenerator.fromScene(environment).texture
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

Defined in `Sources/ThreeHelpers/Lights/DebugEnvironment.swift` and module `ThreeHelpers`.

