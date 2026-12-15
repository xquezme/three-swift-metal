import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// A parsed Collada document with its library, asset metadata, and XML root.
public struct ColladaDocument {
    /// The parsed library entries.
    public var library: ColladaLibrary
    /// The asset units and up axis.
    public var asset: ColladaAsset
    /// The root `COLLADA` XML element.
    public var collada: XMLNode
}

/// Collada asset metadata.
public struct ColladaAsset: Sendable, Equatable {
    /// The unit scale in meters.
    public var unit: CGFloat = 1
    /// The declared up axis.
    public var upAxis: String = "Y_UP"
}

/// The parsed Collada libraries.
public struct ColladaLibrary: Sendable, Equatable {
    /// Animations keyed by identifier.
    public var animations: [String: ColladaAnimation] = [:]
    /// Animation clips keyed by identifier.
    public var clips: [String: ColladaAnimationClip] = [:]
    /// Controllers keyed by identifier.
    public var controllers: [String: ColladaController] = [:]
    /// Images keyed by identifier.
    public var images: [String: ColladaImage] = [:]
    /// Effects keyed by identifier.
    public var effects: [String: ColladaEffect] = [:]
    /// Materials keyed by identifier.
    public var materials: [String: ColladaMaterial] = [:]
    /// Cameras keyed by identifier.
    public var cameras: [String: ColladaCamera] = [:]
    /// Lights keyed by identifier.
    public var lights: [String: ColladaLight] = [:]
    /// Geometries keyed by identifier.
    public var geometries: [String: ColladaGeometry] = [:]
    /// Nodes keyed by identifier.
    public var nodes: [String: ColladaParserNode] = [:]
    /// Visual scenes keyed by identifier.
    public var visualScenes: [String: ColladaVisualScene] = [:]
    /// Kinematics models keyed by identifier.
    public var kinematicsModels: [String: ColladaKinematicsModel] = [:]
    /// Physics models keyed by identifier.
    public var physicsModels: [String: ColladaPhysicsModel] = [:]
    /// Kinematics scenes keyed by scene URL identifier.
    public var kinematicsScenes: [String: ColladaKinematicsScene] = [:]
    /// Joints keyed by identifier.
    public var joints: [String: ColladaKinematicsJoint] = [:]
}

/// A parsed animation.
public struct ColladaAnimation: Sendable, Equatable {
    /// Sources keyed by identifier.
    public var sources: [String: ColladaParserSource] = [:]
    /// Samplers keyed by identifier.
    public var samplers: [String: ColladaAnimationSampler] = [:]
    /// Channels keyed by target.
    public var channels: [String: ColladaAnimationChannel] = [:]
}

/// A parsed animation sampler.
public struct ColladaAnimationSampler: Sendable, Equatable {
    /// Source identifiers keyed by semantic.
    public var inputs: [String: String] = [:]
}

/// A parsed animation channel target.
public struct ColladaAnimationChannel: Sendable, Equatable {
    /// The target node identifier.
    public var id: String = ""
    /// The target transform identifier.
    public var sid: String = ""
    /// The selected member name.
    public var member: String?
    /// The selected array indices.
    public var indices: [Int]?
    /// Whether the target uses array syntax.
    public var arraySyntax: Bool = false
    /// Whether the target uses member syntax.
    public var memberSyntax: Bool = false
    /// The sampler identifier.
    public var sampler: String = ""
}

/// A parsed animation clip.
public struct ColladaAnimationClip: Sendable, Equatable {
    /// The clip name.
    public var name: String = "default"
    /// The clip start time.
    public var start: CGFloat = 0
    /// The clip end time.
    public var end: CGFloat = 0
    /// The animation identifiers in the clip.
    public var animations: [String] = []
}

/// A parsed controller.
public struct ColladaController: Sendable, Equatable {
    /// The target geometry identifier.
    public var id: String?
    /// The skin definition.
    public var skin: ColladaSkin?
}

/// A parsed skin controller.
public struct ColladaSkin: Sendable, Equatable {
    /// Sources keyed by identifier.
    public var sources: [String: ColladaParserSource] = [:]
    /// The bind shape matrix elements.
    public var bindShapeMatrix: [CGFloat]?
    /// The joint inputs.
    public var joints: ColladaJoints?
    /// The vertex weights.
    public var vertexWeights: ColladaVertexWeights?
}

/// Parsed joint inputs.
public struct ColladaJoints: Sendable, Equatable {
    /// Source identifiers keyed by semantic.
    public var inputs: [String: String] = [:]
}

/// Parsed vertex weights.
public struct ColladaVertexWeights: Sendable, Equatable {
    /// Inputs keyed by semantic.
    public var inputs: [String: ColladaVertexWeightInput] = [:]
    /// The vertex influence counts.
    public var vcount: [Int]?
    /// The flattened vertex weight index list.
    public var v: [Int]?
}

/// A vertex weight input.
public struct ColladaVertexWeightInput: Sendable, Equatable {
    /// The source identifier.
    public var id: String = ""
    /// The input offset.
    public var offset: Int = 0
}

/// A parsed image.
public struct ColladaImage: Sendable, Equatable {
    /// The image source path.
    public var initFrom: String = ""
}

/// A parsed effect.
public struct ColladaEffect: Sendable, Equatable {
    /// The common profile definition.
    public var profile: ColladaEffectProfileCommon?
}

/// A parsed `profile_COMMON` effect definition.
public struct ColladaEffectProfileCommon: Sendable, Equatable {
    /// Surfaces keyed by side identifier.
    public var surfaces: [String: ColladaEffectSurface] = [:]
    /// Samplers keyed by side identifier.
    public var samplers: [String: ColladaEffectSampler] = [:]
    /// The effect technique.
    public var technique: ColladaEffectTechnique?
    /// The extra effect data.
    public var extra: ColladaEffectExtra?
}

/// A parsed effect surface.
public struct ColladaEffectSurface: Sendable, Equatable {
    /// The image identifier.
    public var initFrom: String?
}

/// A parsed effect sampler.
public struct ColladaEffectSampler: Sendable, Equatable {
    /// The surface identifier.
    public var source: String?
}

/// A parsed effect technique.
public struct ColladaEffectTechnique: Sendable, Equatable {
    /// The shading model name.
    public var type: String?
    /// The technique parameters.
    public var parameters: ColladaEffectParameters?
    /// The extra technique data.
    public var extra: ColladaEffectExtra?
}

/// Parsed effect technique parameters.
public struct ColladaEffectParameters: Sendable, Equatable {
    /// The emission parameter.
    public var emission: ColladaParserEffectParameter?
    /// The diffuse parameter.
    public var diffuse: ColladaParserEffectParameter?
    /// The specular parameter.
    public var specular: ColladaParserEffectParameter?
    /// The bump parameter.
    public var bump: ColladaParserEffectParameter?
    /// The ambient parameter.
    public var ambient: ColladaParserEffectParameter?
    /// The shininess parameter.
    public var shininess: ColladaParserEffectParameter?
    /// The transparency parameter.
    public var transparency: ColladaParserEffectParameter?
    /// The transparent parameter and opaque mode.
    public var transparent: ColladaEffectTransparent?
}

/// A parsed effect parameter value.
public struct ColladaParserEffectParameter: Sendable, Equatable {
    /// The color elements.
    public var color: [CGFloat]?
    /// The scalar value.
    public var float: CGFloat?
    /// The texture reference.
    public var texture: ColladaEffectTexture?
}

/// A parsed effect texture reference.
public struct ColladaEffectTexture: Sendable, Equatable {
    /// The sampler identifier.
    public var id: String = ""
    /// The texture extra data.
    public var extra: ColladaEffectParameterTexture = ColladaEffectParameterTexture()
}

/// A parsed transparent parameter.
public struct ColladaEffectTransparent: Sendable, Equatable {
    /// The opaque mode.
    public var opaque: String = "A_ONE"
    /// The parameter value.
    public var data: ColladaParserEffectParameter = ColladaParserEffectParameter()
}

/// A parsed texture extra block.
public struct ColladaEffectParameterTexture: Sendable, Equatable {
    /// The texture transform technique values.
    public var technique: ColladaEffectTextureTechnique = ColladaEffectTextureTechnique()
    /// The bump texture data.
    public var bump: ColladaEffectExtraTechniqueBump?
}

/// Parsed texture transform values.
public struct ColladaEffectTextureTechnique: Sendable, Equatable {
    /// The U repeat value.
    public var repeatU: CGFloat?
    /// The V repeat value.
    public var repeatV: CGFloat?
    /// The U offset value.
    public var offsetU: CGFloat?
    /// The V offset value.
    public var offsetV: CGFloat?
    /// The U wrap mode.
    public var wrapU: Int?
    /// The V wrap mode.
    public var wrapV: Int?
}

