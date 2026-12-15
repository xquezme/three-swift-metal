---
title: "ColladaComposer"
sidebar_label: "ColladaComposer"
description: "Converts parsed Collada library data into ThreeSwift scene objects."
---

```swift title="Declaration"
public final class ColladaComposer
```

Converts parsed Collada library data into ThreeSwift scene objects.

```js
const composer = new ColladaComposer( library, collada, textureLoader, tgaLoader );
const { scene, animations, kinematics } = composer.compose();
```

```swift
let composer = ColladaComposer(
    library: library,
    collada: collada,
    textureLoader: textureLoader,
    tgaLoader: tgaLoader
)
let result = composer.compose()
```

## Initializers

### init

```swift title="Declaration"
public init(
    library: ColladaLibrary,
    collada: XMLNode,
    textureLoader: TextureLoader? = nil,
    tgaLoader: TGALoader? = nil,
)
```

Creates a composer for the given parsed library and root element.

### init (2)

```swift title="Declaration"
public convenience init(
    _ library: ColladaLibrary,
    _ collada: XMLNode,
    _ textureLoader: TextureLoader? = nil,
    _ tgaLoader: TGALoader? = nil,
)
```

Creates a composer with unlabeled arguments.

## Properties

### library

```swift title="Declaration"
public var library: ColladaLibrary
```

The parsed Collada library.

### collada

```swift title="Declaration"
public var collada: XMLNode
```

The root Collada XML element.

### textureLoader

```swift title="Declaration"
public var textureLoader: TextureLoader?
```

The texture loader used for image textures.

### tgaLoader

```swift title="Declaration"
public var tgaLoader: TGALoader?
```

The TGA loader used for TGA textures.

### tempColor

```swift title="Declaration"
public var tempColor: Color = Color()
```

A reusable color value for vertex color conversion.

### animations

```swift title="Declaration"
public var animations: [AnimationClip] = []
```

The composed animation clips.

### kinematics

```swift title="Declaration"
public var kinematics: ColladaKinematics
```

The composed kinematics state.

### position

```swift title="Declaration"
public var position: Vector3 = Vector3()
```

A reusable position vector for matrix decomposition.

### scale

```swift title="Declaration"
public var scale: Vector3 = Vector3(1, 1, 1)
```

A reusable scale vector for matrix decomposition.

### quaternion

```swift title="Declaration"
public var quaternion: Quaternion = Quaternion()
```

A reusable quaternion for matrix decomposition.

### matrix

```swift title="Declaration"
public var matrix: Matrix4 = Matrix4()
```

A reusable matrix for decomposition and kinematics.

### deferredPivotAnimations

```swift title="Declaration"
public var deferredPivotAnimations: [String: [String: [String: ColladaAnimationComponent]]] = [:]
```

Deferred animation channels for nodes with pivot transforms.

### transformNodes

```swift title="Declaration"
public var transformNodes: [String: [String: Object3D]] = [:]
```

Transform hierarchy nodes keyed by node identifier and transform SID.

### fallbackMaterial

```swift title="Declaration"
public var fallbackMaterial: MeshBasicMaterial
```

The fallback material used for missing material bindings.

## Methods

### compose

```swift title="Declaration"
public func compose() -> ColladaResult
```

Builds the scene, animation clips, and kinematics.

```js
const { scene, animations, kinematics } = composer.compose();
```

```swift
let result = composer.compose()
```

### buildLibrary

```swift title="Declaration"
public func buildLibrary<Value>(
    _ data: [String: Value],
    _ builder: (Value) -> Any,
) -> [String: Any]
```

Builds every library entry with the given builder.

### getBuild

```swift title="Declaration"
public func getBuild<Value, Result>(
    _ data: Value?,
    _ builder: (Value) -> Result,
) -> Result?
```

Returns the built value for the given data.

### isEmpty

```swift title="Declaration"
public func isEmpty<Value>(_ object: [String: Value]) -> Bool
```

