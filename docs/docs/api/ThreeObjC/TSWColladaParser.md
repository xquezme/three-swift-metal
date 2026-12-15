---
title: "TSWColladaParser"
sidebar_label: "TSWColladaParser"
description: "Public class TSWColladaParser in ThreeObjC."
---

```swift title="Declaration"
public final class TSWColladaParser: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Properties

### count

```swift title="Declaration"
@objc public var count: Int
```

### library

```swift title="Declaration"
@objc public var library: TSWColladaLibrary
```

### collada

```swift title="Declaration"
@objc public var collada: TSWXMLNode?
```

## Methods

### generateId

```swift title="Declaration"
@objc public func generateId() -> String
```

### parse

```swift title="Declaration"
@objc(parseText:) public func parse(_ text: String) -> TSWColladaDocument?
```

### parserErrorToText

```swift title="Declaration"
@objc(parserErrorToText:) public func parserErrorToText(_ parserError: TSWXMLNode) -> String
```

### parseAsset

```swift title="Declaration"
@objc(parseAsset:) public func parseAsset(_ xml: TSWXMLNode) -> TSWColladaAsset
```

### parseAssetUnit

```swift title="Declaration"
@objc(parseAssetUnit:) public func parseAssetUnit(_ xml: TSWXMLNode?) -> CGFloat
```

### parseAssetUpAxis

```swift title="Declaration"
@objc(parseAssetUpAxis:) public func parseAssetUpAxis(_ xml: TSWXMLNode?) -> String
```

### parseAnimation

```swift title="Declaration"
@objc(parseAnimation:) public func parseAnimation(_ xml: TSWXMLNode) -> TSWColladaAnimation
```

### parseAnimationSampler

```swift title="Declaration"
@objc(parseAnimationSampler:) public func parseAnimationSampler(_ xml: TSWXMLNode) -> TSWColladaAnimationSampler
```

### parseAnimationChannel

```swift title="Declaration"
@objc(parseAnimationChannel:) public func parseAnimationChannel(_ xml: TSWXMLNode) -> TSWColladaAnimationChannel
```

### parseAnimationClip

```swift title="Declaration"
@objc(parseAnimationClip:) public func parseAnimationClip(_ xml: TSWXMLNode) -> TSWColladaAnimationClip
```

### parseController

```swift title="Declaration"
@objc(parseController:) public func parseController(_ xml: TSWXMLNode) -> TSWColladaController
```

### parseSkin

```swift title="Declaration"
@objc(parseSkin:) public func parseSkin(_ xml: TSWXMLNode) -> TSWColladaSkin
```

### parseJoints

```swift title="Declaration"
@objc(parseJoints:) public func parseJoints(_ xml: TSWXMLNode) -> TSWColladaJoints
```

### parseVertexWeights

```swift title="Declaration"
@objc(parseVertexWeights:) public func parseVertexWeights(_ xml: TSWXMLNode) -> TSWColladaVertexWeights
```

### parseImage

```swift title="Declaration"
@objc(parseImage:) public func parseImage(_ xml: TSWXMLNode) -> TSWColladaImage
```

### parseEffect

```swift title="Declaration"
@objc(parseEffect:) public func parseEffect(_ xml: TSWXMLNode) -> TSWColladaEffect
```

### parseEffectProfileCOMMON

```swift title="Declaration"
@objc(parseEffectProfileCOMMON:) public func parseEffectProfileCOMMON(
    _ xml: TSWXMLNode
) -> TSWColladaEffectProfileCommon
```

### parseEffectSurface

```swift title="Declaration"
@objc(parseEffectSurface:) public func parseEffectSurface(_ xml: TSWXMLNode) -> TSWColladaEffectSurface
```

### parseEffectSampler

```swift title="Declaration"
@objc(parseEffectSampler:) public func parseEffectSampler(_ xml: TSWXMLNode) -> TSWColladaEffectSampler
```

### parseEffectTechnique

```swift title="Declaration"
@objc(parseEffectTechnique:) public func parseEffectTechnique(_ xml: TSWXMLNode) -> TSWColladaEffectTechnique
```

### parseEffectParameters

```swift title="Declaration"
@objc(parseEffectParameters:) public func parseEffectParameters(_ xml: TSWXMLNode) -> TSWColladaEffectParameters
```

### parseEffectParameter

```swift title="Declaration"
@objc(parseEffectParameter:) public func parseEffectParameter(_ xml: TSWXMLNode) -> TSWColladaParserEffectParameter
```

### parseEffectParameterTexture

```swift title="Declaration"
@objc(parseEffectParameterTexture:) public func parseEffectParameterTexture(
    _ xml: TSWXMLNode
) -> TSWColladaEffectParameterTexture
```

### parseEffectExtra

```swift title="Declaration"
@objc(parseEffectExtra:) public func parseEffectExtra(_ xml: TSWXMLNode) -> TSWColladaEffectExtra
```

### parseEffectExtraTechnique

```swift title="Declaration"
@objc(parseEffectExtraTechnique:) public func parseEffectExtraTechnique(
    _ xml: TSWXMLNode
) -> TSWColladaEffectExtraTechnique
```

### parseEffectExtraTechniqueBump

```swift title="Declaration"
@objc(parseEffectExtraTechniqueBump:) public func parseEffectExtraTechniqueBump(
    _ xml: TSWXMLNode
) -> TSWColladaEffectExtraTechniqueBump
```

### parseMaterial

```swift title="Declaration"
@objc(parseMaterial:) public func parseMaterial(_ xml: TSWXMLNode) -> TSWColladaMaterial
```

### parseCamera

```swift title="Declaration"
@objc(parseCamera:) public func parseCamera(_ xml: TSWXMLNode) -> TSWColladaCamera
```

### parseCameraOptics

```swift title="Declaration"
@objc(parseCameraOptics:) public func parseCameraOptics(_ xml: TSWXMLNode) -> TSWColladaCameraOptics
```

### parseCameraTechnique

```swift title="Declaration"
@objc(parseCameraTechnique:) public func parseCameraTechnique(_ xml: TSWXMLNode) -> TSWColladaCameraOptics
```

### parseCameraParameters

```swift title="Declaration"
@objc(parseCameraParameters:) public func parseCameraParameters(_ xml: TSWXMLNode) -> TSWColladaCameraParameters
```

### parseLight

```swift title="Declaration"
@objc(parseLight:) public func parseLight(_ xml: TSWXMLNode) -> TSWColladaLight
```

### parseLightTechnique

```swift title="Declaration"
@objc(parseLightTechnique:) public func parseLightTechnique(_ xml: TSWXMLNode) -> TSWColladaLight
```

### parseLightParameters

```swift title="Declaration"
@objc(parseLightParameters:) public func parseLightParameters(_ xml: TSWXMLNode) -> TSWColladaLightParameters
```

### parseGeometry

```swift title="Declaration"
@objc(parseGeometry:) public func parseGeometry(_ xml: TSWXMLNode) -> TSWColladaGeometry?
```

### parseSource

```swift title="Declaration"
@objc(parseSource:) public func parseSource(_ xml: TSWXMLNode) -> TSWColladaParserSource
```

### parseGeometryVertices

```swift title="Declaration"
@objc(parseGeometryVertices:) public func parseGeometryVertices(_ xml: TSWXMLNode) -> [String: String]
```

### parseGeometryPrimitive

```swift title="Declaration"
@objc(parseGeometryPrimitive:) public func parseGeometryPrimitive(_ xml: TSWXMLNode) -> TSWColladaGeometryPrimitive?
```

### parseLibraryJoint

```swift title="Declaration"
@objc(parseLibraryJoint:) public func parseLibraryJoint(_ xml: TSWXMLNode) -> TSWColladaKinematicsJoint?
```

### parseKinematicsModel

```swift title="Declaration"
@objc(parseKinematicsModel:) public func parseKinematicsModel(_ xml: TSWXMLNode) -> TSWColladaKinematicsModel
```

### parseKinematicsJoint

```swift title="Declaration"
@objc(parseKinematicsJoint:) public func parseKinematicsJoint(_ xml: TSWXMLNode) -> TSWColladaKinematicsJoint?
```

### parseKinematicsJointParameter

```swift title="Declaration"
@objc(parseKinematicsJointParameter:) public func parseKinematicsJointParameter(
    _ xml: TSWXMLNode
) -> TSWColladaKinematicsJoint
```

### parseKinematicsLink

```swift title="Declaration"
@objc(parseKinematicsLink:) public func parseKinematicsLink(_ xml: TSWXMLNode) -> TSWColladaKinematicsLink
```

### parseKinematicsAttachment

```swift title="Declaration"
@objc(parseKinematicsAttachment:) public func parseKinematicsAttachment(
    _ xml: TSWXMLNode
) -> TSWColladaKinematicsAttachment
```

### parseKinematicsTransform

```swift title="Declaration"
@objc(parseKinematicsTransform:) public func parseKinematicsTransform(
    _ xml: TSWXMLNode
) -> TSWColladaKinematicsTransform
```

### parsePhysicsModel

```swift title="Declaration"
@objc(parsePhysicsModel:) public func parsePhysicsModel(_ xml: TSWXMLNode) -> TSWColladaPhysicsModel
```

### parseKinematicsScene

```swift title="Declaration"
@objc(parseKinematicsScene:) public func parseKinematicsScene(_ xml: TSWXMLNode) -> TSWColladaKinematicsScene
```

### parseKinematicsBindJointAxis

```swift title="Declaration"
@objc(parseKinematicsBindJointAxis:) public func parseKinematicsBindJointAxis(
    _ xml: TSWXMLNode
) -> TSWColladaBindJointAxis
```

### prepareNodes

```swift title="Declaration"
@objc(prepareNodes:) public func prepareNodes(_ xml: TSWXMLNode)
```

### parseNode

```swift title="Declaration"
@objc(parseNode:) public func parseNode(_ xml: TSWXMLNode) -> TSWColladaParserNode
```

### parseNodeInstance

```swift title="Declaration"
@objc(parseNodeInstance:) public func parseNodeInstance(_ xml: TSWXMLNode) -> TSWColladaNodeInstance
```

### parseVisualScene

```swift title="Declaration"
@objc(parseVisualScene:) public func parseVisualScene(_ xml: TSWXMLNode) -> TSWColladaVisualScene
```

### hasNode

```swift title="Declaration"
@objc(hasNodeWithId:) public func hasNode(id: String) -> Bool
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades1.swift` and module `ThreeObjC`.

