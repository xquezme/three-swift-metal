---
title: "ColladaParser"
sidebar_label: "ColladaParser"
description: "Parses Collada XML documents into intermediate data structures."
---

```swift title="Declaration"
public final class ColladaParser
```

Parses Collada XML documents into intermediate data structures.

```js
const parser = new ColladaParser();
const result = parser.parse( text );
```

```swift
let parser = ColladaParser()
let result = parser.parse(text)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a parser with a zero identifier counter.

## Properties

### count

```swift title="Declaration"
public var count: Int = 0
```

The generated identifier counter.

### library

```swift title="Declaration"
public var library: ColladaLibrary = ColladaLibrary()
```

The parsed library from the last parse call.

### collada

```swift title="Declaration"
public var collada: XMLNode?
```

The root Collada XML element from the last parse call.

## Methods

### generateId

```swift title="Declaration"
public func generateId() -> String
```

Returns a new default identifier and increments the counter.

```js
const id = parser.generateId();
```

```swift
let id = parser.generateId()
```

### parse

```swift title="Declaration"
public func parse(_ text: String) -> ColladaDocument?
```

Parses Collada XML text into intermediate data structures.

Returns `nil` when the text is empty or the XML cannot be parsed.

```js
const result = parser.parse( text );
```

```swift
let result = parser.parse(text)
```

### parserErrorToText

```swift title="Declaration"
public func parserErrorToText(_ parserError: XMLNode) -> String
```

Converts a parser error element to trimmed text with newlines between elements.

```js
const message = parser.parserErrorToText( parserError );
```

```swift
let message = parser.parserErrorToText(parserError)
```

### parseAsset

```swift title="Declaration"
public func parseAsset(_ xml: XMLNode) -> ColladaAsset
```

Parses the `asset` element.

```js
const asset = parser.parseAsset( assetXML );
```

```swift
let asset = parser.parseAsset(assetXML)
```

### parseAssetUnit

```swift title="Declaration"
public func parseAssetUnit(_ xml: XMLNode?) -> CGFloat
```

Parses the unit scale from a `unit` element.

```js
const unit = parser.parseAssetUnit( unitXML );
```

```swift
let unit = parser.parseAssetUnit(unitXML)
```

### parseAssetUpAxis

```swift title="Declaration"
public func parseAssetUpAxis(_ xml: XMLNode?) -> String
```

Parses the up axis from an `up_axis` element.

```js
const upAxis = parser.parseAssetUpAxis( upAxisXML );
```

```swift
let upAxis = parser.parseAssetUpAxis(upAxisXML)
```

### parseLibrary

```swift title="Declaration"
public func parseLibrary(
    _ xml: XMLNode,
    _ libraryName: String,
    _ nodeName: String,
    _ parser: (XMLNode) -> Void,
)
```

Parses a library element and calls the parser for each child element.

```js
parser.parseLibrary( collada, 'library_geometries', 'geometry', callback );
```

```swift
parser.parseLibrary(collada, "library_geometries", "geometry") { node in }
```

### parseAnimation

```swift title="Declaration"
public func parseAnimation(_ xml: XMLNode) -> ColladaAnimation
```

Parses an animation element.

```js
parser.parseAnimation( animationXML );
```

```swift
parser.parseAnimation(animationXML)
```

### parseAnimationSampler

```swift title="Declaration"
public func parseAnimationSampler(_ xml: XMLNode) -> ColladaAnimationSampler
```

Parses an animation sampler element.

```js
const sampler = parser.parseAnimationSampler( samplerXML );
```

```swift
let sampler = parser.parseAnimationSampler(samplerXML)
```

### parseAnimationChannel

```swift title="Declaration"
public func parseAnimationChannel(_ xml: XMLNode) -> ColladaAnimationChannel
```

Parses an animation channel element.

```js
const channel = parser.parseAnimationChannel( channelXML );
```

```swift
let channel = parser.parseAnimationChannel(channelXML)
```

### parseAnimationClip

```swift title="Declaration"
public func parseAnimationClip(_ xml: XMLNode) -> ColladaAnimationClip
```

Parses an animation clip element.

```js
parser.parseAnimationClip( clipXML );
```

```swift
parser.parseAnimationClip(clipXML)
```

### parseController

```swift title="Declaration"
public func parseController(_ xml: XMLNode) -> ColladaController
```

Parses a controller element.

```js
parser.parseController( controllerXML );
```

```swift
parser.parseController(controllerXML)
```

### parseSkin

```swift title="Declaration"
public func parseSkin(_ xml: XMLNode) -> ColladaSkin
```

Parses a skin element.

```js
const skin = parser.parseSkin( skinXML );
```

```swift
let skin = parser.parseSkin(skinXML)
```

### parseJoints

```swift title="Declaration"
public func parseJoints(_ xml: XMLNode) -> ColladaJoints
```

Parses a joints element.

```js
const joints = parser.parseJoints( jointsXML );
```

```swift
let joints = parser.parseJoints(jointsXML)
```

### parseVertexWeights

```swift title="Declaration"
public func parseVertexWeights(_ xml: XMLNode) -> ColladaVertexWeights
```

Parses a vertex weights element.

```js
const weights = parser.parseVertexWeights( weightsXML );
```

```swift
let weights = parser.parseVertexWeights(weightsXML)
```

### parseImage

```swift title="Declaration"
public func parseImage(_ xml: XMLNode) -> ColladaImage
```

Parses an image element.

```js
parser.parseImage( imageXML );
```

```swift
parser.parseImage(imageXML)
```

### parseEffect

```swift title="Declaration"
public func parseEffect(_ xml: XMLNode) -> ColladaEffect
```

Parses an effect element.

```js
parser.parseEffect( effectXML );
```

```swift
parser.parseEffect(effectXML)
```

### parseEffectProfileCOMMON

```swift title="Declaration"
public func parseEffectProfileCOMMON(_ xml: XMLNode) -> ColladaEffectProfileCommon
```

Parses a `profile_COMMON` element.

```js
const profile = parser.parseEffectProfileCOMMON( profileXML );
```

```swift
let profile = parser.parseEffectProfileCOMMON(profileXML)
```

### parseEffectNewparam

```swift title="Declaration"
public func parseEffectNewparam(_ xml: XMLNode, _ data: inout ColladaEffectProfileCommon)
```

Parses a `newparam` element into the given profile data.

```js
parser.parseEffectNewparam( newparamXML, data );
```

```swift
parser.parseEffectNewparam(newparamXML, &data)
```

### parseEffectSurface

```swift title="Declaration"
public func parseEffectSurface(_ xml: XMLNode) -> ColladaEffectSurface
```

Parses an effect surface element.

```js
const surface = parser.parseEffectSurface( surfaceXML );
```

```swift
let surface = parser.parseEffectSurface(surfaceXML)
```

### parseEffectSampler

```swift title="Declaration"
public func parseEffectSampler(_ xml: XMLNode) -> ColladaEffectSampler
```

Parses an effect sampler element.

```js
const sampler = parser.parseEffectSampler( samplerXML );
```

```swift
let sampler = parser.parseEffectSampler(samplerXML)
```

### parseEffectTechnique

```swift title="Declaration"
public func parseEffectTechnique(_ xml: XMLNode) -> ColladaEffectTechnique
```

Parses an effect technique element.

```js
const technique = parser.parseEffectTechnique( techniqueXML );
```

```swift
let technique = parser.parseEffectTechnique(techniqueXML)
```

### parseEffectParameters

```swift title="Declaration"
public func parseEffectParameters(_ xml: XMLNode) -> ColladaEffectParameters
```

Parses effect parameters.

```js
const parameters = parser.parseEffectParameters( parametersXML );
```

```swift
let parameters = parser.parseEffectParameters(parametersXML)
```

### parseEffectParameter

```swift title="Declaration"
public func parseEffectParameter(_ xml: XMLNode) -> ColladaParserEffectParameter
```

Parses one effect parameter element.

```js
const parameter = parser.parseEffectParameter( parameterXML );
```

```swift
let parameter = parser.parseEffectParameter(parameterXML)
```

### parseEffectParameterTexture

```swift title="Declaration"
public func parseEffectParameterTexture(_ xml: XMLNode) -> ColladaEffectParameterTexture
```

Parses a texture extra block.

```js
const extra = parser.parseEffectParameterTexture( textureXML );
```

```swift
let extra = parser.parseEffectParameterTexture(textureXML)
```

### parseEffectParameterTextureExtra

```swift title="Declaration"
public func parseEffectParameterTextureExtra(_ xml: XMLNode, _ data: inout ColladaEffectParameterTexture)
```

Parses a texture extra block into the given data.

```js
parser.parseEffectParameterTextureExtra( extraXML, data );
```

```swift
parser.parseEffectParameterTextureExtra(extraXML, &data)
```

### parseEffectParameterTextureExtraTechnique

```swift title="Declaration"
public func parseEffectParameterTextureExtraTechnique(_ xml: XMLNode, _ data: inout ColladaEffectParameterTexture)
```

Parses a texture extra technique block into the given data.

```js
parser.parseEffectParameterTextureExtraTechnique( techniqueXML, data );
```

```swift
parser.parseEffectParameterTextureExtraTechnique(techniqueXML, &data)
```

### parseEffectExtra

```swift title="Declaration"
public func parseEffectExtra(_ xml: XMLNode) -> ColladaEffectExtra
```

Parses an effect extra block.

```js
const extra = parser.parseEffectExtra( extraXML );
```

```swift
let extra = parser.parseEffectExtra(extraXML)
```

### parseEffectExtraTechnique

```swift title="Declaration"
public func parseEffectExtraTechnique(_ xml: XMLNode) -> ColladaEffectExtraTechnique
```

Parses an effect extra technique block.

```js
const technique = parser.parseEffectExtraTechnique( techniqueXML );
```

```swift
let technique = parser.parseEffectExtraTechnique(techniqueXML)
```

### parseEffectExtraTechniqueBump

```swift title="Declaration"
public func parseEffectExtraTechniqueBump(_ xml: XMLNode) -> ColladaEffectExtraTechniqueBump
```

Parses an effect extra bump block.

```js
const bump = parser.parseEffectExtraTechniqueBump( bumpXML );
```

```swift
let bump = parser.parseEffectExtraTechniqueBump(bumpXML)
```

### parseMaterial

```swift title="Declaration"
public func parseMaterial(_ xml: XMLNode) -> ColladaMaterial
```

Parses a material element.

```js
parser.parseMaterial( materialXML );
```

```swift
parser.parseMaterial(materialXML)
```

### parseCamera

```swift title="Declaration"
public func parseCamera(_ xml: XMLNode) -> ColladaCamera
```

Parses a camera element.

```js
parser.parseCamera( cameraXML );
```

```swift
parser.parseCamera(cameraXML)
```

### parseCameraOptics

```swift title="Declaration"
public func parseCameraOptics(_ xml: XMLNode) -> ColladaCameraOptics
```

Parses a camera optics element.

```js
const optics = parser.parseCameraOptics( opticsXML );
```

```swift
let optics = parser.parseCameraOptics(opticsXML)
```

### parseCameraTechnique

```swift title="Declaration"
public func parseCameraTechnique(_ xml: XMLNode) -> ColladaCameraOptics
```

Parses a camera technique element.

```js
const technique = parser.parseCameraTechnique( techniqueXML );
```

```swift
let technique = parser.parseCameraTechnique(techniqueXML)
```

### parseCameraParameters

```swift title="Declaration"
public func parseCameraParameters(_ xml: XMLNode) -> ColladaCameraParameters
```

Parses camera projection parameters.

```js
const parameters = parser.parseCameraParameters( parametersXML );
```

```swift
let parameters = parser.parseCameraParameters(parametersXML)
```

### parseLight

```swift title="Declaration"
public func parseLight(_ xml: XMLNode) -> ColladaLight
```

Parses a light element.

```js
parser.parseLight( lightXML );
```

```swift
parser.parseLight(lightXML)
```

### parseLightTechnique

```swift title="Declaration"
public func parseLightTechnique(_ xml: XMLNode) -> ColladaLight
```

Parses a light technique element.

```js
const technique = parser.parseLightTechnique( techniqueXML );
```

```swift
let technique = parser.parseLightTechnique(techniqueXML)
```

### parseLightParameters

```swift title="Declaration"
public func parseLightParameters(_ xml: XMLNode) -> ColladaLightParameters
```

Parses light parameters.

```js
const parameters = parser.parseLightParameters( parametersXML );
```

```swift
let parameters = parser.parseLightParameters(parametersXML)
```

### parseGeometry

```swift title="Declaration"
public func parseGeometry(_ xml: XMLNode) -> ColladaGeometry?
```

Parses a geometry element.

```js
parser.parseGeometry( geometryXML );
```

```swift
parser.parseGeometry(geometryXML)
```

### parseSource

```swift title="Declaration"
public func parseSource(_ xml: XMLNode) -> ColladaParserSource
```

Parses a source element.

```js
const source = parser.parseSource( sourceXML );
```

```swift
let source = parser.parseSource(sourceXML)
```

### parseGeometryVertices

```swift title="Declaration"
public func parseGeometryVertices(_ xml: XMLNode) -> [String: String]
```

Parses a vertices element.

```js
const vertices = parser.parseGeometryVertices( verticesXML );
```

```swift
let vertices = parser.parseGeometryVertices(verticesXML)
```

### parseGeometryPrimitive

```swift title="Declaration"
public func parseGeometryPrimitive(_ xml: XMLNode) -> ColladaGeometryPrimitive?
```

Parses a geometry primitive element.

```js
const primitive = parser.parseGeometryPrimitive( primitiveXML );
```

```swift
let primitive = parser.parseGeometryPrimitive(primitiveXML)
```

### parseLibraryJoint

```swift title="Declaration"
public func parseLibraryJoint(_ xml: XMLNode) -> ColladaKinematicsJoint?
```

Parses a library joint element.

```js
parser.parseLibraryJoint( jointXML );
```

```swift
parser.parseLibraryJoint(jointXML)
```

### parseKinematicsModel

```swift title="Declaration"
public func parseKinematicsModel(_ xml: XMLNode) -> ColladaKinematicsModel
```

Parses a kinematics model element.

```js
parser.parseKinematicsModel( modelXML );
```

```swift
parser.parseKinematicsModel(modelXML)
```

### parseKinematicsTechniqueCommon

```swift title="Declaration"
public func parseKinematicsTechniqueCommon(_ xml: XMLNode, _ data: inout ColladaKinematicsModel)
```

Parses a kinematics technique common block into the given model.

```js
parser.parseKinematicsTechniqueCommon( techniqueXML, data );
```

```swift
parser.parseKinematicsTechniqueCommon(techniqueXML, &data)
```

### parseKinematicsJoint

```swift title="Declaration"
public func parseKinematicsJoint(_ xml: XMLNode) -> ColladaKinematicsJoint?
```

Parses a kinematics joint element.

```js
const joint = parser.parseKinematicsJoint( jointXML );
```

```swift
let joint = parser.parseKinematicsJoint(jointXML)
```

### parseKinematicsJointParameter

```swift title="Declaration"
public func parseKinematicsJointParameter(_ xml: XMLNode) -> ColladaKinematicsJoint
```

Parses a prismatic or revolute joint parameter element.

```js
const joint = parser.parseKinematicsJointParameter( jointXML );
```

```swift
let joint = parser.parseKinematicsJointParameter(jointXML)
```

### parseKinematicsLink

```swift title="Declaration"
public func parseKinematicsLink(_ xml: XMLNode) -> ColladaKinematicsLink
```

Parses a kinematics link element.

```js
const link = parser.parseKinematicsLink( linkXML );
```

```swift
let link = parser.parseKinematicsLink(linkXML)
```

### parseKinematicsAttachment

```swift title="Declaration"
public func parseKinematicsAttachment(_ xml: XMLNode) -> ColladaKinematicsAttachment
```

Parses a kinematics attachment element.

```js
const attachment = parser.parseKinematicsAttachment( attachmentXML );
```

```swift
let attachment = parser.parseKinematicsAttachment(attachmentXML)
```

### parseKinematicsTransform

```swift title="Declaration"
public func parseKinematicsTransform(_ xml: XMLNode) -> ColladaKinematicsTransform
```

Parses a kinematics transform element.

```js
const transform = parser.parseKinematicsTransform( transformXML );
```

```swift
let transform = parser.parseKinematicsTransform(transformXML)
```

### parsePhysicsModel

```swift title="Declaration"
public func parsePhysicsModel(_ xml: XMLNode) -> ColladaPhysicsModel
```

Parses a physics model element.

```js
parser.parsePhysicsModel( modelXML );
```

```swift
parser.parsePhysicsModel(modelXML)
```

### parsePhysicsRigidBody

```swift title="Declaration"
public func parsePhysicsRigidBody(_ xml: XMLNode, _ data: inout ColladaPhysicsRigidBody)
```

Parses a physics rigid body into the given data.

```js
parser.parsePhysicsRigidBody( bodyXML, data );
```

```swift
parser.parsePhysicsRigidBody(bodyXML, &data)
```

### parsePhysicsTechniqueCommon

```swift title="Declaration"
public func parsePhysicsTechniqueCommon(_ xml: XMLNode, _ data: inout ColladaPhysicsRigidBody)
```

Parses a physics technique common block into the given data.

```js
parser.parsePhysicsTechniqueCommon( techniqueXML, data );
```

```swift
parser.parsePhysicsTechniqueCommon(techniqueXML, &data)
```

### parseKinematicsScene

```swift title="Declaration"
public func parseKinematicsScene(_ xml: XMLNode) -> ColladaKinematicsScene
```

Parses a kinematics scene element.

```js
parser.parseKinematicsScene( sceneXML );
```

```swift
parser.parseKinematicsScene(sceneXML)
```

### parseKinematicsBindJointAxis

```swift title="Declaration"
public func parseKinematicsBindJointAxis(_ xml: XMLNode) -> ColladaBindJointAxis
```

Parses a bound joint axis element.

```js
const bind = parser.parseKinematicsBindJointAxis( bindXML );
```

```swift
let bind = parser.parseKinematicsBindJointAxis(bindXML)
```

### prepareNodes

```swift title="Declaration"
public func prepareNodes(_ xml: XMLNode)
```

Adds missing `id` attributes to all descendant node elements.

```js
parser.prepareNodes( xml );
```

```swift
parser.prepareNodes(xml)
```

### parseNode

```swift title="Declaration"
public func parseNode(_ xml: XMLNode) -> ColladaParserNode
```

Parses a node element.

```js
const node = parser.parseNode( nodeXML );
```

```swift
let node = parser.parseNode(nodeXML)
```

### parseNodeInstance

```swift title="Declaration"
public func parseNodeInstance(_ xml: XMLNode) -> ColladaNodeInstance
```

Parses a node instance element.

```js
const instance = parser.parseNodeInstance( instanceXML );
```

```swift
let instance = parser.parseNodeInstance(instanceXML)
```

### parseVisualScene

```swift title="Declaration"
public func parseVisualScene(_ xml: XMLNode) -> ColladaVisualScene
```

Parses a visual scene element.

```js
parser.parseVisualScene( sceneXML );
```

```swift
parser.parseVisualScene(sceneXML)
```

### hasNode

```swift title="Declaration"
public func hasNode(id: String) -> Bool
```

Returns whether a node with the given identifier exists.

```js
const exists = parser.hasNode( id );
```

```swift
let exists = parser.hasNode(id)
```

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

