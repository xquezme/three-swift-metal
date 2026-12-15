---
title: "RaycasterCamera"
sidebar_label: "RaycasterCamera"
description: "A camera usable by Raycaster.setFromCamera(_:_:)."
---

```swift title="Declaration"
public protocol RaycasterCamera: CameraMatrixSource
```

A camera usable by `Raycaster.setFromCamera(_:_:)`.

```js
raycaster.setFromCamera( pointer, camera );
```

```swift
raycaster.setFromCamera(pointer, camera)
```

## Properties

### isPerspectiveCamera

```swift title="Declaration"
var isPerspectiveCamera: Bool
```

### isOrthographicCamera

```swift title="Declaration"
var isOrthographicCamera: Bool
```

### type

```swift title="Declaration"
var type: String
```

Defined in `Sources/ThreeCore/Core/Raycaster.swift` and module `ThreeCore`.

