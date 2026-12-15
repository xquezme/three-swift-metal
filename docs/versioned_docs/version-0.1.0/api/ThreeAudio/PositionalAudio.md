---
title: "PositionalAudio"
sidebar_label: "PositionalAudio"
description: "A positional audio object that is spatialized with an AVAudioEnvironmentNode."
---

```swift title="Declaration"
open class PositionalAudio: Audio
```

A positional audio object that is spatialized with an `AVAudioEnvironmentNode`.

```js
const listener = new THREE.AudioListener();
const sound = new THREE.PositionalAudio( listener );
sound.setBuffer( buffer );
sound.setRefDistance( 20 );
sound.play();
```

```swift
let listener = AudioListener()
let sound = PositionalAudio(listener)
sound.setBuffer(buffer)
sound.setRefDistance(20)
sound.play()
```

## Initializers

### init

```swift title="Declaration"
public required convenience init()
```

Creates a positional audio object with a standalone listener.

### init (2)

```swift title="Declaration"
public required init(_ listener: AudioListener)
```

Creates a positional audio object attached to the given listener.

## Properties

### panner

```swift title="Declaration"
public let panner: AVAudioEnvironmentNode
```

The environment node that spatializes the audio source.

### coneInnerAngle

```swift title="Declaration"
public private(set) var coneInnerAngle: Float = 360
```

The inner angle of the directional cone, in degrees.

AVAudioEnvironmentNode has no cone model; the value is retained for API parity.

### coneOuterAngle

```swift title="Declaration"
public private(set) var coneOuterAngle: Float = 360
```

The outer angle of the directional cone, in degrees.

AVAudioEnvironmentNode has no cone model; the value is retained for API parity.

### coneOuterGain

```swift title="Declaration"
public private(set) var coneOuterGain: Float = 0
```

The gain outside the directional cone.

AVAudioEnvironmentNode has no cone model; the value is retained for API parity.

## Methods

### connect

```swift title="Declaration"
open override func connect() -> Self
```

Connects the source through the filters to the positional panner and gain.

### disconnect

```swift title="Declaration"
open override func disconnect() -> Self
```

Disconnects the panner from the gain node.

### getOutput

```swift title="Declaration"
open override func getOutput() -> AVAudioEnvironmentNode
```

Returns the positional panner node.

### getRefDistance

```swift title="Declaration"
public func getRefDistance() -> Float
```

Returns the current reference distance.

### setRefDistance

```swift title="Declaration"
public func setRefDistance(_ value: Float) -> Self
```

Sets the reference distance at which volume reduction starts.

### getRolloffFactor

```swift title="Declaration"
public func getRolloffFactor() -> Float
```

Returns the current rolloff factor.

### setRolloffFactor

```swift title="Declaration"
public func setRolloffFactor(_ value: Float) -> Self
```

Sets how quickly volume is reduced as the source moves away from the listener.

### getDistanceModel

```swift title="Declaration"
public func getDistanceModel() -> AudioDistanceModel
```

Returns the current distance model.

### setDistanceModel

```swift title="Declaration"
public func setDistanceModel(_ value: AudioDistanceModel) -> Self
```

Sets the distance attenuation model.

### getMaxDistance

```swift title="Declaration"
public func getMaxDistance() -> Float
```

Returns the current maximum distance.

### setMaxDistance

```swift title="Declaration"
public func setMaxDistance(_ value: Float) -> Self
```

Sets the maximum distance after which volume is not reduced further.

### setDirectionalCone

```swift title="Declaration"
public func setDirectionalCone(
    _ coneInnerAngle: Float,
    _ coneOuterAngle: Float,
    _ coneOuterGain: Float
) -> Self
```

Sets the directional cone in which the audio can be heard.

### getConeInnerAngle

```swift title="Declaration"
public func getConeInnerAngle() -> Float
```

Returns the stored inner cone angle in degrees.

### getConeOuterAngle

```swift title="Declaration"
public func getConeOuterAngle() -> Float
```

Returns the stored outer cone angle in degrees.

### getConeOuterGain

```swift title="Declaration"
public func getConeOuterGain() -> Float
```

Returns the stored gain outside the cone.

### updateMatrixWorld

```swift title="Declaration"
open override func updateMatrixWorld(_ force: Bool = false)
```

Updates the source position in the audio environment.

Position updates are skipped while playback is controlled and not playing.

Defined in `Sources/ThreeAudio/PositionalAudio.swift` and module `ThreeAudio`.

