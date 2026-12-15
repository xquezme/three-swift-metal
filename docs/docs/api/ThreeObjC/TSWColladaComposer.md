---
title: "TSWColladaComposer"
sidebar_label: "TSWColladaComposer"
description: "Public class TSWColladaComposer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColladaComposer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init?(
    document: TSWColladaDocument,
    collada: TSWXMLNode,
    tgaLoader: TSWTGALoader?,
)
```

### init (2)

```swift title="Declaration"
public convenience init?(document: TSWColladaDocument, collada: TSWXMLNode)
```

## Properties

### library

```swift title="Declaration"
@objc public var library: TSWColladaLibrary
```

### collada

```swift title="Declaration"
@objc public var collada: TSWXMLNode
```

### textureLoader

```swift title="Declaration"
@objc public var textureLoader: TSWLoader?
```

### tgaLoader

```swift title="Declaration"
@objc public var tgaLoader: TSWTGALoader?
```

### tempColor

```swift title="Declaration"
@objc public var tempColor: TSWColor
```

### animations

```swift title="Declaration"
@objc public var animations: [TSWAnimationClip]
```

### kinematics

```swift title="Declaration"
@objc public var kinematics: TSWColladaKinematics
```

### position

```swift title="Declaration"
@objc public var position: TSWVector3
```

### scale

```swift title="Declaration"
@objc public var scale: TSWVector3
```

### quaternion

```swift title="Declaration"
@objc public var quaternion: TSWQuaternion
```

### matrix

```swift title="Declaration"
@objc public var matrix: TSWMatrix4
```

### fallbackMaterial

```swift title="Declaration"
@objc public var fallbackMaterial: TSWMaterial
```

## Methods

### compose

```swift title="Declaration"
@objc public func compose() -> TSWColladaResult
```

### isEmpty

```swift title="Declaration"
@objc public func isEmpty(_ object: [String: Any]) -> Bool
```

### buildAnimation

```swift title="Declaration"
@objc(buildAnimation:) public func buildAnimation(_ data: TSWColladaAnimation) -> [TSWKeyframeTrack]
```

### hasPivotTransforms

```swift title="Declaration"
@objc(hasPivotTransforms:) public func hasPivotTransforms(_ nodeData: TSWColladaParserNode) -> Bool
```

### getAnimation

```swift title="Declaration"
@objc(getAnimation:) public func getAnimation(_ id: String) -> [TSWKeyframeTrack]
```

### buildAnimationClip

```swift title="Declaration"
@objc(buildAnimationClip:) public func buildAnimationClip(_ data: TSWColladaAnimationClip) -> TSWAnimationClip?
```

### getAnimationClip

```swift title="Declaration"
@objc(getAnimationClip:) public func getAnimationClip(_ id: String) -> TSWAnimationClip
```

### buildController

```swift title="Declaration"
@objc(buildController:) public func buildController(_ data: TSWColladaController) -> TSWColladaControllerBuild?
```

### buildSkin

```swift title="Declaration"
@objc(buildSkin:) public func buildSkin(_ data: TSWColladaSkin) -> TSWColladaSkinBuild?
```

### getController

```swift title="Declaration"
@objc(getController:) public func getController(_ id: String) -> TSWColladaControllerBuild?
```

### buildImage

```swift title="Declaration"
@objc(buildImage:) public func buildImage(_ data: TSWColladaImage) -> String?
```

### getImage

```swift title="Declaration"
@objc(getImage:) public func getImage(_ id: String) -> String?
```

### buildEffect

```swift title="Declaration"
@objc(buildEffect:) public func buildEffect(_ data: TSWColladaEffect) -> TSWColladaEffect?
```

### getEffect

```swift title="Declaration"
@objc(getEffect:) public func getEffect(_ id: String?) -> TSWColladaEffect?
```

### getTextureLoader

```swift title="Declaration"
@objc(getTextureLoader:) public func getTextureLoader(_ image: String) -> TSWLoader?
```

### buildMaterial

```swift title="Declaration"
@objc(buildMaterial:) public func buildMaterial(_ data: TSWColladaMaterial) -> TSWMaterial?
```

### getMaterial

```swift title="Declaration"
@objc(getMaterial:) public func getMaterial(_ id: String?) -> TSWMaterial?
```

### buildCamera

```swift title="Declaration"
@objc(buildCamera:) public func buildCamera(_ data: TSWColladaCamera) -> TSWObject3D?
```

### getCamera

```swift title="Declaration"
@objc(getCamera:) public func getCamera(_ id: String) -> TSWObject3D?
```

### buildLight

```swift title="Declaration"
@objc(buildLight:) public func buildLight(_ data: TSWColladaLight) -> TSWObject3D?
```

### getLight

```swift title="Declaration"
@objc(getLight:) public func getLight(_ id: String) -> TSWObject3D?
```

### isEmptyGeometry

```swift title="Declaration"
@objc(isEmptyGeometry:) public func isEmptyGeometry(_ primitives: [TSWColladaGeometryPrimitive]) -> Bool
```

### checkUVCoordinates

```swift title="Declaration"
@objc(checkUVCoordinates:) public func checkUVCoordinates(_ primitives: [TSWColladaGeometryPrimitive]) -> Bool
```

### buildGeometry

```swift title="Declaration"
@objc(buildGeometry:) public func buildGeometry(_ data: TSWColladaGeometry) -> [String: TSWColladaGeometryBuild]
```

### getGeometry

```swift title="Declaration"
@objc(getGeometry:) public func getGeometry(_ id: String) -> [String: TSWColladaGeometryBuild]
```

### buildKinematicsModel

```swift title="Declaration"
@objc(buildKinematicsModel:) public func buildKinematicsModel(
    _ data: TSWColladaKinematicsModel
) -> TSWColladaKinematicsModel?
```

### getKinematicsModel

```swift title="Declaration"
@objc(getKinematicsModel:) public func getKinematicsModel(_ id: String) -> TSWColladaKinematicsModel?
```

### buildKinematicsScene

```swift title="Declaration"
@objc(buildKinematicsScene:) public func buildKinematicsScene(
    _ data: TSWColladaKinematicsScene
) -> TSWColladaKinematicsScene?
```

### getKinematicsScene

```swift title="Declaration"
@objc(getKinematicsScene:) public func getKinematicsScene(_ id: String) -> TSWColladaKinematicsScene?
```

### setupKinematics

```swift title="Declaration"
@objc public func setupKinematics()
```

### setupAnimations

```swift title="Declaration"
@objc public func setupAnimations()
```

### buildNode

```swift title="Declaration"
@objc(buildNode:) public func buildNode(_ data: TSWColladaParserNode) -> TSWObject3D?
```

### getNode

```swift title="Declaration"
@objc(getNode:) public func getNode(_ id: String) -> TSWObject3D?
```

### hasNode

```swift title="Declaration"
@objc(hasNodeWithId:) public func hasNode(_ id: String) -> Bool
```

### buildVisualScene

```swift title="Declaration"
@objc(buildVisualScene:) public func buildVisualScene(_ data: TSWColladaVisualScene) -> TSWGroup?
```

### hasVisualScene

```swift title="Declaration"
@objc(hasVisualSceneWithId:) public func hasVisualScene(_ id: String) -> Bool
```

### getVisualScene

```swift title="Declaration"
@objc(getVisualScene:) public func getVisualScene(_ id: String) -> TSWGroup?
```

### parseScene

```swift title="Declaration"
@objc(parseScene:) public func parseScene(_ xml: TSWXMLNode?) -> TSWGroup?
```

### parseId

```swift title="Declaration"
@objc(parseId:) public func parseId(_ text: String) -> String
```

### makeKinematicsDictionary

```swift title="Declaration"
@objc public func makeKinematicsDictionary() -> [String: Any]
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades1.swift` and module `ThreeObjC`.

