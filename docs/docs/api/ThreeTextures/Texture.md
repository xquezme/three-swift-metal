---
title: "Texture"
sidebar_label: "Texture"
description: "Base class for all textures."
---

```swift title="Declaration"
open class Texture: EventDispatcher
```

Base class for all textures.

After the initial use of a texture, its dimensions, format, and type cannot be changed.
Call `dispose()` and instantiate a new texture instead.

```js
const texture = new THREE.Texture( image );
texture.wrapS = THREE.RepeatWrapping;
texture.repeat.set( 2, 2 );
texture.needsUpdate = true;
```

```swift
let texture = Texture(.cgImage(cgImage))
texture.wrapS = RepeatWrapping
texture.repeat.set(2, 2)
texture.needsUpdate = true
```

## Initializers

### init

```swift title="Declaration"
public required override init()
```

### init (2)

```swift title="Declaration"
public init(
    _ image: ImageSource? = Texture.DEFAULT_IMAGE,
    _ mapping: TextureMapping = Texture.DEFAULT_MAPPING,
    _ wrapS: TextureWrapping = ClampToEdgeWrapping,
    _ wrapT: TextureWrapping = ClampToEdgeWrapping,
    _ magFilter: TextureFilter = LinearFilter,
    _ minFilter: TextureFilter = LinearMipmapLinearFilter,
    _ format: TextureFormat = RGBAFormat,
    _ type: TextureDataType = UnsignedByteType,
    _ anisotropy: Int = Texture.DEFAULT_ANISOTROPY,
    _ colorSpace: ColorSpace = NoColorSpace,
)
```

## Properties

### DEFAULT_IMAGE

```swift title="Declaration"
public static let DEFAULT_IMAGE: ImageSource? = nil
```

The default image for all textures.

### DEFAULT_MAPPING

```swift title="Declaration"
public static let DEFAULT_MAPPING: TextureMapping = UVMapping
```

The default mapping for all textures.

### DEFAULT_ANISOTROPY

```swift title="Declaration"
public static let DEFAULT_ANISOTROPY: Int = 1
```

The default anisotropy value for all textures.

### id

```swift title="Declaration"
public let id: Int
```

The ID of the texture.

### uuid

```swift title="Declaration"
public var uuid: String
```

The UUID of the texture.

### name

```swift title="Declaration"
public var name: String = ""
```

The name of the texture.

### source

```swift title="Declaration"
public var source: TextureSource
```

The shared data source of the texture.

### mipmaps

```swift title="Declaration"
public var mipmaps: [TextureMipmap] = []
```

User-defined mipmaps.

### mapping

```swift title="Declaration"
public var mapping: TextureMapping = Texture.DEFAULT_MAPPING
```

How the texture is applied to the object.

### channel

```swift title="Declaration"
public var channel: Int = 0
```

The UV attribute selected for mapping the texture.

### wrapS

```swift title="Declaration"
public var wrapS: TextureWrapping = ClampToEdgeWrapping
```

How the texture is wrapped horizontally.

### wrapT

```swift title="Declaration"
public var wrapT: TextureWrapping = ClampToEdgeWrapping
```

How the texture is wrapped vertically.

### magFilter

```swift title="Declaration"
public var magFilter: TextureFilter = LinearFilter
```

How the texture is sampled when a texel covers more than one pixel.

### minFilter

```swift title="Declaration"
public var minFilter: TextureFilter = LinearMipmapLinearFilter
```

How the texture is sampled when a texel covers less than one pixel.

### anisotropy

```swift title="Declaration"
public var anisotropy: Int = Texture.DEFAULT_ANISOTROPY
```

The number of anisotropic samples taken per pixel.

### format

```swift title="Declaration"
public var format: TextureFormat = RGBAFormat
```

The format of the texture.

### internalFormat

```swift title="Declaration"
public var internalFormat: String?
```

An optional internal GPU format override.

### type

```swift title="Declaration"
public var type: TextureDataType = UnsignedByteType
```

The data type of the texture.

### offset

```swift title="Declaration"
public var offset: Vector2 = Vector2(0, 0)
```

The offset of a single texture repetition in U and V.

### repeat

```swift title="Declaration"
public var `repeat`: Vector2 = Vector2(1, 1)
```

How many times the texture repeats in U and V.

### center

```swift title="Declaration"
public var center: Vector2 = Vector2(0, 0)
```

The point around which rotation occurs.

### rotation

```swift title="Declaration"
public var rotation: CGFloat = 0
```

The rotation around the center point, in radians.

### matrixAutoUpdate