/// A parsed bump texture block.
public struct ColladaEffectExtraTechniqueBump: Sendable, Equatable {
    /// The bump texture reference.
    public var texture: ColladaEffectExtraTechniqueBumpTexture?
}

/// A parsed bump texture reference.
public struct ColladaEffectExtraTechniqueBumpTexture: Sendable, Equatable {
    /// The sampler identifier.
    public var id: String = ""
    /// The texture coordinate semantic.
    public var texcoord: String = ""
    /// The nested texture extra data.
    public var extra: ColladaEffectParameterTextureBox?
}

/// A box that breaks the recursive texture extra reference.
public indirect enum ColladaEffectParameterTextureBox: Sendable, Equatable {
    /// A nested texture parameter value.
    case texture(ColladaEffectParameterTexture)
}

/// A parsed effect extra block.
public struct ColladaEffectExtra: Sendable, Equatable {
    /// The extra technique.
    public var technique: ColladaEffectExtraTechnique?
}

/// A parsed effect extra technique.
public struct ColladaEffectExtraTechnique: Sendable, Equatable {
    /// The double-sided flag.
    public var doubleSided: Int?
    /// The bump texture block.
    public var bump: ColladaEffectExtraTechniqueBump?
}

/// A parsed material.
public struct ColladaMaterial: Sendable, Equatable {
    /// The material name.
    public var name: String?
    /// The effect identifier.
    public var url: String?
}

/// A parsed camera.
public struct ColladaCamera: Sendable, Equatable {
    /// The camera name.
    public var name: String?
    /// The camera optics.
    public var optics: ColladaCameraOptics?
}

/// A parsed camera optics block.
public struct ColladaCameraOptics: Sendable, Equatable {
    /// The projection type.
    public var technique: String?
    /// The projection parameters.
    public var parameters: ColladaCameraParameters?
}

/// Parsed camera projection parameters.
public struct ColladaCameraParameters: Sendable, Equatable {
    /// The horizontal field of view.
    public var xfov: CGFloat?
    /// The vertical field of view.
    public var yfov: CGFloat?
    /// The horizontal magnification.
    public var xmag: CGFloat?
    /// The vertical magnification.
    public var ymag: CGFloat?
    /// The near clip plane.
    public var znear: CGFloat?
    /// The far clip plane.
    public var zfar: CGFloat?
    /// The aspect ratio.
    public var aspectRatio: CGFloat?
}

/// A parsed light.
public struct ColladaLight: Sendable, Equatable {
    /// The light type.
    public var technique: String?
    /// The light parameters.
    public var parameters: ColladaLightParameters?
}

/// Parsed light parameters.
public struct ColladaLightParameters: Sendable, Equatable {
    /// The linear working-space light color.
    public var color: Color?
    /// The spot light falloff angle.
    public var falloffAngle: CGFloat?
    /// The light distance.
    public var distance: CGFloat?
}

/// A parsed geometry.
public struct ColladaGeometry: Sendable, Equatable {
    /// The geometry name.
    public var name: String?
    /// Sources keyed by identifier.
    public var sources: [String: ColladaParserSource] = [:]
    /// Vertex source identifiers keyed by semantic.
    public var vertices: [String: String] = [:]
    /// Geometry primitives.
    public var primitives: [ColladaGeometryPrimitive] = []
}

/// A parsed source array.
public struct ColladaParserSource: Sendable, Equatable {
    /// Floating-point source values.
    public var array: [CGFloat] = []
    /// String source values from a name array.
    public var names: [String] = []
    /// The element stride.
    public var stride: Int = 3
}

/// A parsed geometry primitive.
public struct ColladaGeometryPrimitive: Sendable, Equatable {
    /// The primitive element name.
    public var type: String = ""
    /// The material symbol.
    public var material: String?
    /// The primitive count.
    public var count: Int = 0
    /// Inputs keyed by semantic and set.
    public var inputs: [String: ColladaPrimitiveInput] = [:]
    /// The interleaved vertex stride.
    public var stride: Int = 0
    /// Whether the primitive has texture coordinates.
    public var hasUV: Bool = false
    /// The polygon vertex counts.
    public var vcount: [Int]?
    /// The flattened index list.
    public var p: [Int]?
}

/// A geometry primitive input.
public struct ColladaPrimitiveInput: Sendable, Equatable {
    /// The source identifier.
    public var id: String = ""
    /// The input offset.
    public var offset: Int = 0
}

/// A parsed kinematics joint.
public struct ColladaKinematicsJoint: Sendable, Equatable {
    /// The joint side identifier.
    public var sid: String?
    /// The joint name.
    public var name: String = ""
    /// The joint axis.
    public var axis: Vector3 = Vector3()
    /// The joint limits.
    public var limits: ColladaJointLimits = ColladaJointLimits()
    /// The joint type.
    public var type: String = ""
    /// Whether the joint is static.
    public var isStatic: Bool = false
    /// The zero position.
    public var zeroPosition: CGFloat = 0
    /// The middle position.
    public var middlePosition: CGFloat = 0

    /// The `static` property name used by Three.js.
    public var `static`: Bool {
        get { isStatic }
        set { isStatic = newValue }
    }
}

/// Joint limits.
public struct ColladaJointLimits: Sendable, Equatable {
    /// The minimum limit.
    public var min: CGFloat = 0
    /// The maximum limit.
    public var max: CGFloat = 0
}

/// A parsed kinematics model.
public struct ColladaKinematicsModel: Sendable, Equatable {
    /// The model name.
    public var name: String = ""
    /// Joints keyed by side identifier.
    public var joints: [String: ColladaKinematicsJoint] = [:]
    /// Model links.
    public var links: [ColladaKinematicsLink] = []
}

/// A parsed kinematics link.
public struct ColladaKinematicsLink: Sendable, Equatable {
    /// The link side identifier.
    public var sid: String?
    /// The link name.
    public var name: String = ""
    /// Full attachments.
    public var attachments: [ColladaKinematicsAttachment] = []
    /// Link transforms.
    public var transforms: [ColladaKinematicsTransform] = []
}

/// A parsed kinematics attachment.
public struct ColladaKinematicsAttachment: Sendable, Equatable {
    /// The attached joint identifier.
    public var joint: String = ""
    /// Attachment transforms.
    public var transforms: [ColladaKinematicsTransform] = []
    /// Attached links.
    public var links: [ColladaKinematicsLink] = []
}

/// A kinematics transform value.
public enum ColladaKinematicsTransformValue: Sendable, Equatable {
    /// A 4x4 matrix value.
    case matrix(Matrix4)
    /// A 3D vector value.
    case vector(Vector3)
}

/// A parsed kinematics transform.
public struct ColladaKinematicsTransform: Sendable, Equatable {
    /// The transform element name.
    public var type: String = ""
    /// The transform value.
    public var obj: ColladaKinematicsTransformValue?
    /// The rotation angle in radians.
    public var angle: CGFloat?
}

/// A parsed physics model.
public struct ColladaPhysicsModel: Sendable, Equatable {
    /// The model name.
    public var name: String = ""
    /// Rigid bodies keyed by name.
    public var rigidBodies: [String: ColladaPhysicsRigidBody] = [:]
}

/// A parsed physics rigid body.
public struct ColladaPhysicsRigidBody: Sendable, Equatable {
    /// The inertia elements.
    public var inertia: [CGFloat]?
    /// The body mass.
    public var mass: CGFloat?
}

/// A parsed kinematics scene.
public struct ColladaKinematicsScene: Sendable, Equatable {
    /// Bound joint axes.
    public var bindJointAxis: [ColladaBindJointAxis] = []
}

/// A parsed bound joint axis.
public struct ColladaBindJointAxis: Sendable, Equatable {
    /// The target node identifier.
    public var target: String = ""
    /// The joint axis reference.
    public var axis: String?
    /// The joint index.
    public var jointIndex: String?
}

/// A parsed node instance.
public struct ColladaNodeInstance: Sendable, Equatable {
    /// The referenced resource identifier.
    public var id: String = ""
    /// Material targets keyed by symbol.
    public var materials: [String: String] = [:]
    /// Skeleton root identifiers.
    public var skeletons: [String] = []
}

/// A parsed transform value stored on a node.
public struct ColladaTransformData: Sendable, Equatable {
    /// The transform element name.
    public var type: String = ""
    /// The matrix elements.
    public var array: [CGFloat]?
    /// The X translation or scale.
    public var x: CGFloat?
    /// The Y translation or scale.
    public var y: CGFloat?
    /// The Z translation or scale.
    public var z: CGFloat?
    /// The rotation axis.
    public var axis: [CGFloat]?
    /// The rotation angle in degrees.
    public var angle: CGFloat?
}

