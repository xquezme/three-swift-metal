---
title: "AudioListener"
sidebar_label: "AudioListener"
description: "A virtual listener for positional and non-positional audio in the scene."
---

```swift title="Declaration"
open class AudioListener: Object3D
```

A virtual listener for positional and non-positional audio in the scene.

A listener is usually added as a child of the camera so the camera transform drives
the listening position and orientation. It is a required constructor argument for
`Audio` and `PositionalAudio`.

```js
const listener = new THREE.AudioListener();
camera.add( listener );
```

```swift
let listener = AudioListener()
camera.add(listener)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Creates a listener connected to the shared audio context destination.

## Properties

### context

```swift title="Declaration"
public let context: AudioContext
```

The audio context shared with the listener's audio sources.

### gain

```swift title="Declaration"
public let gain: AVAudioMixerNode
```

The mixer node used for master volume control.

### filter

```swift title="Declaration"
public private(set) var filter: AVAudioNode?
```

The optional filter inserted between the gain node and the destination.

### timeDelta

```swift title="Declaration"
public private(set) var timeDelta: CGFloat = 0
```

The time delta in seconds measured by the most recent `updateMatrixWorld(_:)` call.

## Methods

### getInput

```swift title="Declaration"
public func getInput() -> AVAudioMixerNode
```

Returns the listener's input node.

### removeFilter

```swift title="Declaration"
public func removeFilter() -> Self
```

Removes the current filter from the listener.

### getFilter

```swift title="Declaration"
public func getFilter() -> AVAudioNode?
```

Returns the current listener filter.

### setFilter

```swift title="Declaration"
public func setFilter(_ value: AVAudioNode) -> Self
```

Inserts a filter between the listener gain and the context destination.

### getMasterVolume

```swift title="Declaration"
public func getMasterVolume() -> CGFloat
```

Returns the application master volume.

### setMasterVolume

```swift title="Declaration"
public func setMasterVolume(_ value: CGFloat) -> Self
```

Sets the application master volume, affecting all audio nodes in the scene.

### updateMatrixWorld

```swift title="Declaration"
open override func updateMatrixWorld(_ force: Bool = false)
```

Updates the listener transform and applies it to registered positional panners.

Defined in `Sources/ThreeAudio/Core/AudioListener.swift` and module `ThreeAudio`.

