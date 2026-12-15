---
title: ThreeTextures
sidebar_label: ThreeTextures
description: Texture models and native image, canvas, and video sources.
sidebar_position: 4
---
Use texture types and native image, canvas, and video sources. Browser image and video elements map to CoreGraphics, CoreVideo, and AVFoundation sources while
texture classes keep Three.js names, defaults, and behavior.

## Data textures

```js
const data = new Uint8Array( 4 * 4 * 4 );
const texture = new THREE.DataTexture( data, 4, 4 );
texture.needsUpdate = true;
```

```swift
let data = TypedArray.uint8([UInt8](repeating: 255, count: 4 * 4 * 4))
let texture = DataTexture(data, 4, 4)
texture.needsUpdate = true
```

## Native image sources

```js
const texture = new THREE.Texture( image );
texture.wrapS = THREE.RepeatWrapping;
```

```swift
let texture = Texture(.cgImage(cgImage))
texture.wrapS = RepeatWrapping
```

## Canvas textures

```js
const canvas = document.createElement( 'canvas' );
const texture = new THREE.CanvasTexture( canvas );
```

```swift
let canvas = CGContextCanvas(width: 256, height: 256)
let texture = CanvasTexture(canvas)
```

## Video textures

```js
const video = document.getElementById( 'video' );
const texture = new THREE.VideoTexture( video );
```

```swift
let source = VideoFrameSource(videoOutput)
let texture = VideoTexture(source)
```