/// A parsed scene node.
public struct ColladaParserNode: Sendable, Equatable {
    /// The node name.
    public var name: String = ""
    /// The node type.
    public var type: String?
    /// The node identifier.
    public var id: String?
    /// The node side identifier.
    public var sid: String?
    /// The accumulated local transform.
    public var matrix: Matrix4 = Matrix4()
    /// Child node identifiers.
    public var nodes: [String] = []
    /// Camera instance identifiers.
    public var instanceCameras: [String] = []
    /// Controller instances.
    public var instanceControllers: [ColladaNodeInstance] = []
    /// Light instance identifiers.
    public var instanceLights: [String] = []
    /// Geometry instances.
    public var instanceGeometries: [ColladaNodeInstance] = []
    /// Referenced node identifiers.
    public var instanceNodes: [String] = []
    /// Transform element names keyed by side identifier.
    public var transforms: [String: String] = [:]
    /// Transform values keyed by side identifier.
    public var transformData: [String: ColladaTransformData] = [:]
    /// Transform side identifiers in order.
    public var transformOrder: [String] = []
}

/// A parsed visual scene.
public struct ColladaVisualScene: Sendable, Equatable {
    /// The visual scene name.
    public var name: String?
    /// Top-level scene nodes.
    public var children: [ColladaParserNode] = []
}

/// Parses Collada XML documents into intermediate data structures.
///
/// ```js
/// const parser = new ColladaParser();
/// const result = parser.parse( text );
/// ```
///
/// ```swift
/// let parser = ColladaParser()
/// let result = parser.parse(text)
/// ```
@MainActor
public final class ColladaParser {
    /// The generated identifier counter.
    public var count: Int = 0
    /// The parsed library from the last parse call.
    public var library: ColladaLibrary = ColladaLibrary()
    /// The root Collada XML element from the last parse call.
    public var collada: XMLNode?

    /// Creates a parser with a zero identifier counter.
    public init() {}

    /// Returns a new default identifier and increments the counter.
    ///
    /// ```js
    /// const id = parser.generateId();
    /// ```
    ///
    /// ```swift
    /// let id = parser.generateId()
    /// ```
    public func generateId() -> String {
        let id = "three_default_\(count)"
        count += 1
        return id
    }

    /// Parses Collada XML text into intermediate data structures.
    ///
    /// Returns `nil` when the text is empty or the XML cannot be parsed.
    ///
    /// ```js
    /// const result = parser.parse( text );
    /// ```
    ///
    /// ```swift
    /// let result = parser.parse(text)
    /// ```
    public func parse(_ text: String) -> ColladaDocument? {
        if text.isEmpty {
            return nil
        }

        let document: XMLDocument
        do {
            document = try XMLDocument(xmlString: text, options: [])
        } catch let failure {
            error("THREE.ColladaLoader: Failed to parse collada file.\n", failure.localizedDescription)
            return nil
        }

        let parserErrors = descendants(document, named: "parsererror")
        if let parserError = parserErrors.first {
            let errorText: String
            if let errorElement = getElementsByTagName(parserError, "div").first {
                errorText = errorElement.stringValue ?? ""
            } else {
                errorText = parserErrorToText(parserError)
            }
            error("THREE.ColladaLoader: Failed to parse collada file.\n", errorText)
            return nil
        }

        guard let collada = getElementsByTagName(document, "COLLADA").first else {
            error("THREE.ColladaLoader: Failed to parse collada file.\n", "Missing COLLADA element.")
            return nil
        }

        let version = attributeValue(collada, "version")
        log("THREE.ColladaLoader: File version", version ?? "")

        let assetNode = getElementsByTagName(collada, "asset").first
        let asset = assetNode.map { parseAsset($0) } ?? ColladaAsset()

        let library = ColladaLibrary()
        self.library = library
        self.collada = collada

        parseLibrary(collada, "library_animations", "animation") { self.parseAnimation($0) }
        parseLibrary(collada, "library_animation_clips", "animation_clip") { self.parseAnimationClip($0) }
        parseLibrary(collada, "library_controllers", "controller") { self.parseController($0) }
        parseLibrary(collada, "library_images", "image") { self.parseImage($0) }
        parseLibrary(collada, "library_effects", "effect") { self.parseEffect($0) }
        parseLibrary(collada, "library_materials", "material") { self.parseMaterial($0) }
        parseLibrary(collada, "library_cameras", "camera") { self.parseCamera($0) }
        parseLibrary(collada, "library_lights", "light") { self.parseLight($0) }
        parseLibrary(collada, "library_geometries", "geometry") { self.parseGeometry($0) }
        parseLibrary(collada, "library_nodes", "node") { self.parseNode($0) }
        parseLibrary(collada, "library_visual_scenes", "visual_scene") { self.parseVisualScene($0) }
        parseLibrary(collada, "library_joints", "joint") { self.parseLibraryJoint($0) }
        parseLibrary(collada, "library_kinematics_models", "kinematics_model") { self.parseKinematicsModel($0) }
        parseLibrary(collada, "library_physics_models", "physics_model") { self.parsePhysicsModel($0) }
        parseLibrary(collada, "scene", "instance_kinematics_scene") { self.parseKinematicsScene($0) }

        return ColladaDocument(library: self.library, asset: asset, collada: collada)
    }