Returns whether the dictionary is empty.

### buildAnimation

```swift title="Declaration"
public func buildAnimation(_ data: ColladaAnimation) -> [KeyframeTrack]
```

Builds animation tracks from parsed animation data.

### collectDeferredPivotAnimation

```swift title="Declaration"
public func collectDeferredPivotAnimation(
    _ nodeId: String,
    _ nodeChannels: [String: [String: ColladaAnimationComponent]],
)
```

Collects animation channels for a node that uses pivot transforms.

### hasPivotTransforms

```swift title="Declaration"
public func hasPivotTransforms(_ nodeData: ColladaParserNode) -> Bool
```

Returns whether a node has pivot transforms.

### getAnimation

```swift title="Declaration"
public func getAnimation(_ id: String) -> [KeyframeTrack]
```

Returns the built tracks for an animation identifier.

### aggregateAnimationChannels

```swift title="Declaration"
public func aggregateAnimationChannels(
    _ channels: [String: ColladaAnimationChannel],
    _ samplers: [String: ColladaAnimationSampler],
    _ sources: [String: ColladaParserSource],
) -> [String: [String: [String: ColladaAnimationComponent]]]
```

Groups animation channels by node, transform SID, and member.

### buildMatrixTracks

```swift title="Declaration"
public func buildMatrixTracks(
    _ object3D: Object3D,
    _ channelData: [String: ColladaAnimationComponent],
    _ nodeData: ColladaParserNode,
    _ tracks: inout [KeyframeTrack],
)
```

Builds position, quaternion, and scale tracks from matrix channels.

### buildTranslateTrack

```swift title="Declaration"
public func buildTranslateTrack(
    _ object3D: Object3D,
    _ channelData: [String: ColladaAnimationComponent],
    _ transformInfo: ColladaTransformData?,
    _ tracks: inout [KeyframeTrack],
)
```

Builds a position track from translate channels.

### buildRotateTrack

```swift title="Declaration"
public func buildRotateTrack(
    _ object3D: Object3D,
    _ sid: String,
    _ channelData: [String: ColladaAnimationComponent],
    _ transformInfo: ColladaTransformData?,
    _ nodeData: ColladaParserNode,
    _ tracks: inout [KeyframeTrack],
)
```

Builds a quaternion track from rotate channels.

### buildScaleTrack

```swift title="Declaration"
public func buildScaleTrack(
    _ object3D: Object3D,
    _ channelData: [String: ColladaAnimationComponent],
    _ transformInfo: ColladaTransformData?,
    _ tracks: inout [KeyframeTrack],
)
```

Builds a scale track from scale channels.

### getTimesForAllAxes

```swift title="Declaration"
public func getTimesForAllAxes(
    _ channelData: [String: ColladaAnimationComponent]
) -> [CGFloat]
```

Collects and sorts the keyframe times of all channel components.

### getValueAtTime

```swift title="Declaration"
public func getValueAtTime(
    _ componentData: ColladaAnimationComponent?,
    _ time: CGFloat,
    _ defaultValue: CGFloat,
) -> CGFloat
```

Returns an interpolated component value at the given time.

### evaluateBezierComponent

```swift title="Declaration"
public func evaluateBezierComponent(
    _ componentData: ColladaAnimationComponent,
    _ i0: Int,
    _ i1: Int,
    _ t0: CGFloat,
    _ t1: CGFloat,
    _ time: CGFloat,
) -> CGFloat
```

Evaluates a cubic Bezier component between two keyframes.

### getInterpolationInfo

```swift title="Declaration"
public func getInterpolationInfo(
    _ channelData: [String: ColladaAnimationComponent]
) -> ColladaInterpolationInfo
```

Returns the interpolation type and uniformity of the channel data.

### applyInterpolation

```swift title="Declaration"
public func applyInterpolation(
    _ track: KeyframeTrack,
    _ interpolationInfo: ColladaInterpolationInfo,
    _ channelData: [String: ColladaAnimationComponent]? = nil,
)
```

