---
title: ThreeMaterials
sidebar_label: ThreeMaterials
description: Material models and built-in materials following the Three.js API.
sidebar_position: 5
---
Use the material base class and built-in mesh, line, point, sprite, shadow, and shader materials. The module includes the
`Material` base class, the built-in mesh, line, point, sprite, shadow, and shader materials,
and shared enums with top-level compatibility constants.

## Standard material

```js
const material = new THREE.MeshStandardMaterial( {
  color: 0x00ff00,
  roughness: 0.5,
  metalness: 0.1
} );
```

```swift
let material = MeshStandardMaterial(parameters: .init(
    color: 0x00ff00,
    roughness: 0.5,
    metalness: 0.1
))
```

## Mutating properties

```js
material.color.setHex( 0xff0000 );
material.transparent = true;
material.dispose();
```

```swift
material.color.setHex(0xff0000)
material.transparent = true
material.dispose()
```

## Custom shaders

```js
const shader = new THREE.ShaderMaterial( {
  uniforms: { time: { value: 0 } },
  vertexShader: 'void main() { gl_Position = vec4( position, 1.0 ); }',
  fragmentShader: 'void main() { gl_FragColor = vec4( 1.0 ); }'
} );
```

```swift
let shader = ShaderMaterial(parameters: .init(
    uniforms: ["time": Uniform(0.0)],
    vertexShader: "void main() { gl_Position = vec4( position, 1.0 ); }",
    fragmentShader: "void main() { gl_FragColor = vec4( 1.0 ); }"
))
```

## Material parameters

```js
const material = new THREE.MeshPhysicalMaterial( { clearcoat: 1.0, ior: 1.4 } );
```

```swift
let material = MeshPhysicalMaterial(parameters: .init(clearcoat: 1.0, ior: 1.4))
```
