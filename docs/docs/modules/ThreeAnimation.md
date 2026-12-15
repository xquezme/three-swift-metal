---
title: ThreeAnimation
sidebar_label: ThreeAnimation
description: Keyframe animation, mixers, and property binding following the Three.js API.
sidebar_position: 10
---
Animate objects with keyframe tracks, mixers, and property binding.

## Playback

```js
const mixer = new THREE.AnimationMixer( mesh );
const action = mixer.clipAction( clip );
action.setLoop( THREE.LoopRepeat, 3 );
action.play();
mixer.update( delta );
```

```swift
let mixer = AnimationMixer(mesh)
let action = mixer.clipAction(clip)
action.setLoop(LoopRepeat, 3)
action.play()
mixer.update(delta)
```

## Keyframe tracks

```js
const track = new THREE.VectorKeyframeTrack( '.position', [ 0, 1 ], [ 0, 0, 0, 1, 2, 3 ] );
const clip = new THREE.AnimationClip( 'Move', 1, [ track ] );
```

```swift
let track = VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 1, 2, 3])
let clip = AnimationClip("Move", 1, [track])
```

## Property binding

```js
const binding = new THREE.PropertyBinding( mesh, '.material.opacity' );
binding.bind();
binding.setValue( [ 0.5 ], 0 );
```

```swift
let binding = PropertyBinding(mesh, ".material.opacity")
binding.bind()
binding.setValue([0.5], 0)
```