Applies discrete or Bezier interpolation settings to a track.

### prepareAnimationData

```swift title="Declaration"
public func prepareAnimationData(
    _ data: [CGFloat: [Int: CGFloat]],
    _ defaultMatrix: Matrix4,
) -> [ColladaMatrixKeyframe]
```

Converts matrix animation data into sorted, filled keyframes.

### createKeyframeTracks

```swift title="Declaration"
public func createKeyframeTracks(
    _ animationName: String,
    _ keyframes: [ColladaMatrixKeyframe],
    _ tracks: inout [KeyframeTrack],
) -> [KeyframeTrack]
```

Creates tracks from a matrix keyframe animation.

### transformAnimationData

```swift title="Declaration"
public func transformAnimationData(
    _ keyframes: inout [ColladaMatrixKeyframe],
    _ property: Int,
    _ defaultValue: CGFloat,
)
```

Fills missing matrix elements for all keyframes.

### createMissingKeyframes

```swift title="Declaration"
public func createMissingKeyframes(
    _ keyframes: inout [ColladaMatrixKeyframe],
    _ property: Int,
)
```

Interpolates missing keyframe values between neighboring keyframes.

### getPrev

```swift title="Declaration"
public func getPrev(
    _ keyframes: [ColladaMatrixKeyframe],
    _ i: Int,
    _ property: Int,
) -> ColladaMatrixKeyframe?
```

Returns the previous keyframe with a value for the property.

### getNext

```swift title="Declaration"
public func getNext(
    _ keyframes: [ColladaMatrixKeyframe],
    _ i: Int,
    _ property: Int,
) -> ColladaMatrixKeyframe?
```

Returns the next keyframe with a value for the property.

### interpolate

```swift title="Declaration"
public func interpolate(
    _ key: inout ColladaMatrixKeyframe,
    _ prev: ColladaMatrixKeyframe,
    _ next: ColladaMatrixKeyframe,
    _ property: Int,
)
```

Linearly interpolates one missing property value.

### buildAnimationClip

```swift title="Declaration"
public func buildAnimationClip(_ data: ColladaAnimationClip) -> AnimationClip
```

Builds an animation clip from clip data.

### getAnimationClip

```swift title="Declaration"
public func getAnimationClip(_ id: String) -> AnimationClip
```

Returns the built animation clip for an identifier.

### buildController

```swift title="Declaration"
public func buildController(_ data: ColladaController) -> ColladaControllerBuild
```

Builds controller data and binds skin sources to its geometry.

### buildSkin

```swift title="Declaration"
public func buildSkin(_ data: ColladaSkin) -> ColladaSkinBuild
```

Builds skin indices, weights, joints, and the bind matrix.

### getController

```swift title="Declaration"
public func getController(_ id: String) -> ColladaControllerBuild?
```

Returns the built controller for an identifier.

### buildImage

```swift title="Declaration"
public func buildImage(_ data: ColladaImage) -> String
```

Builds the image path for image data.

### getImage

```swift title="Declaration"
public func getImage(_ id: String) -> String?
```

Returns the image path for an identifier.

### buildEffect

```swift title="Declaration"
public func buildEffect(_ data: ColladaEffect) -> ColladaEffect
```

Returns effect data unchanged.

### getEffect

```swift title="Declaration"
public func getEffect(_ id: String?) -> ColladaEffect?
```

Returns the effect for an identifier.

### getTextureLoader

```swift title="Declaration"
public func getTextureLoader(_ image: String) -> Loader?
```

Returns the texture loader that matches an image extension.

### buildMaterial

```swift title="Declaration"
public func buildMaterial(_ data: ColladaMaterial) -> Material
```

Builds a material from parsed material and effect data.

### getMaterial

```swift title="Declaration"
public func getMaterial(_ id: String?) -> Material?
```

