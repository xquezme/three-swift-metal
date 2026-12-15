---
title: "Gyroscope"
sidebar_label: "Gyroscope"
description: "An object that takes its position from the scene hierarchy but uses its local rotation as world rotation."
---

```swift title="Declaration"
public final class Gyroscope: Object3D
```

An object that takes its position from the scene hierarchy but uses its local rotation as world rotation.

```js
const gyroscope = new Gyroscope();
parent.add( gyroscope );
```

```swift
let gyroscope = Gyroscope()
parent.add(gyroscope)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Methods

### updateMatrixWorld

```swift title="Declaration"
public override func updateMatrixWorld(_ force: Bool = false)
```

Defined in `Sources/ThreeHelpers/Effects/Gyroscope.swift` and module `ThreeHelpers`.

