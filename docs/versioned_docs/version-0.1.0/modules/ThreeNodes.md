---
title: ThreeNodes
sidebar_label: ThreeNodes
description: Node graph, TSL authoring, and node materials following the Three.js node system API.
sidebar_position: 6
---

`ThreeNodes` migrates the Three.js node system and TSL (Three.js shading language) to Swift. Node graphs are built with the same node classes and free functions as the JavaScript API and are lowered to Metal Shading Language at render time by `NodeBuilder`.

## Node materials

`NodeMaterial` is a `Material` whose surface is defined by node properties. `colorNode` drives the fragment color, `opacityNode` drives alpha, `positionNode` offsets local vertex positions, and `vertexNode` or `fragmentNode` replace the complete clip-space position or fragment output. `MeshBasicNodeMaterial` is the unlit basic material variant.

```js
const material = new THREE.MeshBasicNodeMaterial();
material.colorNode = THREE.color( 0xff0000 );
material.positionNode = THREE.positionLocal.add( new THREE.Vector3( 0, 0.1, 0 ) );
const mesh = new THREE.Mesh( geometry, material );
```

```swift
let material = MeshBasicNodeMaterial()
material.colorNode = color(0xff0000)
material.positionNode = positionLocal().add(vec3(0, 0.1, 0))
let mesh = Mesh(geometry, material)
```

`NodeMaterial` can also use its own `color` and `map` properties like `MeshBasicMaterial`, applying the map through a generated `TextureNode`. Vertex colors, transparent blending, depth, side culling, and alpha testing are honored by `MetalRenderer`.

## TSL authoring

TSL constructors and math functions are free functions in `ThreeNodes`. Node values expose chainable methods for operators and shader math.

```js
const glow = THREE.mix( THREE.color( 0xff0000 ), THREE.color( 0x0000ff ), THREE.uv().x );
const material = new THREE.NodeMaterial();
material.colorNode = glow;
```

```swift
let glow = mix(color(0xff0000), color(0x0000ff), uv().x)
let material = NodeMaterial()
material.colorNode = glow
```

Swizzles are available as properties (`v.xyz`, `v.rgb`, `v.x`) and through `split(_:)`. `Node.get(_:)` reads structure members.

## Uniforms, textures, and accessors

Uniform nodes pack values into a generated constant buffer. Uniform values can be updated between frames without changing the generated shader. Texture nodes declare 2D texture and sampler bindings and sample with the uploader's sampler state.

```js
const tint = THREE.uniform( new THREE.Color( 0x00ff00 ) );
tint.value.setHex( 0xff0000 );
const material = new THREE.NodeMaterial();
material.colorNode = THREE.texture( map ).mul( tint );
```

```swift
let tint = UniformNode(Color(0x00ff00), nodeType: "color")
tint.setValue(Color(0xff0000))
let material = NodeMaterial()
material.colorNode = texture(map).mul(tint)
```

Position, normal, UV, camera, and model accessors read standard vertex attributes in the vertex stage and interpolated varyings in the fragment stage. `positionLocal()`, `positionWorld()`, `positionView()`, `normalLocal()`, `normalView()`, `normalWorld()`, `uv()`, and `cameraPosition()` cover the common surface inputs.

## Functions, conditionals, and loops

`Fn` defines a reusable user function from a node closure. Functions can accept scalar and vector inputs, use uniforms and textures, and return a value. `select` and `ConditionalNode` build branching expressions; `If` and `Loop` emit statement blocks inside functions.

```js
const scale = THREE.Fn( ( [ x ] ) => x.mul( 2.0 ) ).setLayout( { name: 'scale', type: 'float', inputs: [ { name: 'x', type: 'float' } ] } );
const material = new THREE.NodeMaterial();
material.colorNode = THREE.vec3( scale( THREE.uv().x ), 0, 0 );
```

```swift
let scale = Fn("scale", inputs: [("x", "float")], returnType: "float") { args, _ in
    return args[0].mul(2.0)
}
let material = NodeMaterial()
material.colorNode = vec3(scale.call(uv().x), 0, 0)
```

```js
const material = new THREE.NodeMaterial();
material.colorNode = THREE.Fn( ( [ sum ] ) => {
    return sum.mul( 0.5 );
} )( THREE.float( 1 ) );
```

```swift
let half = Fn("half", inputs: [("sum", "float")], returnType: "float") { args, _ in
    return args[0].mul(0.5)
}
let material = NodeMaterial()
material.colorNode = half.call(float(1))
```

## Scope

The implementation covers the core graph, MSL builder, TSL operators and math, accessors, texture sampling, user functions, conditionals, loops, structures, and unlit `NodeMaterial` rendering.
