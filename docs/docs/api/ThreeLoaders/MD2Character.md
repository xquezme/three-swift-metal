---
title: "MD2Character"
sidebar_label: "MD2Character"
description: "A playable MD2 character composed of a body mesh and optional weapon meshes."
---

```swift title="Declaration"
public final class MD2Character
```

A playable MD2 character composed of a body mesh and optional weapon meshes.

```js
const character = new MD2Character();
character.loadParts( config );
```

```swift
let character = MD2Character()
try await character.loadParts(config)
```

## Nested Types

### WeaponConfig

```swift title="Declaration"
public struct WeaponConfig: Sendable
```

Weapon model and skin paths.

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

Asset configuration for `loadParts`.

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

### ConfigError

```swift title="Declaration"
public enum ConfigError: Error, Sendable
```

#### Enumeration Cases

##### missingBody

```swift title="Declaration"
case missingBody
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

### activeAnimationClipName

```swift title="Declaration"
public var activeAnimationClipName: String?
```

### activeClipName

```swift title="Declaration"
public var activeClipName: String?
```

### mixer

```swift title="Declaration"
public var mixer: AnimationMixer?
```

### onLoadComplete

```swift title="Declaration"
public var onLoadComplete: (() -> Void)?
```

### loadCounter

```swift title="Declaration"
public var loadCounter = 0
```

## Methods

### loadParts

```swift title="Declaration"
public func loadParts(_ config: Config) async throws
```

Loads the body, weapon models, and skin textures for a character.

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
public func setAnimation(_ clipName: String)
```

### syncWeaponAnimation

```swift title="Declaration"
public func syncWeaponAnimation()
```

### update

```swift title="Declaration"
public func update(_ delta: CGFloat)
```

Defined in `Sources/ThreeLoaders/Models/MD2Character.swift` and module `ThreeLoaders`.

