---
title: "MD2CharacterComplex"
sidebar_label: "MD2CharacterComplex"
description: "A controllable MD2 character with speed, orientation, and animation blending state."
---

```swift title="Declaration"
public final class MD2CharacterComplex
```

A controllable MD2 character with speed, orientation, and animation blending state.

```js
const character = new MD2CharacterComplex();
character.loadParts( config );
```

```swift
let character = MD2CharacterComplex()
try await character.loadParts(config)
```

## Nested Types

### Controls

```swift title="Declaration"
public struct Controls: Sendable
```

Input controls for movement and actions.

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### moveForward

```swift title="Declaration"
public var moveForward = false
```

##### moveBackward

```swift title="Declaration"
public var moveBackward = false
```

##### moveLeft

```swift title="Declaration"
public var moveLeft = false
```

##### moveRight

```swift title="Declaration"
public var moveRight = false
```

##### crouch

```swift title="Declaration"
public var crouch = false
```

##### jump

```swift title="Declaration"
public var jump = false
```

### WeaponConfig

```swift title="Declaration"
public struct WeaponConfig: Sendable
```

#### Initializers

##### init

```swift title="Declaration"
public init(file: String, skin: String)
```

#### Properties

##### file

```swift title="Declaration"
public var file: String
```

##### skin

```swift title="Declaration"
public var skin: String
```

### Config

```swift title="Declaration"
public struct Config: Sendable
```

#### Properties

##### baseUrl

```swift title="Declaration"
public var baseUrl: String
```

##### body

```swift title="Declaration"
public var body: String
```

##### skins

```swift title="Declaration"
public var skins: [String]
```

##### weapons

```swift title="Declaration"
public var weapons: [WeaponConfig]
```

##### animations

```swift title="Declaration"
public var animations: [String: String]
```

##### walkSpeed

```swift title="Declaration"
public var walkSpeed: CGFloat
```

##### crouchSpeed

```swift title="Declaration"
public var crouchSpeed: CGFloat
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Properties

### scale

```swift title="Declaration"
public var scale: CGFloat = 1
```

### animationFPS

```swift title="Declaration"
public var animationFPS: CGFloat = 6
```

### transitionFrames

```swift title="Declaration"
public var transitionFrames: Int = 15
```

### maxSpeed

```swift title="Declaration"
public var maxSpeed: CGFloat = 275
```

### maxReverseSpeed

```swift title="Declaration"
public var maxReverseSpeed: CGFloat = -275
```

### frontAcceleration

```swift title="Declaration"
public var frontAcceleration: CGFloat = 600
```

### backAcceleration

```swift title="Declaration"
public var backAcceleration: CGFloat = 600
```

### frontDeceleration

```swift title="Declaration"
public var frontDeceleration: CGFloat = 600
```

### angularSpeed

```swift title="Declaration"
public var angularSpeed: CGFloat = 2.5
```

### root

```swift title="Declaration"
public var root = Object3D()
```

### meshBody

```swift title="Declaration"
public var meshBody: Mesh?
```

### meshWeapon

```swift title="Declaration"
public var meshWeapon: Mesh?
```

### controls

```swift title="Declaration"
public var controls: Controls? = Controls()
```

### skinsBody

```swift title="Declaration"
public var skinsBody: [Texture] = []
```

### skinsWeapon

```swift title="Declaration"
public var skinsWeapon: [Texture] = []
```

### weapons

```swift title="Declaration"
public var weapons: [Mesh] = []
```

### currentSkin

```swift title="Declaration"
public var currentSkin: Int?
```

### onLoadComplete

```swift title="Declaration"
public var onLoadComplete: (() -> Void)?
```

### meshes

```swift title="Declaration"
public var meshes: [Mesh] = []
```

### animations

```swift title="Declaration"
public var animations: [String: String] = [:]
```

### loadCounter

```swift title="Declaration"
public var loadCounter = 0
```

### speed

```swift title="Declaration"
public var speed: CGFloat = 0
```

### bodyOrientation

```swift title="Declaration"
public var bodyOrientation: CGFloat = 0
```

### walkSpeed

```swift title="Declaration"
public var walkSpeed: CGFloat = 275
```

### crouchSpeed

```swift title="Declaration"
public var crouchSpeed: CGFloat = 137.5
```

### activeAnimation

```swift title="Declaration"
public var activeAnimation: String?
```

### oldAnimation

```swift title="Declaration"
public var oldAnimation: String?
```

### blendCounter

```swift title="Declaration"
public var blendCounter: Int = 0
```

## Methods

### enableShadows

```swift title="Declaration"
public func enableShadows(_ enable: Bool)
```

### setVisible

```swift title="Declaration"
public func setVisible(_ enable: Bool)
```

### shareParts

```swift title="Declaration"
public func shareParts(_ original: MD2CharacterComplex)
```

### loadParts

```swift title="Declaration"
public func loadParts(_ config: Config) async throws
```

### setPlaybackRate

```swift title="Declaration"
public func setPlaybackRate(_ rate: CGFloat)
```

### setWireframe

```swift title="Declaration"
public func setWireframe(_ wireframeEnabled: Bool)
```

### setSkin

```swift title="Declaration"
public func setSkin(_ index: Int)
```

### setWeapon

```swift title="Declaration"
public func setWeapon(_ index: Int)
```

### setAnimation

```swift title="Declaration"
public func setAnimation(_ animationName: String)
```

### update

```swift title="Declaration"
public func update(_ delta: CGFloat)
```

### updateAnimations

```swift title="Declaration"
public func updateAnimations(_ delta: CGFloat)
```

### updateBehaviors

```swift title="Declaration"
public func updateBehaviors()
```

### updateMovementModel

```swift title="Declaration"
public func updateMovementModel(_ delta: CGFloat)
```

Defined in `Sources/ThreeLoaders/Models/MD2CharacterComplex.swift` and module `ThreeLoaders`.