Returns the built material for an identifier.

### buildCamera

```swift title="Declaration"
public func buildCamera(_ data: ColladaCamera) -> Camera
```

Builds a camera from parsed camera data.

### getCamera

```swift title="Declaration"
public func getCamera(_ id: String) -> Camera?
```

Returns the built camera for an identifier.

### buildLight

```swift title="Declaration"
public func buildLight(_ data: ColladaLight) -> Light
```

Builds a light from parsed light data.

### getLight

```swift title="Declaration"
public func getLight(_ id: String) -> Light?
```

Returns the built light for an identifier.

### groupPrimitives

```swift title="Declaration"
public func groupPrimitives(
    _ primitives: [ColladaGeometryPrimitive]
) -> [String: [ColladaGeometryPrimitive]]
```

Groups primitives by their type.

### checkUVCoordinates

```swift title="Declaration"
public func checkUVCoordinates(
    _ primitives: [ColladaGeometryPrimitive]
) -> Bool
```

Returns whether the primitive list needs missing UV coordinates filled.

### buildGeometry

```swift title="Declaration"
public func buildGeometry(
    _ data: ColladaGeometry
) -> [String: ColladaGeometryBuild]
```

Builds geometry data for every primitive type in a geometry.

### buildGeometryType

```swift title="Declaration"
public func buildGeometryType(
    _ primitives: [ColladaGeometryPrimitive],
    _ sources: [String: ColladaParserSource],
    _ vertices: [String: String],
    _ uvsNeedsFix: Bool = false,
) -> ColladaGeometryBuild
```

Builds a geometry for one primitive type.

### buildGeometryData

```swift title="Declaration"
public func buildGeometryData(
    _ primitive: ColladaGeometryPrimitive,
    _ source: ColladaParserSource,
    _ offset: Int,
    _ array: inout [CGFloat],
    _ isColor: Bool = false,
    positionSource: ColladaParserSource? = nil,
    positionOffset: Int = 0,
)
```

Appends source values for the primitive to the target array.

### getGeometry

```swift title="Declaration"
public func getGeometry(_ id: String) -> [String: ColladaGeometryBuild]
```

Returns the built geometries for an identifier.

### buildKinematicsModel

```swift title="Declaration"
public func buildKinematicsModel(
    _ data: ColladaKinematicsModel
) -> ColladaKinematicsModel
```

Returns kinematics model data unchanged.

### getKinematicsModel

```swift title="Declaration"
public func getKinematicsModel(
    _ id: String
) -> ColladaKinematicsModel?
```

Returns the kinematics model for an identifier.

### buildKinematicsScene

```swift title="Declaration"
public func buildKinematicsScene(
    _ data: ColladaKinematicsScene
) -> ColladaKinematicsScene
```

Returns kinematics scene data unchanged.

### getKinematicsScene

```swift title="Declaration"
public func getKinematicsScene(
    _ id: String
) -> ColladaKinematicsScene?
```

Returns the kinematics scene for an identifier.

### setupKinematics

```swift title="Declaration"
public func setupKinematics()
```

Creates kinematics bindings between the model joints and visual scene.

### buildTransformList

```swift title="Declaration"
public func buildTransformList(_ node: XMLNode) -> [ColladaTransformEntry]
```

Builds kinematics transform entries from a visual scene node element.

### buildSkeleton

```swift title="Declaration"
public func buildSkeleton(
    _ skeletons: [String],
    _ joints: [ColladaSkinJoint],
) -> Skeleton
```

Builds a skeleton from skeleton root identifiers and skin joints.

### buildBoneHierarchy

```swift title="Declaration"
public func buildBoneHierarchy(
    _ root: Object3D,
    _ joints: [ColladaSkinJoint],
    _ boneData: inout [ColladaBoneBuild],
)
```

Collects bone objects from a root object hierarchy.

### buildNode

```swift title="Declaration"
public func buildNode(_ data: ColladaParserNode) -> Object3D
```