```swift title="Declaration"
public var matrixAutoUpdate: Bool = true
```

Whether the UV transformation matrix is updated from the offset, repeat, rotation, and center.

### matrix

```swift title="Declaration"
public var matrix: Matrix3 = Matrix3()
```

The UV-transformation matrix of the texture.

### generateMipmaps

```swift title="Declaration"
public var generateMipmaps: Bool = true
```

Whether the renderer generates mipmaps for the texture.

### mipmapsAutoUpdate

```swift title="Declaration"
public var mipmapsAutoUpdate: Bool = true
```

Whether the renderer regenerates mipmaps automatically whenever the texture is uploaded.

### premultiplyAlpha

```swift title="Declaration"
public var premultiplyAlpha: Bool = false
```

Whether alpha is multiplied into the color channels when uploaded.

### flipY

```swift title="Declaration"
public var flipY: Bool = true
```

Whether the texture is flipped along the vertical axis when uploaded.

### unpackAlignment

```swift title="Declaration"
public var unpackAlignment: Int = 4
```

The alignment requirements for the start of each pixel row in memory.

### unpackRowLength

```swift title="Declaration"
public var unpackRowLength: Int = 0
```

The unpack row length used when uploading the texture, or `0` for tightly packed rows.

### unpackColorSpace

```swift title="Declaration"
public var unpackColorSpace: ColorSpace = NoColorSpace
```

The color space used to unpack the texture data.

### colorSpace

```swift title="Declaration"
public var colorSpace: ColorSpace = NoColorSpace
```

The color space of the texture.

### userData

```swift title="Declaration"
public var userData: [String: Any] = [:]
```

Custom data attached to the texture.

### updateRanges

```swift title="Declaration"
public var updateRanges: [UpdateRange] = []
```

Ranges of data marked for partial GPU upload.

### version

```swift title="Declaration"
public var version: Int = 0
```

Incremented whenever `needsUpdate` is set to `true`.

### onUpdate

```swift title="Declaration"
public var onUpdate: ((Texture) -> Void)?
```

A callback invoked when the renderer uploads the texture.

### renderTarget

```swift title="Declaration"
public weak var renderTarget: RenderTarget?
```

An optional back reference to the render target that owns the texture.

### isRenderTargetTexture

```swift title="Declaration"
public var isRenderTargetTexture: Bool = false
```

Whether this texture belongs to a render target.

### isArrayTexture

```swift title="Declaration"
public var isArrayTexture: Bool = false
```

Whether this texture should be handled as an array texture.

### pmremVersion

```swift title="Declaration"
public var pmremVersion: Int = 0
```

Incremented whenever `needsPMREMUpdate` is set to `true`.

### isPMREMTexture

```swift title="Declaration"
public var isPMREMTexture: Bool = false
```

Whether this texture is a prefiltered cube environment map generated by PMREM.

### normalized

```swift title="Declaration"
public var normalized: Bool = false
```

Whether 16-bit integer formats are normalized when sampled.

### width

```swift title="Declaration"
public var width: Int
```

The width of the texture in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The height of the texture in pixels.

### depth

```swift title="Declaration"
public var depth: Int
```

The depth of the texture in pixels.

### image

```swift title="Declaration"
public var image: ImageSource?
```

The image holding the texture data.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Indicates that the texture must be uploaded again.

### needsPMREMUpdate

```swift title="Declaration"
public var needsPMREMUpdate: Bool
```

Indicates that the PMREM must be regenerated for this texture.

## Methods

### updateMatrix

```swift title="Declaration"
public func updateMatrix()
```

Updates the UV-transformation matrix from the offset, repeat, rotation, and center properties.

### addUpdateRange

```swift title="Declaration"
public func addUpdateRange(_ start: Int, _ count: Int)
```

Adds a range of data to be updated on the GPU.

### clearUpdateRanges

```swift title="Declaration"
public func clearUpdateRanges()
```

Clears the update ranges.

### clone

```swift title="Declaration"
open func clone() -> Self
```

Returns a new texture with copied values from this instance.

### copy

```swift title="Declaration"
open func copy(_ source: Texture) -> Self
```

Copies the values of the given texture to this instance.

### dispose

```swift title="Declaration"
open func dispose()
```

Dispatching a `dispose` event releases the GPU resources associated with this texture.

### transformUv

```swift title="Declaration"
public func transformUv(_ uv: inout Vector2) -> Vector2
```

Transforms the given UV vector with the texture's UV-transformation matrix.

Defined in `Sources/ThreeTextures/Core/Texture.swift` and module `ThreeTextures`.