    /// Converts a parser error element to trimmed text with newlines between elements.
    ///
    /// ```js
    /// const message = parser.parserErrorToText( parserError );
    /// ```
    ///
    /// ```swift
    /// let message = parser.parserErrorToText(parserError)
    /// ```
    public func parserErrorToText(_ parserError: XMLNode) -> String {
        var parts: [String] = []
        var queue: [XMLNode] = [parserError]
        var index = 0
        while index < queue.count {
            let node = queue[index]
            index += 1
            if node.kind == .text {
                parts.append(node.stringValue ?? "")
            } else {
                parts.append("\n")
                if let children = node.children {
                    queue.append(contentsOf: children)
                }
            }
        }
        return parts.joined().trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Parses the `asset` element.
    ///
    /// ```js
    /// const asset = parser.parseAsset( assetXML );
    /// ```
    ///
    /// ```swift
    /// let asset = parser.parseAsset(assetXML)
    /// ```
    @discardableResult
    public func parseAsset(_ xml: XMLNode) -> ColladaAsset {
        let unit = parseAssetUnit(getElementsByTagName(xml, "unit").first)
        let upAxis = parseAssetUpAxis(getElementsByTagName(xml, "up_axis").first)
        return ColladaAsset(unit: unit, upAxis: upAxis)
    }

    /// Parses the unit scale from a `unit` element.
    ///
    /// ```js
    /// const unit = parser.parseAssetUnit( unitXML );
    /// ```
    ///
    /// ```swift
    /// let unit = parser.parseAssetUnit(unitXML)
    /// ```
    public func parseAssetUnit(_ xml: XMLNode?) -> CGFloat {
        guard let xml, let meter = attributeValue(xml, "meter") else {
            return 1
        }
        return floatValue(meter)
    }

    /// Parses the up axis from an `up_axis` element.
    ///
    /// ```js
    /// const upAxis = parser.parseAssetUpAxis( upAxisXML );
    /// ```
    ///
    /// ```swift
    /// let upAxis = parser.parseAssetUpAxis(upAxisXML)
    /// ```
    public func parseAssetUpAxis(_ xml: XMLNode?) -> String {
        guard let xml else { return "Y_UP" }
        return xml.stringValue ?? ""
    }

    /// Parses a library element and calls the parser for each child element.
    ///
    /// ```js
    /// parser.parseLibrary( collada, 'library_geometries', 'geometry', callback );
    /// ```
    ///
    /// ```swift
    /// parser.parseLibrary(collada, "library_geometries", "geometry") { node in }
    /// ```
    public func parseLibrary(
        _ xml: XMLNode,
        _ libraryName: String,
        _ nodeName: String,
        _ parser: (XMLNode) -> Void,
    ) {
        guard let library = getElementsByTagName(xml, libraryName).first else {
            return
        }
        for element in getElementsByTagName(library, nodeName) {
            parser(element)
        }
    }

    /// Parses an animation element.
    ///
    /// ```js
    /// parser.parseAnimation( animationXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseAnimation(animationXML)
    /// ```
    @discardableResult
    public func parseAnimation(_ xml: XMLNode) -> ColladaAnimation {
        var data = ColladaAnimation()
        var hasChildren = false

        for child in elementChildren(xml) {
            let name = child.name ?? ""
            switch name {
            case "source":
                let id = attributeValue(child, "id") ?? ""
                data.sources[id] = parseSource(child)
            case "sampler":
                let id = attributeValue(child, "id") ?? ""
                data.samplers[id] = parseAnimationSampler(child)
            case "channel":
                let id = attributeValue(child, "target") ?? ""
                data.channels[id] = parseAnimationChannel(child)
            case "animation":
                parseAnimation(child)
                hasChildren = true
            default:
                break
            }
        }

        if hasChildren == false {
            let identifier = attributeValue(xml, "id")
            let key = (identifier?.isEmpty == false) ? identifier! : MathUtils.generateUUID()
            library.animations[key] = data
        }

        return data
    }

    /// Parses an animation sampler element.
    ///
    /// ```js
    /// const sampler = parser.parseAnimationSampler( samplerXML );
    /// ```
    ///
    /// ```swift
    /// let sampler = parser.parseAnimationSampler(samplerXML)
    /// ```
    @discardableResult
    public func parseAnimationSampler(_ xml: XMLNode) -> ColladaAnimationSampler {
        var data = ColladaAnimationSampler()
        for child in elementChildren(xml) where child.name == "input" {
            let id = parseId(attributeValue(child, "source") ?? "")
            let semantic = attributeValue(child, "semantic") ?? ""
            data.inputs[semantic] = id
        }
        return data
    }

    /// Parses an animation channel element.
    ///
    /// ```js
    /// const channel = parser.parseAnimationChannel( channelXML );
    /// ```
    ///
    /// ```swift
    /// let channel = parser.parseAnimationChannel(channelXML)
    /// ```
    @discardableResult
    public func parseAnimationChannel(_ xml: XMLNode) -> ColladaAnimationChannel {
        var data = ColladaAnimationChannel()
        let target = attributeValue(xml, "target") ?? ""

        var parts = target.components(separatedBy: "/")
        let id = parts.isEmpty ? "" : parts.removeFirst()
        var sid = parts.isEmpty ? "" : parts.removeFirst()

        let arraySyntax = sid.contains("(")
        let memberSyntax = sid.contains(".")

        if memberSyntax {
            parts = sid.components(separatedBy: ".")
            sid = parts.isEmpty ? "" : parts.removeFirst()
            data.member = parts.isEmpty ? nil : parts.removeFirst()
        } else if arraySyntax {
            var indexParts = sid.components(separatedBy: "(")
            sid = indexParts.isEmpty ? "" : indexParts.removeFirst()
            data.indices = indexParts.map { intValue($0.replacingOccurrences(of: ")", with: "")) }
        }

        data.id = id
        data.sid = sid
        data.arraySyntax = arraySyntax
        data.memberSyntax = memberSyntax
        data.sampler = parseId(attributeValue(xml, "source") ?? "")
        return data
    }

    /// Parses an animation clip element.
    ///
    /// ```js
    /// parser.parseAnimationClip( clipXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseAnimationClip(clipXML)
    /// ```
    @discardableResult
    public func parseAnimationClip(_ xml: XMLNode) -> ColladaAnimationClip {
        var data = ColladaAnimationClip()
        let name = attributeValue(xml, "id")
        data.name = (name?.isEmpty == false) ? name! : "default"
        data.start = floatAttributeValue(xml, "start")
        data.end = floatAttributeValue(xml, "end")

        for child in elementChildren(xml) where child.name == "instance_animation" {
            data.animations.append(parseId(attributeValue(child, "url") ?? ""))
        }

        library.clips[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Parses a controller element.
    ///
    /// ```js
    /// parser.parseController( controllerXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseController(controllerXML)
    /// ```
    @discardableResult
    public func parseController(_ xml: XMLNode) -> ColladaController {
        var data = ColladaController()
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "skin":
                data.id = parseId(attributeValue(child, "source") ?? "")
                data.skin = parseSkin(child)
            case "morph":
                data.id = parseId(attributeValue(child, "source") ?? "")
                warn("THREE.ColladaLoader: Morph target animation not supported yet.")
            default:
                break
            }
        }
        library.controllers[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Parses a skin element.
    ///
    /// ```js
    /// const skin = parser.parseSkin( skinXML );
    /// ```
    ///
    /// ```swift
    /// let skin = parser.parseSkin(skinXML)
    /// ```
    @discardableResult
    public func parseSkin(_ xml: XMLNode) -> ColladaSkin {
        var data = ColladaSkin()
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "bind_shape_matrix":
                data.bindShapeMatrix = parseFloats(textValue(child))
            case "source":
                let id = attributeValue(child, "id") ?? ""
                data.sources[id] = parseSource(child)
            case "joints":
                data.joints = parseJoints(child)
            case "vertex_weights":
                data.vertexWeights = parseVertexWeights(child)
            default:
                break
            }
        }
        return data
    }

    /// Parses a joints element.
    ///
    /// ```js
    /// const joints = parser.parseJoints( jointsXML );
    /// ```
    ///
    /// ```swift
    /// let joints = parser.parseJoints(jointsXML)
    /// ```
    @discardableResult
    public func parseJoints(_ xml: XMLNode) -> ColladaJoints {
        var data = ColladaJoints()
        for child in elementChildren(xml) where child.name == "input" {
            let semantic = attributeValue(child, "semantic") ?? ""
            let id = parseId(attributeValue(child, "source") ?? "")
            data.inputs[semantic] = id
        }
        return data
    }

    /// Parses a vertex weights element.
    ///
    /// ```js
    /// const weights = parser.parseVertexWeights( weightsXML );
    /// ```
    ///
    /// ```swift
    /// let weights = parser.parseVertexWeights(weightsXML)
    /// ```
    @discardableResult
    public func parseVertexWeights(_ xml: XMLNode) -> ColladaVertexWeights {
        var data = ColladaVertexWeights()
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "input":
                let semantic = attributeValue(child, "semantic") ?? ""
                let id = parseId(attributeValue(child, "source") ?? "")
                let offset = intValue(attributeValue(child, "offset"))
                data.inputs[semantic] = ColladaVertexWeightInput(id: id, offset: offset)
            case "vcount":
                data.vcount = parseInts(textValue(child))
            case "v":
                data.v = parseInts(textValue(child))
            default:
                break
            }
        }
        return data
    }

    /// Parses an image element.
    ///
    /// ```js
    /// parser.parseImage( imageXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseImage(imageXML)
    /// ```
    @discardableResult
    public func parseImage(_ xml: XMLNode) -> ColladaImage {
        var data = ColladaImage()
        if let initFrom = getElementsByTagName(xml, "init_from").first {
            data.initFrom = initFrom.stringValue ?? ""
        }
        library.images[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Parses an effect element.
    ///
    /// ```js
    /// parser.parseEffect( effectXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseEffect(effectXML)
    /// ```
    @discardableResult
    public func parseEffect(_ xml: XMLNode) -> ColladaEffect {
        var data = ColladaEffect()
        for child in elementChildren(xml) where child.name == "profile_COMMON" {
            data.profile = parseEffectProfileCOMMON(child)
        }
        library.effects[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Parses a `profile_COMMON` element.
    ///
    /// ```js
    /// const profile = parser.parseEffectProfileCOMMON( profileXML );
    /// ```
    ///
    /// ```swift
    /// let profile = parser.parseEffectProfileCOMMON(profileXML)
    /// ```
    @discardableResult
    public func parseEffectProfileCOMMON(_ xml: XMLNode) -> ColladaEffectProfileCommon {
        var data = ColladaEffectProfileCommon()
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "newparam":
                parseEffectNewparam(child, &data)
            case "technique":
                data.technique = parseEffectTechnique(child)
            case "extra":
                data.extra = parseEffectExtra(child)
            default:
                break
            }
        }
        return data
    }

    /// Parses a `newparam` element into the given profile data.
    ///
    /// ```js
    /// parser.parseEffectNewparam( newparamXML, data );
    /// ```
    ///
    /// ```swift
    /// parser.parseEffectNewparam(newparamXML, &data)
    /// ```
    public func parseEffectNewparam(_ xml: XMLNode, _ data: inout ColladaEffectProfileCommon) {
        let sid = attributeValue(xml, "sid") ?? ""
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "surface":
                data.surfaces[sid] = parseEffectSurface(child)
            case "sampler2D":
                data.samplers[sid] = parseEffectSampler(child)
            default:
                break
            }
        }
    }

    /// Parses an effect surface element.
    ///
    /// ```js
    /// const surface = parser.parseEffectSurface( surfaceXML );
    /// ```
    ///
    /// ```swift
    /// let surface = parser.parseEffectSurface(surfaceXML)
    /// ```
    @discardableResult
    public func parseEffectSurface(_ xml: XMLNode) -> ColladaEffectSurface {
        var data = ColladaEffectSurface()
        for child in elementChildren(xml) where child.name == "init_from" {
            data.initFrom = child.stringValue ?? ""
        }
        return data
    }

    /// Parses an effect sampler element.
    ///
    /// ```js
    /// const sampler = parser.parseEffectSampler( samplerXML );
    /// ```
    ///
    /// ```swift
    /// let sampler = parser.parseEffectSampler(samplerXML)
    /// ```
    @discardableResult
    public func parseEffectSampler(_ xml: XMLNode) -> ColladaEffectSampler {
        var data = ColladaEffectSampler()
        for child in elementChildren(xml) where child.name == "source" {
            data.source = child.stringValue ?? ""
        }
        return data
    }

    /// Parses an effect technique element.
    ///
    /// ```js
    /// const technique = parser.parseEffectTechnique( techniqueXML );
    /// ```
    ///
    /// ```swift
    /// let technique = parser.parseEffectTechnique(techniqueXML)
    /// ```
    @discardableResult
    public func parseEffectTechnique(_ xml: XMLNode) -> ColladaEffectTechnique {
        var data = ColladaEffectTechnique()
        for child in elementChildren(xml) {
            let name = child.name ?? ""
            switch name {
            case "constant", "lambert", "blinn", "phong":
                data.type = name
                data.parameters = parseEffectParameters(child)
            case "extra":
                data.extra = parseEffectExtra(child)
            default:
                break
            }
        }
        return data
    }

    /// Parses effect parameters.
    ///
    /// ```js
    /// const parameters = parser.parseEffectParameters( parametersXML );
    /// ```
    ///
    /// ```swift
    /// let parameters = parser.parseEffectParameters(parametersXML)
    /// ```
    @discardableResult
    public func parseEffectParameters(_ xml: XMLNode) -> ColladaEffectParameters {
        var data = ColladaEffectParameters()
        for child in elementChildren(xml) {
            let name = child.name ?? ""
            switch name {
            case "emission":
                data.emission = parseEffectParameter(child)
            case "diffuse":
                data.diffuse = parseEffectParameter(child)
            case "specular":
                data.specular = parseEffectParameter(child)
            case "bump":
                data.bump = parseEffectParameter(child)
            case "ambient":
                data.ambient = parseEffectParameter(child)
            case "shininess":
                data.shininess = parseEffectParameter(child)
            case "transparency":
                data.transparency = parseEffectParameter(child)
            case "transparent":
                let opaque = attributeValue(child, "opaque") ?? "A_ONE"
                data.transparent = ColladaEffectTransparent(opaque: opaque, data: parseEffectParameter(child))
            default:
                break
            }
        }
        return data
    }

    /// Parses one effect parameter element.
    ///
    /// ```js
    /// const parameter = parser.parseEffectParameter( parameterXML );
    /// ```
    ///
    /// ```swift
    /// let parameter = parser.parseEffectParameter(parameterXML)
    /// ```
    @discardableResult
    public func parseEffectParameter(_ xml: XMLNode) -> ColladaParserEffectParameter {
        var data = ColladaParserEffectParameter()
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "color":
                data.color = parseFloats(textValue(child))
            case "float":
                data.float = floatValue(textValue(child))
            case "texture":
                var texture = ColladaEffectTexture()
                texture.id = attributeValue(child, "texture") ?? ""
                texture.extra = parseEffectParameterTexture(child)
                data.texture = texture
            default:
                break
            }
        }
        return data
    }

    /// Parses a texture extra block.
    ///
    /// ```js
    /// const extra = parser.parseEffectParameterTexture( textureXML );
    /// ```
    ///
    /// ```swift
    /// let extra = parser.parseEffectParameterTexture(textureXML)
    /// ```
    @discardableResult
    public func parseEffectParameterTexture(_ xml: XMLNode) -> ColladaEffectParameterTexture {
        var data = ColladaEffectParameterTexture()
        for child in elementChildren(xml) where child.name == "extra" {
            parseEffectParameterTextureExtra(child, &data)
        }
        return data
    }

    /// Parses a texture extra block into the given data.
    ///
    /// ```js
    /// parser.parseEffectParameterTextureExtra( extraXML, data );
    /// ```
    ///
    /// ```swift
    /// parser.parseEffectParameterTextureExtra(extraXML, &data)
    /// ```
    public func parseEffectParameterTextureExtra(_ xml: XMLNode, _ data: inout ColladaEffectParameterTexture) {
        for child in elementChildren(xml) where child.name == "technique" {
            parseEffectParameterTextureExtraTechnique(child, &data)
        }
    }

    /// Parses a texture extra technique block into the given data.
    ///
    /// ```js
    /// parser.parseEffectParameterTextureExtraTechnique( techniqueXML, data );
    /// ```
    ///
    /// ```swift
    /// parser.parseEffectParameterTextureExtraTechnique(techniqueXML, &data)
    /// ```
    public func parseEffectParameterTextureExtraTechnique(_ xml: XMLNode, _ data: inout ColladaEffectParameterTexture) {
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "repeatU":
                data.technique.repeatU = floatValue(textValue(child))
            case "repeatV":
                data.technique.repeatV = floatValue(textValue(child))
            case "offsetU":
                data.technique.offsetU = floatValue(textValue(child))
            case "offsetV":
                data.technique.offsetV = floatValue(textValue(child))
            case "wrapU":
                data.technique.wrapU = wrapMode(child)
            case "wrapV":
                data.technique.wrapV = wrapMode(child)
            case "bump":
                data.bump = parseEffectExtraTechniqueBump(child)
            default:
                break
            }
        }
    }

    /// Parses an effect extra block.
    ///
    /// ```js
    /// const extra = parser.parseEffectExtra( extraXML );
    /// ```
    ///
    /// ```swift
    /// let extra = parser.parseEffectExtra(extraXML)
    /// ```
    @discardableResult
    public func parseEffectExtra(_ xml: XMLNode) -> ColladaEffectExtra {
        var data = ColladaEffectExtra()
        for child in elementChildren(xml) where child.name == "technique" {
            data.technique = parseEffectExtraTechnique(child)
        }
        return data
    }

    /// Parses an effect extra technique block.
    ///
    /// ```js
    /// const technique = parser.parseEffectExtraTechnique( techniqueXML );
    /// ```
    ///
    /// ```swift
    /// let technique = parser.parseEffectExtraTechnique(techniqueXML)
    /// ```
    @discardableResult
    public func parseEffectExtraTechnique(_ xml: XMLNode) -> ColladaEffectExtraTechnique {
        var data = ColladaEffectExtraTechnique()
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "double_sided":
                data.doubleSided = intValue(textValue(child))
            case "bump":
                data.bump = parseEffectExtraTechniqueBump(child)
            default:
                break
            }
        }
        return data
    }

    /// Parses an effect extra bump block.
    ///
    /// ```js
    /// const bump = parser.parseEffectExtraTechniqueBump( bumpXML );
    /// ```
    ///
    /// ```swift
    /// let bump = parser.parseEffectExtraTechniqueBump(bumpXML)
    /// ```
    @discardableResult
    public func parseEffectExtraTechniqueBump(_ xml: XMLNode) -> ColladaEffectExtraTechniqueBump {
        var data = ColladaEffectExtraTechniqueBump()
        for child in elementChildren(xml) where child.name == "texture" {
            var texture = ColladaEffectExtraTechniqueBumpTexture()
            texture.id = attributeValue(child, "texture") ?? ""
            texture.texcoord = attributeValue(child, "texcoord") ?? ""
            texture.extra = .texture(parseEffectParameterTexture(child))
            data.texture = texture
        }
        return data
    }

    /// Parses a material element.
    ///
    /// ```js
    /// parser.parseMaterial( materialXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseMaterial(materialXML)
    /// ```
    @discardableResult
    public func parseMaterial(_ xml: XMLNode) -> ColladaMaterial {
        var data = ColladaMaterial()
        data.name = attributeValue(xml, "name")
        for child in elementChildren(xml) where child.name == "instance_effect" {
            data.url = parseId(attributeValue(child, "url") ?? "")
        }
        library.materials[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Parses a camera element.
    ///
    /// ```js
    /// parser.parseCamera( cameraXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseCamera(cameraXML)
    /// ```
    @discardableResult
    public func parseCamera(_ xml: XMLNode) -> ColladaCamera {
        var data = ColladaCamera()
        data.name = attributeValue(xml, "name")
        for child in elementChildren(xml) where child.name == "optics" {
            data.optics = parseCameraOptics(child)
        }
        library.cameras[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Parses a camera optics element.
    ///
    /// ```js
    /// const optics = parser.parseCameraOptics( opticsXML );
    /// ```
    ///
    /// ```swift
    /// let optics = parser.parseCameraOptics(opticsXML)
    /// ```
    @discardableResult
    public func parseCameraOptics(_ xml: XMLNode) -> ColladaCameraOptics {
        for child in elementChildren(xml) where child.name == "technique_common" {
            return parseCameraTechnique(child)
        }
        return ColladaCameraOptics()
    }

    /// Parses a camera technique element.
    ///
    /// ```js
    /// const technique = parser.parseCameraTechnique( techniqueXML );
    /// ```
    ///
    /// ```swift
    /// let technique = parser.parseCameraTechnique(techniqueXML)
    /// ```
    @discardableResult
    public func parseCameraTechnique(_ xml: XMLNode) -> ColladaCameraOptics {
        var data = ColladaCameraOptics()
        for child in elementChildren(xml) {
            let name = child.name ?? ""
            switch name {
            case "perspective", "orthographic":
                data.technique = name
                data.parameters = parseCameraParameters(child)
            default:
                break
            }
        }
        return data
    }

    /// Parses camera projection parameters.
    ///
    /// ```js
    /// const parameters = parser.parseCameraParameters( parametersXML );
    /// ```
    ///
    /// ```swift
    /// let parameters = parser.parseCameraParameters(parametersXML)
    /// ```
    @discardableResult
    public func parseCameraParameters(_ xml: XMLNode) -> ColladaCameraParameters {
        var data = ColladaCameraParameters()
        for child in elementChildren(xml) {
            let value = floatValue(textValue(child))
            switch child.name ?? "" {
            case "xfov":
                data.xfov = value
            case "yfov":
                data.yfov = value
            case "xmag":
                data.xmag = value
            case "ymag":
                data.ymag = value
            case "znear":
                data.znear = value
            case "zfar":
                data.zfar = value
            case "aspect_ratio":
                data.aspectRatio = value
            default:
                break
            }
        }
        return data
    }

    /// Parses a light element.
    ///
    /// ```js
    /// parser.parseLight( lightXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseLight(lightXML)
    /// ```
    @discardableResult
    public func parseLight(_ xml: XMLNode) -> ColladaLight {
        var data = ColladaLight()
        for child in elementChildren(xml) where child.name == "technique_common" {
            data = parseLightTechnique(child)
        }
        library.lights[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Parses a light technique element.
    ///
    /// ```js
    /// const technique = parser.parseLightTechnique( techniqueXML );
    /// ```
    ///
    /// ```swift
    /// let technique = parser.parseLightTechnique(techniqueXML)
    /// ```
    @discardableResult
    public func parseLightTechnique(_ xml: XMLNode) -> ColladaLight {
        var data = ColladaLight()
        for child in elementChildren(xml) {
            let name = child.name ?? ""
            switch name {
            case "directional", "point", "spot", "ambient":
                data.technique = name
                data.parameters = parseLightParameters(child)
            default:
                break
            }
        }
        return data
    }

    /// Parses light parameters.
    ///
    /// ```js
    /// const parameters = parser.parseLightParameters( parametersXML );
    /// ```
    ///
    /// ```swift
    /// let parameters = parser.parseLightParameters(parametersXML)
    /// ```
    @discardableResult
    public func parseLightParameters(_ xml: XMLNode) -> ColladaLightParameters {
        var data = ColladaLightParameters()
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "color":
                let array = parseFloats(textValue(child))
                if array.count >= 3 {
                    var color = Color()
                    color.fromArray(array)
                    ColorManagement.colorSpaceToWorking(&color, SRGBColorSpace)
                    data.color = color
                }
            case "falloff_angle":
                data.falloffAngle = floatValue(textValue(child))
            case "quadratic_attenuation":
                let f = floatValue(textValue(child))
                data.distance = (f == 0 || f.isNaN) ? 0 : sqrt(1 / f)
            default:
                break
            }
        }
        return data
    }

    /// Parses a geometry element.
    ///
    /// ```js
    /// parser.parseGeometry( geometryXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseGeometry(geometryXML)
    /// ```
    @discardableResult
    public func parseGeometry(_ xml: XMLNode) -> ColladaGeometry? {
        var data = ColladaGeometry()
        data.name = attributeValue(xml, "name")

        guard let mesh = getElementsByTagName(xml, "mesh").first else {
            return nil
        }

        for child in elementChildren(mesh) {
            let id = attributeValue(child, "id") ?? ""
            switch child.name ?? "" {
            case "source":
                data.sources[id] = parseSource(child)
            case "vertices":
                data.vertices = parseGeometryVertices(child)
            case "polygons", "lines", "linestrips", "polylist", "triangles":
                if let primitive = parseGeometryPrimitive(child) {
                    data.primitives.append(primitive)
                }
            default:
                break
            }
        }

        library.geometries[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Parses a source element.
    ///
    /// ```js
    /// const source = parser.parseSource( sourceXML );
    /// ```
    ///
    /// ```swift
    /// let source = parser.parseSource(sourceXML)
    /// ```
    @discardableResult
    public func parseSource(_ xml: XMLNode) -> ColladaParserSource {
        var data = ColladaParserSource()
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "float_array":
                data.array = parseFloats(textValue(child))
            case "Name_array":
                data.names = parseStrings(textValue(child))
            case "technique_common":
                if let accessor = getElementsByTagName(child, "accessor").first {
                    data.stride = intValue(attributeValue(accessor, "stride"), default: data.stride)
                }
            default:
                break
            }
        }
        return data
    }

    /// Parses a vertices element.
    ///
    /// ```js
    /// const vertices = parser.parseGeometryVertices( verticesXML );
    /// ```
    ///
    /// ```swift
    /// let vertices = parser.parseGeometryVertices(verticesXML)
    /// ```
    @discardableResult
    public func parseGeometryVertices(_ xml: XMLNode) -> [String: String] {
        var data: [String: String] = [:]
        for child in elementChildren(xml) {
            let semantic = attributeValue(child, "semantic") ?? ""
            data[semantic] = parseId(attributeValue(child, "source") ?? "")
        }
        return data
    }

    /// Parses a geometry primitive element.
    ///
    /// ```js
    /// const primitive = parser.parseGeometryPrimitive( primitiveXML );
    /// ```
    ///
    /// ```swift
    /// let primitive = parser.parseGeometryPrimitive(primitiveXML)
    /// ```
    @discardableResult
    public func parseGeometryPrimitive(_ xml: XMLNode) -> ColladaGeometryPrimitive? {
        var primitive = ColladaGeometryPrimitive()
        primitive.type = xml.name ?? ""
        primitive.material = attributeValue(xml, "material")
        primitive.count = intValue(attributeValue(xml, "count"))

        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "input":
                let id = parseId(attributeValue(child, "source") ?? "")
                let semantic = attributeValue(child, "semantic") ?? ""
                let offset = intValue(attributeValue(child, "offset"))
                let set = intValue(attributeValue(child, "set"))
                let inputName = set > 0 ? semantic + String(set) : semantic
                primitive.inputs[inputName] = ColladaPrimitiveInput(id: id, offset: offset)
                primitive.stride = max(primitive.stride, offset + 1)
                if semantic == "TEXCOORD" {
                    primitive.hasUV = true
                }
            case "vcount":
                primitive.vcount = parseInts(textValue(child))
            case "p":
                primitive.p = parseInts(textValue(child))
            default:
                break
            }
        }

        if primitive.type == "polygons" {
            let pCount = primitive.p?.count ?? 0
            let polygonCount = primitive.stride > 0 ? pCount / primitive.stride : 0
            primitive.vcount = [polygonCount]
        }

        return primitive
    }

    /// Parses a library joint element.
    ///
    /// ```js
    /// parser.parseLibraryJoint( jointXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseLibraryJoint(jointXML)
    /// ```
    @discardableResult
    public func parseLibraryJoint(_ xml: XMLNode) -> ColladaKinematicsJoint? {
        let joint = parseKinematicsJoint(xml)
        if let joint {
            library.joints[attributeValue(xml, "id") ?? ""] = joint
        }
        return joint
    }

    /// Parses a kinematics model element.
    ///
    /// ```js
    /// parser.parseKinematicsModel( modelXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseKinematicsModel(modelXML)
    /// ```
    @discardableResult
    public func parseKinematicsModel(_ xml: XMLNode) -> ColladaKinematicsModel {
        var data = ColladaKinematicsModel()
        data.name = attributeValue(xml, "name") ?? ""

        for child in elementChildren(xml) where child.name == "technique_common" {
            parseKinematicsTechniqueCommon(child, &data)
        }

        library.kinematicsModels[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Parses a kinematics technique common block into the given model.
    ///
    /// ```js
    /// parser.parseKinematicsTechniqueCommon( techniqueXML, data );
    /// ```
    ///
    /// ```swift
    /// parser.parseKinematicsTechniqueCommon(techniqueXML, &data)
    /// ```
    public func parseKinematicsTechniqueCommon(_ xml: XMLNode, _ data: inout ColladaKinematicsModel) {
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "joint":
                let sid = attributeValue(child, "sid") ?? ""
                if let joint = parseKinematicsJoint(child) {
                    data.joints[sid] = joint
                }
            case "instance_joint":
                let sid = attributeValue(child, "sid") ?? ""
                let id = parseId(attributeValue(child, "url") ?? "")
                if let joint = library.joints[id] {
                    data.joints[sid] = joint
                }
            case "link":
                data.links.append(parseKinematicsLink(child))
            default:
                break
            }
        }
    }

    /// Parses a kinematics joint element.
    ///
    /// ```js
    /// const joint = parser.parseKinematicsJoint( jointXML );
    /// ```
    ///
    /// ```swift
    /// let joint = parser.parseKinematicsJoint(jointXML)
    /// ```
    @discardableResult
    public func parseKinematicsJoint(_ xml: XMLNode) -> ColladaKinematicsJoint? {
        var data: ColladaKinematicsJoint?
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "prismatic", "revolute":
                data = parseKinematicsJointParameter(child)
            default:
                break
            }
        }
        return data
    }

    /// Parses a prismatic or revolute joint parameter element.
    ///
    /// ```js
    /// const joint = parser.parseKinematicsJointParameter( jointXML );
    /// ```
    ///
    /// ```swift
    /// let joint = parser.parseKinematicsJointParameter(jointXML)
    /// ```
    @discardableResult
    public func parseKinematicsJointParameter(_ xml: XMLNode) -> ColladaKinematicsJoint {
        var data = ColladaKinematicsJoint()
        data.sid = attributeValue(xml, "sid")
        data.name = attributeValue(xml, "name") ?? ""
        data.type = xml.name ?? ""

        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "axis":
                let array = parseFloats(textValue(child))
                if array.count >= 3 {
                    data.axis.fromArray(array)
                }
            case "limits":
                let maxNode = descendants(child, named: "max").first
                let minNode = descendants(child, named: "min").first
                if let maxNode {
                    data.limits.max = floatValue(textValue(maxNode))
                }
                if let minNode {
                    data.limits.min = floatValue(textValue(minNode))
                }
            default:
                break
            }
        }

        if data.limits.min >= data.limits.max {
            data.isStatic = true
        }
        data.middlePosition = (data.limits.min + data.limits.max) / 2
        return data
    }

    /// Parses a kinematics link element.
    ///
    /// ```js
    /// const link = parser.parseKinematicsLink( linkXML );
    /// ```
    ///
    /// ```swift
    /// let link = parser.parseKinematicsLink(linkXML)
    /// ```
    @discardableResult
    public func parseKinematicsLink(_ xml: XMLNode) -> ColladaKinematicsLink {
        var data = ColladaKinematicsLink()
        data.sid = attributeValue(xml, "sid")
        data.name = attributeValue(xml, "name") ?? ""

        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "attachment_full":
                data.attachments.append(parseKinematicsAttachment(child))
            case "matrix", "translate", "rotate":
                data.transforms.append(parseKinematicsTransform(child))
            default:
                break
            }
        }
        return data
    }

    /// Parses a kinematics attachment element.
    ///
    /// ```js
    /// const attachment = parser.parseKinematicsAttachment( attachmentXML );
    /// ```
    ///
    /// ```swift
    /// let attachment = parser.parseKinematicsAttachment(attachmentXML)
    /// ```
    @discardableResult
    public func parseKinematicsAttachment(_ xml: XMLNode) -> ColladaKinematicsAttachment {
        var data = ColladaKinematicsAttachment()
        let jointPath = attributeValue(xml, "joint") ?? ""
        data.joint = jointPath.components(separatedBy: "/").last ?? ""

        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "link":
                data.links.append(parseKinematicsLink(child))
            case "matrix", "translate", "rotate":
                data.transforms.append(parseKinematicsTransform(child))
            default:
                break
            }
        }
        return data
    }

    /// Parses a kinematics transform element.
    ///
    /// ```js
    /// const transform = parser.parseKinematicsTransform( transformXML );
    /// ```
    ///
    /// ```swift
    /// let transform = parser.parseKinematicsTransform(transformXML)
    /// ```
    @discardableResult
    public func parseKinematicsTransform(_ xml: XMLNode) -> ColladaKinematicsTransform {
        var data = ColladaKinematicsTransform()
        data.type = xml.name ?? ""
        let array = parseFloats(textValue(xml))

        switch data.type {
        case "matrix":
            var matrix = Matrix4()
            if array.count >= 16 {
                matrix.fromArray(array)
                matrix.transpose()
            }
            data.obj = .matrix(matrix)
        case "translate":
            var vector = Vector3()
            if array.count >= 3 {
                vector.fromArray(array)
            }
            data.obj = .vector(vector)
        case "rotate":
            var vector = Vector3()
            if array.count >= 3 {
                vector.fromArray(array)
            }
            data.obj = .vector(vector)
            data.angle = MathUtils.degToRad(array.count > 3 ? array[3] : 0)
        default:
            break
        }
        return data
    }

    /// Parses a physics model element.
    ///
    /// ```js
    /// parser.parsePhysicsModel( modelXML );
    /// ```
    ///
    /// ```swift
    /// parser.parsePhysicsModel(modelXML)
    /// ```
    @discardableResult
    public func parsePhysicsModel(_ xml: XMLNode) -> ColladaPhysicsModel {
        var data = ColladaPhysicsModel()
        data.name = attributeValue(xml, "name") ?? ""

        for child in elementChildren(xml) where child.name == "rigid_body" {
            let name = attributeValue(child, "name") ?? ""
            var body = ColladaPhysicsRigidBody()
            parsePhysicsRigidBody(child, &body)
            data.rigidBodies[name] = body
        }

        library.physicsModels[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Parses a physics rigid body into the given data.
    ///
    /// ```js
    /// parser.parsePhysicsRigidBody( bodyXML, data );
    /// ```
    ///
    /// ```swift
    /// parser.parsePhysicsRigidBody(bodyXML, &data)
    /// ```
    public func parsePhysicsRigidBody(_ xml: XMLNode, _ data: inout ColladaPhysicsRigidBody) {
        for child in elementChildren(xml) where child.name == "technique_common" {
            parsePhysicsTechniqueCommon(child, &data)
        }
    }

    /// Parses a physics technique common block into the given data.
    ///
    /// ```js
    /// parser.parsePhysicsTechniqueCommon( techniqueXML, data );
    /// ```
    ///
    /// ```swift
    /// parser.parsePhysicsTechniqueCommon(techniqueXML, &data)
    /// ```
    public func parsePhysicsTechniqueCommon(_ xml: XMLNode, _ data: inout ColladaPhysicsRigidBody) {
        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "inertia":
                data.inertia = parseFloats(textValue(child))
            case "mass":
                if let mass = parseFloats(textValue(child)).first {
                    data.mass = mass
                }
            default:
                break
            }
        }
    }

    /// Parses a kinematics scene element.
    ///
    /// ```js
    /// parser.parseKinematicsScene( sceneXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseKinematicsScene(sceneXML)
    /// ```
    @discardableResult
    public func parseKinematicsScene(_ xml: XMLNode) -> ColladaKinematicsScene {
        var data = ColladaKinematicsScene()
        for child in elementChildren(xml) where child.name == "bind_joint_axis" {
            data.bindJointAxis.append(parseKinematicsBindJointAxis(child))
        }
        library.kinematicsScenes[parseId(attributeValue(xml, "url") ?? "")] = data
        return data
    }

    /// Parses a bound joint axis element.
    ///
    /// ```js
    /// const bind = parser.parseKinematicsBindJointAxis( bindXML );
    /// ```
    ///
    /// ```swift
    /// let bind = parser.parseKinematicsBindJointAxis(bindXML)
    /// ```
    @discardableResult
    public func parseKinematicsBindJointAxis(_ xml: XMLNode) -> ColladaBindJointAxis {
        var data = ColladaBindJointAxis()
        let targetPath = attributeValue(xml, "target") ?? ""
        data.target = targetPath.components(separatedBy: "/").last ?? ""

        for child in elementChildren(xml) where child.name == "axis" {
            let param = descendants(child, named: "param").first
            let axis = param?.stringValue ?? ""
            data.axis = axis
            let tmpJointIndex = lastSplit(axis, "inst_")
            let beforeAxis = tmpJointIndex.components(separatedBy: "axis").first ?? ""
            data.jointIndex = beforeAxis.isEmpty ? "" : String(beforeAxis.dropLast())
        }
        return data
    }

    /// Adds missing `id` attributes to all descendant node elements.
    ///
    /// ```js
    /// parser.prepareNodes( xml );
    /// ```
    ///
    /// ```swift
    /// parser.prepareNodes(xml)
    /// ```
    public func prepareNodes(_ xml: XMLNode) {
        for element in descendants(xml, named: "node") where attributeValue(element, "id") == nil {
            setAttribute(element, "id", generateId())
        }
    }

    /// Parses a node element.
    ///
    /// ```js
    /// const node = parser.parseNode( nodeXML );
    /// ```
    ///
    /// ```swift
    /// let node = parser.parseNode(nodeXML)
    /// ```
    @discardableResult
    public func parseNode(_ xml: XMLNode) -> ColladaParserNode {
        var data = ColladaParserNode()
        data.name = attributeValue(xml, "name") ?? ""
        data.type = attributeValue(xml, "type")
        data.id = attributeValue(xml, "id")
        data.sid = attributeValue(xml, "sid")

        for child in elementChildren(xml) {
            let name = child.name ?? ""
            switch name {
            case "node":
                data.nodes.append(attributeValue(child, "id") ?? "")
                parseNode(child)
            case "instance_camera":
                data.instanceCameras.append(parseId(attributeValue(child, "url") ?? ""))
            case "instance_controller":
                data.instanceControllers.append(parseNodeInstance(child))
            case "instance_light":
                data.instanceLights.append(parseId(attributeValue(child, "url") ?? ""))
            case "instance_geometry":
                data.instanceGeometries.append(parseNodeInstance(child))
            case "instance_node":
                data.instanceNodes.append(parseId(attributeValue(child, "url") ?? ""))
            case "matrix":
                let array = parseFloats(textValue(child))
                if array.count >= 16 {
                    var transform = Matrix4()
                    transform.fromArray(array)
                    transform.transpose()
                    data.matrix.multiply(transform)
                }
                let sid = attributeValue(child, "sid") ?? ""
                data.transforms[sid] = name
                var transformData = ColladaTransformData()
                transformData.type = "matrix"
                transformData.array = array
                data.transformData[sid] = transformData
                data.transformOrder.append(sid)
            case "translate":
                let array = parseFloats(textValue(child))
                var vector = Vector3()
                if array.count >= 3 {
                    vector.fromArray(array)
                }
                let x = component(array, 0)
                let y = component(array, 1)
                let z = component(array, 2)
                var translation = Matrix4()
                translation.makeTranslation(x, y, z)
                data.matrix.multiply(translation)
                let sid = attributeValue(child, "sid") ?? ""
                data.transforms[sid] = name
                var transformData = ColladaTransformData()
                transformData.type = "translate"
                transformData.x = x
                transformData.y = y
                transformData.z = z
                data.transformData[sid] = transformData
                data.transformOrder.append(sid)
            case "rotate":
                let array = parseFloats(textValue(child))
                let angle = MathUtils.degToRad(component(array, 3))
                var axis = Vector3()
                if array.count >= 3 {
                    axis.fromArray(array)
                }
                var rotation = Matrix4()
                rotation.makeRotationAxis(axis, angle)
                data.matrix.multiply(rotation)
                let sid = attributeValue(child, "sid") ?? ""
                data.transforms[sid] = name
                var transformData = ColladaTransformData()
                transformData.type = "rotate"
                transformData.axis = [component(array, 0), component(array, 1), component(array, 2)]
                transformData.angle = component(array, 3)
                data.transformData[sid] = transformData
                data.transformOrder.append(sid)
            case "scale":
                let array = parseFloats(textValue(child))
                var scale = Vector3()
                if array.count >= 3 {
                    scale.fromArray(array)
                }
                data.matrix.scale(scale)
                let sid = attributeValue(child, "sid") ?? ""
                data.transforms[sid] = name
                var transformData = ColladaTransformData()
                transformData.type = "scale"
                transformData.x = component(array, 0)
                transformData.y = component(array, 1)
                transformData.z = component(array, 2)
                data.transformData[sid] = transformData
                data.transformOrder.append(sid)
            case "extra":
                break
            default:
                break
            }
        }

        let id = data.id ?? ""
        if hasNode(id: id) {
            warn(
                "THREE.ColladaLoader: There is already a node with ID \(data.id ?? "null"). Exclude current node from further processing."
            )
        } else {
            library.nodes[id] = data
        }
        return data
    }

    /// Parses a node instance element.
    ///
    /// ```js
    /// const instance = parser.parseNodeInstance( instanceXML );
    /// ```
    ///
    /// ```swift
    /// let instance = parser.parseNodeInstance(instanceXML)
    /// ```
    @discardableResult
    public func parseNodeInstance(_ xml: XMLNode) -> ColladaNodeInstance {
        var data = ColladaNodeInstance()
        data.id = parseId(attributeValue(xml, "url") ?? "")

        for child in elementChildren(xml) {
            switch child.name ?? "" {
            case "bind_material":
                for instance in descendants(child, named: "instance_material") {
                    let symbol = attributeValue(instance, "symbol") ?? ""
                    let target = attributeValue(instance, "target") ?? ""
                    data.materials[symbol] = parseId(target)
                }
            case "skeleton":
                data.skeletons.append(parseId(child.stringValue ?? ""))
            default:
                break
            }
        }
        return data
    }

    /// Parses a visual scene element.
    ///
    /// ```js
    /// parser.parseVisualScene( sceneXML );
    /// ```
    ///
    /// ```swift
    /// parser.parseVisualScene(sceneXML)
    /// ```
    @discardableResult
    public func parseVisualScene(_ xml: XMLNode) -> ColladaVisualScene {
        var data = ColladaVisualScene()
        data.name = attributeValue(xml, "name")

        prepareNodes(xml)

        for element in getElementsByTagName(xml, "node") {
            data.children.append(parseNode(element))
        }

        library.visualScenes[attributeValue(xml, "id") ?? ""] = data
        return data
    }

    /// Returns whether a node with the given identifier exists.
    ///
    /// ```js
    /// const exists = parser.hasNode( id );
    /// ```
    ///
    /// ```swift
    /// let exists = parser.hasNode(id)
    /// ```
    public func hasNode(id: String) -> Bool {
        library.nodes[id] != nil
    }

    private func elementChildren(_ xml: XMLNode) -> [XMLNode] {
        (xml.children ?? []).filter { $0.kind == .element }
    }

    private func descendants(_ xml: XMLNode, named name: String) -> [XMLNode] {
        var result: [XMLNode] = []
        for child in xml.children ?? [] {
            if child.name == name {
                result.append(child)
            }
            result.append(contentsOf: descendants(child, named: name))
        }
        return result
    }

    private func attributeValue(_ xml: XMLNode, _ name: String) -> String? {
        (xml as? XMLElement)?.attribute(forName: name)?.stringValue
    }

    private func setAttribute(_ xml: XMLNode, _ name: String, _ value: String) {
        guard let element = xml as? XMLElement, element.attribute(forName: name) == nil else {
            return
        }
        if let attribute = XMLNode.attribute(withName: name, stringValue: value) as? XMLNode {
            element.addAttribute(attribute)
        }
    }

    private func textValue(_ xml: XMLNode) -> String {
        xml.stringValue ?? ""
    }

    private func floatValue(_ text: String?) -> CGFloat {
        guard let text else { return .nan }
        return CGFloat(text.trimmingCharacters(in: .whitespacesAndNewlines)) ?? .nan
    }

    private func floatAttributeValue(_ xml: XMLNode, _ name: String) -> CGFloat {
        guard let text = attributeValue(xml, name), !text.isEmpty else {
            return 0
        }
        return floatValue(text)
    }

    private func intValue(_ text: String?, default defaultValue: Int = 0) -> Int {
        guard let text else { return defaultValue }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let value = Int(trimmed) {
            return value
        }
        if let value = Double(trimmed), value.isFinite {
            return Int(value)
        }
        return defaultValue
    }

    private func component(_ array: [CGFloat], _ index: Int) -> CGFloat {
        index < array.count ? array[index] : 0
    }

    private func wrapMode(_ xml: XMLNode) -> Int {
        let text = textValue(xml)
        let upper = text.uppercased()
        if upper == "TRUE" {
            return 1
        }
        if upper == "FALSE" {
            return 0
        }
        return intValue(text)
    }

    private func lastSplit(_ text: String, _ separator: String) -> String {
        if let range = text.range(of: separator, options: .backwards) {
            return String(text[range.upperBound...])
        }
        return text
    }
}