Builds scene objects for a parsed node.

### wrapWithTransformHierarchy

```swift title="Declaration"
public func wrapWithTransformHierarchy(
    _ contentObject: Object3D,
    _ nodeData: ColladaParserNode,
) -> Object3D
```

Wraps content in a hierarchy of transform nodes.

### resolveMaterialBinding

```swift title="Declaration"
public func resolveMaterialBinding(
    _ keys: [String],
    _ instanceMaterials: [String: String],
) -> [Material]
```

Resolves material identifiers for the given symbols.

### buildObjects

```swift title="Declaration"
public func buildObjects(
    _ geometries: [String: ColladaGeometryBuild],
    _ instanceMaterials: [String: String],
) -> [Object3D]
```

Builds scene objects from built geometry data.

### hasNode

```swift title="Declaration"
public func hasNode(_ id: String) -> Bool
```

Returns whether a node identifier exists in the library.

### getNode

```swift title="Declaration"
public func getNode(_ id: String) -> Object3D?
```

Returns the built scene object for a node identifier.

### buildVisualScene

```swift title="Declaration"
public func buildVisualScene(_ data: ColladaVisualScene) -> Group
```

Builds a visual scene group.

### hasVisualScene

```swift title="Declaration"
public func hasVisualScene(_ id: String) -> Bool
```

Returns whether a visual scene identifier exists in the library.

### getVisualScene

```swift title="Declaration"
public func getVisualScene(_ id: String) -> Group
```

Returns the built visual scene for an identifier.

### parseScene

```swift title="Declaration"
public func parseScene(_ xml: XMLNode?) -> Group
```

Builds the scene group selected by the `scene` element.

### parseId

```swift title="Declaration"
public func parseId(_ text: String) -> String
```

Removes the leading identifier prefix from a reference.

### setupAnimations

```swift title="Declaration"
public func setupAnimations()
```

Creates the default clip or library clips from animation data.

### buildDeferredPivotAnimationTracks

```swift title="Declaration"
public func buildDeferredPivotAnimationTracks(
    _ tracks: inout [KeyframeTrack]
)
```

Appends tracks for deferred pivot animation channels.

### buildTransformHierarchyTracks

```swift title="Declaration"
public func buildTransformHierarchyTracks(
    _ nodeId: String,
    _ nodeChannels: [String: [String: ColladaAnimationComponent]],
    _ nodeData: ColladaParserNode,
    _ tracks: inout [KeyframeTrack],
)
```

Builds tracks that target transform hierarchy nodes.

### buildHierarchyTranslateTrack

```swift title="Declaration"
public func buildHierarchyTranslateTrack(
    _ transformNode: Object3D,
    _ channelData: [String: ColladaAnimationComponent],
    _ transformInfo: ColladaTransformData?,
    _ tracks: inout [KeyframeTrack],
)
```

Builds a position track for a transform hierarchy node.

### buildHierarchyRotateTrack

```swift title="Declaration"
public func buildHierarchyRotateTrack(
    _ transformNode: Object3D,
    _ channelData: [String: ColladaAnimationComponent],
    _ transformInfo: ColladaTransformData?,
    _ tracks: inout [KeyframeTrack],
)
```

Builds a quaternion track for a transform hierarchy node.

### buildHierarchyScaleTrack

```swift title="Declaration"
public func buildHierarchyScaleTrack(
    _ transformNode: Object3D,
    _ channelData: [String: ColladaAnimationComponent],
    _ transformInfo: ColladaTransformData?,
    _ tracks: inout [KeyframeTrack],
)
```

Builds a scale track for a transform hierarchy node.

### makeKinematicsDictionary

```swift title="Declaration"
public func makeKinematicsDictionary() -> [String: Any]
```

Returns the kinematics data as a property dictionary.

Defined in `Sources/ThreeLoaders/Models/ColladaComposer.swift` and module `ThreeLoaders`.

