import CoreGraphics
import Foundation
import ImageIO
import ThreeAnimation
import ThreeCodecs
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// Errors thrown by `USDZExporter`.
public enum USDZExportError: Error, Equatable, Sendable, CustomStringConvertible {
    /// A compressed texture was encountered and no texture utils were set.
    case compressedTextureRequiresTextureUtils
    /// Texture utils returned an object that is not a readable texture.
    case invalidDecompressedTexture
    /// A texture has no image data.
    case invalidImageData
    /// The image source of a texture cannot be converted to an image.
    case unsupportedTextureImage
    /// The image uses a data texture layout that is not RGBA unsigned byte data.
    case unsupportedTextureFormat
    /// Image encoding failed for the requested MIME type.
    case imageEncodingFailed(String)
    /// The generated archive exceeds the limits of the ZIP writer.
    case archiveTooLarge

    public var description: String {
        switch self {
        case .compressedTextureRequiresTextureUtils:
            "USDZExporter: setTextureUtils() must be called to process compressed textures."
        case .invalidDecompressedTexture:
            "USDZExporter: texture decompression did not return a readable texture."
        case .invalidImageData:
            "USDZExporter: No valid image data found. Unable to process texture."
        case .unsupportedTextureImage:
            "USDZExporter: Invalid image type. Use a CoreGraphics image, canvas, or raw pixel data."
        case .unsupportedTextureFormat:
            "USDZExporter: Data textures must use RGBAFormat with UnsignedByteType data."
        case .imageEncodingFailed(let message):
            "USDZExporter: \(message)"
        case .archiveTooLarge:
            "USDZExporter: The generated archive exceeds ZIP size limits."
        }
    }
}

/// Decompression hook used by `USDZExporter` for `CompressedTexture` inputs.
///
/// The renderer module is not available to exporters, so hosts that export
/// compressed textures supply their own decoder through this protocol and
/// assign it with `USDZExporter.setTextureUtils(_:)`.
@MainActor
public protocol USDZTextureUtils: AnyObject {
    /// Returns a readable texture for a compressed texture.
    func decompress(_ texture: CompressedTexture) throws -> Texture
}

/// An exporter for USDZ.
///
/// The exporter serializes a scene or object hierarchy into a USDA layer and
/// packages it with aligned PNG or JPEG textures in an uncompressed, 64-byte
/// aligned USDZ archive. Meshes, `UsdPreviewSurface` materials, cameras,
/// basic light prims, and `position`, `quaternion`, and `scale` animation
/// samples on transform ops are supported.
///
/// ```js
/// const exporter = new USDZExporter();
/// const arraybuffer = await exporter.parseAsync( scene );
/// ```
///
/// ```swift
/// let exporter = USDZExporter()
/// let data = try await exporter.parseAsync(scene)
/// ```
@MainActor
public final class USDZExporter {
    /// Anchoring settings for AR Quick Look.
    ///
    /// ```js
    /// const ar = {
    ///     anchoring: { type: 'plane' },
    ///     planeAnchoring: { alignment: 'horizontal' },
    /// };
    /// ```
    ///
    /// ```swift
    /// var ar = USDZExporter.AR()
    /// ar.anchoring.type = "plane"
    /// ar.planeAnchoring.alignment = "horizontal"
    /// ```
    @ThreeMemberwiseInit
    public struct AR: Sendable, Equatable {
        /// The anchoring type written to `preliminary:anchoring:type`.
        @ThreeMemberwiseInit
        public struct Anchoring: Sendable, Equatable {
            /// The anchoring type. The default is `"plane"`.
            @ThreeInit(default: "plane")
            public var type: String
        }

        /// The plane alignment written to `preliminary:planeAnchoring:alignment`.
        @ThreeMemberwiseInit
        public struct PlaneAnchoring: Sendable, Equatable {
            /// The plane alignment. The default is `"horizontal"`.
            @ThreeInit(default: "horizontal")
            public var alignment: String
        }

        /// The anchoring settings.
        public var anchoring: Anchoring = Anchoring()

        /// The plane anchoring settings.
        public var planeAnchoring: PlaneAnchoring = PlaneAnchoring()
    }

    /// Export options of `USDZExporter`.
    ///
    /// ```js
    /// const options = { maxTextureSize: 1024, includeAnchoringProperties: true };
    /// ```
    ///
    /// ```swift
    /// var options = USDZExporter.Options()
    /// options.maxTextureSize = 1024
    /// options.includeAnchoringProperties = true
    /// ```
    @ThreeMemberwiseInit
    public struct Options {
        /// Maximum texture width and height. The default is `1024`.
        @ThreeInit(default: 1024)
        public var maxTextureSize: CGFloat

        /// Whether to include AR anchoring properties on the scene node.
        @ThreeInit(default: true)
        public var includeAnchoringProperties: Bool

        /// Export only visible objects.
        @ThreeInit(default: true)
        public var onlyVisible: Bool

        /// AR anchoring settings used when `includeAnchoringProperties` is `true`.
        public var ar: AR = AR()

        /// Whether to adjust texture transforms for Quick Look quirks.
        @ThreeInit(default: false)
        public var quickLookCompatible: Bool

        /// Animation clips baked into transform op time samples.
        @ThreeInit(default: [])
        public var animations: [AnimationClip]

        /// Time codes per second used for animation samples. The default is `60`.
        @ThreeInit(default: 60)
        public var animationFrameRate: CGFloat
    }

    /// Texture utils used to decompress `CompressedTexture` inputs.
    public var textureUtils: (any USDZTextureUtils)?

    /// Creates a new USDZ exporter.
    public init() {}

    /// Sets the texture utils used to decompress compressed textures.
    ///
    /// ```js
    /// exporter.setTextureUtils( textureUtils );
    /// ```
    ///
    /// ```swift
    /// exporter.setTextureUtils(textureUtils)
    /// ```
    public func setTextureUtils(_ utils: (any USDZTextureUtils)?) {
        textureUtils = utils
    }

    /// Parses the given 3D object and generates the USDZ output.
    ///
    /// ```js
    /// const exporter = new USDZExporter();
    /// exporter.parse( scene, onDone, onError, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = USDZExporter()
    /// exporter.parse(
    ///     scene,
    ///     options: USDZExporter.Options(),
    ///     onDone: { data in print(data.count) },
    ///     onError: { error in print(error) }
    /// )
    /// ```
    public func parse(
        _ scene: Object3D,
        options: Options = Options(),
        onDone: @escaping (Data) -> Void,
        onError: ((Error) -> Void)? = nil,
    ) {
        do {
            onDone(try write(scene, options))
        } catch {
            onError?(error)
        }
    }

    /// Parses the given 3D object and generates the USDZ output.
    ///
    /// ```js
    /// const exporter = new USDZExporter();
    /// exporter.parse( scene, onDone, onError, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = USDZExporter()
    /// exporter.parse(scene, { data in print(data.count) }, { error in print(error) })
    /// ```
    public func parse(
        _ scene: Object3D,
        _ onDone: @escaping (Data) -> Void,
        _ onError: @escaping (Error) -> Void,
        _ options: Options = Options(),
    ) {
        parse(scene, options: options, onDone: onDone, onError: onError)
    }

    /// Asynchronously parses the given 3D object and returns the USDZ archive.
    ///
    /// ```js
    /// const exporter = new USDZExporter();
    /// const arraybuffer = await exporter.parseAsync( scene );
    /// ```
    ///
    /// ```swift
    /// let exporter = USDZExporter()
    /// let data = try await exporter.parseAsync(scene)
    /// ```
    public func parseAsync(_ scene: Object3D, _ options: Options = Options()) async throws -> Data {
        try write(scene, options)
    }

    /// Asynchronously parses the given 3D object and returns the USDZ archive.
    ///
    /// ```js
    /// const exporter = new USDZExporter();
    /// const arraybuffer = await exporter.parseAsync( scene, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = USDZExporter()
    /// let data = try await exporter.parseAsync(scene, options: USDZExporter.Options())
    /// ```
    public func parseAsync(scene: Object3D, options: Options = Options()) async throws -> Data {
        try write(scene, options)
    }

    private func write(_ scene: Object3D, _ options: Options) throws -> Data {
        try USDZWriter(options: options, textureUtils: textureUtils).write(scene)
    }
}

private let usdPrecision = 7
private let usdNumberLocale = Locale(identifier: "en_US_POSIX")

private func usdNumber(_ value: CGFloat) -> String {
    guard value.isFinite else { return "0" }
    if value == 0 { return "0" }
    if value == value.rounded(), abs(value) < 1e7 {
        return String(Int64(value))
    }
    var formatted = String(format: "%.\(usdPrecision)g", locale: usdNumberLocale, Double(value))
    if let e = formatted.firstIndex(of: "e") {
        let mantissa = formatted[..<e]
        var exponent = String(formatted[formatted.index(after: e)...])
        if exponent.hasPrefix("+") {
            exponent.removeFirst()
            let digits = exponent.drop(while: { $0 == "0" })
            exponent = digits.isEmpty ? "0" : String(digits)
            formatted = "\(mantissa)e+\(exponent)"
        } else if exponent.hasPrefix("-") {
            exponent.removeFirst()
            let digits = exponent.drop(while: { $0 == "0" })
            exponent = digits.isEmpty ? "0" : String(digits)
            formatted = "\(mantissa)e-\(exponent)"
        }
    }
    return formatted
}

private func usdFixed(_ value: CGFloat, _ digits: Int) -> String {
    String(format: "%.\(digits)f", locale: usdNumberLocale, Double(value))
}

private func usdMatrixNumber(_ value: CGFloat) -> String {
    exportNumber(value)
}

private func usdColor(_ color: Color) -> String {
    "(\(usdNumber(color.r)), \(usdNumber(color.g)), \(usdNumber(color.b)))"
}

private func usdColor4(_ color: Color, alpha: CGFloat) -> String {
    "(\(usdNumber(color.r)), \(usdNumber(color.g)), \(usdNumber(color.b)), \(usdNumber(alpha)))"
}

private func usdVector2(_ vector: Vector2) -> String {
    "(\(usdNumber(vector.x)), \(usdNumber(vector.y)))"
}

private func usdVector3(_ vector: Vector3) -> String {
    "(\(usdNumber(vector.x)), \(usdNumber(vector.y)), \(usdNumber(vector.z)))"
}

private enum USDMetadataValue {
    case scalar(String)
    case block([String])
}

private struct USDProperty {
    let property: String
    let metadata: [String]
}

private final class USDNode {
    let name: String
    let type: String
    private(set) var metadata: [(key: String, value: USDMetadataValue)] = []
    private(set) var properties: [USDProperty] = []
    private(set) var children: [USDNode] = []

    init(_ name: String, _ type: String = "") {
        self.name = name
        self.type = type
    }

    func addMetadata(_ key: String, _ value: String) {
        metadata.append((key, .scalar(value)))
    }

    func addMetadata(_ key: String, block lines: [String]) {
        metadata.append((key, .block(lines)))
    }

    func addProperty(_ property: String, metadata: [String] = []) {
        properties.append(USDProperty(property: property, metadata: metadata))
    }

    func addChild(_ child: USDNode) {
        children.append(child)
    }

    func render(indent: Int = 0) -> String {
        let pad = String(repeating: "\t", count: indent)
        var formattedMetadata: [String] = []
        for item in metadata {
            switch item.value {
            case .scalar(let value):
                formattedMetadata.append("\(item.key) = \(value)")
            case .block(let lines):
                var block = ["\(item.key) = {"]
                for line in lines {
                    block.append("\(pad)\t\t\(line)")
                }
                block.append("\(pad)\t}")
                formattedMetadata.append(block.joined(separator: "\n"))
            }
        }
        let meta: String
        if formattedMetadata.isEmpty {
            meta = ""
        } else {
            let lines = formattedMetadata.map { "\(pad)\t\($0)" }.joined(separator: "\n")
            meta = " (\n\(lines)\n\(pad))"
        }

        var bodyLines: [String] = []
        for item in properties {
            let property = item.property.replacingOccurrences(of: "\n", with: "\n\(pad)\t")
            var metadataSuffix = ""
            if !item.metadata.isEmpty {
                let lines = item.metadata.map { "\(pad)\t\t\($0)" }.joined(separator: "\n")
                metadataSuffix = " (\n\(lines)\n\(pad)\t)"
            }
            bodyLines.append("\(pad)\t\(property)\(metadataSuffix)")
        }
        let renderedChildren = children.map { $0.render(indent: indent + 1) }
        if !renderedChildren.isEmpty {
            if !bodyLines.isEmpty {
                bodyLines.append("")
            }
            for (index, child) in renderedChildren.enumerated() {
                bodyLines.append(child)
                if index < renderedChildren.count - 1 {
                    bodyLines.append("")
                }
            }
        }
        let body = bodyLines.joined(separator: "\n")
        let typePart = type.isEmpty ? "" : "\(type) "
        return "\(pad)def \(typePart)\"\(name)\"\(meta)\n\(pad){\n\(body)\n\(pad)}"
    }
}

private struct USDZAnimationTracks {
    var position: VectorKeyframeTrack?
    var quaternion: QuaternionKeyframeTrack?
    var scale: VectorKeyframeTrack?
}

private struct USDZTextureRecord {
    let key: String
    let texture: Texture
}

private struct USDZFile {
    let name: String
    var data: Data
}

@MainActor
private struct USDZMaterialState {
    let material: Material
    let color: Color
    let map: Texture?
    let roughness: CGFloat
    let metalness: CGFloat
    let roughnessMap: Texture?
    let metalnessMap: Texture?
    let normalMap: Texture?
    let normalScale: CGFloat
    let emissive: Color?
    let emissiveMap: Texture?
    let emissiveIntensity: CGFloat
    let aoMap: Texture?
    let aoMapIntensity: CGFloat
    let alphaMap: Texture?
    let clearcoat: CGFloat?
    let clearcoatMap: Texture?
    let clearcoatRoughness: CGFloat?
    let clearcoatRoughnessMap: Texture?
    let ior: CGFloat?

    init(_ material: Material) {
        self.material = material
        if let standard = material as? MeshStandardMaterial {
            color = standard.color
            map = standard.map
            roughness = standard.roughness
            metalness = standard.metalness
            roughnessMap = standard.roughnessMap
            metalnessMap = standard.metalnessMap
            normalMap = standard.normalMap
            normalScale = standard.normalScale.x
            emissive = standard.emissive
            emissiveMap = standard.emissiveMap
            emissiveIntensity = standard.emissiveIntensity
            aoMap = standard.aoMap
            aoMapIntensity = standard.aoMapIntensity
            alphaMap = standard.alphaMap
            if let physical = material as? MeshPhysicalMaterial {
                clearcoat = physical.clearcoat
                clearcoatMap = physical.clearcoatMap
                clearcoatRoughness = physical.clearcoatRoughness
                clearcoatRoughnessMap = physical.clearcoatRoughnessMap
                ior = physical.ior
            } else {
                clearcoat = nil
                clearcoatMap = nil
                clearcoatRoughness = nil
                clearcoatRoughnessMap = nil
                ior = nil
            }
        } else if let basic = material as? MeshBasicMaterial {
            color = basic.color
            map = basic.map
            roughness = 1
            metalness = 0
            roughnessMap = nil
            metalnessMap = nil
            normalMap = nil
            normalScale = 1
            emissive = nil
            emissiveMap = nil
            emissiveIntensity = 1
            aoMap = basic.aoMap
            aoMapIntensity = basic.aoMapIntensity
            alphaMap = basic.alphaMap
            clearcoat = nil
            clearcoatMap = nil
            clearcoatRoughness = nil
            clearcoatRoughnessMap = nil
            ior = nil
        } else if let lambert = material as? MeshLambertMaterial {
            color = lambert.color
            map = lambert.map
            roughness = 1
            metalness = 0
            roughnessMap = nil
            metalnessMap = nil
            normalMap = nil
            normalScale = 1
            emissive = lambert.emissive
            emissiveMap = lambert.emissiveMap
            emissiveIntensity = lambert.emissiveIntensity
            aoMap = nil
            aoMapIntensity = 1
            alphaMap = nil
            clearcoat = nil
            clearcoatMap = nil
            clearcoatRoughness = nil
            clearcoatRoughnessMap = nil
            ior = nil
        } else if let phong = material as? MeshPhongMaterial {
            color = phong.color
            map = phong.map
            roughness = 1
            metalness = 0
            roughnessMap = nil
            metalnessMap = nil
            normalMap = nil
            normalScale = 1
            emissive = phong.emissive
            emissiveMap = phong.emissiveMap
            emissiveIntensity = phong.emissiveIntensity
            aoMap = phong.aoMap
            aoMapIntensity = phong.aoMapIntensity
            alphaMap = phong.alphaMap
            clearcoat = nil
            clearcoatMap = nil
            clearcoatRoughness = nil
            clearcoatRoughnessMap = nil
            ior = nil
        } else if let toon = material as? MeshToonMaterial {
            color = toon.color
            map = toon.map
            roughness = 1
            metalness = 0
            roughnessMap = nil
            metalnessMap = nil
            normalMap = nil
            normalScale = 1
            emissive = nil
            emissiveMap = nil
            emissiveIntensity = 1
            aoMap = toon.aoMap
            aoMapIntensity = toon.aoMapIntensity
            alphaMap = toon.alphaMap
            clearcoat = nil
            clearcoatMap = nil
            clearcoatRoughness = nil
            clearcoatRoughnessMap = nil
            ior = nil
        } else if let matcap = material as? MeshMatcapMaterial {
            color = matcap.color
            map = matcap.map
            roughness = 1
            metalness = 0
            roughnessMap = nil
            metalnessMap = nil
            normalMap = nil
            normalScale = 1
            emissive = nil
            emissiveMap = nil
            emissiveIntensity = 1
            aoMap = nil
            aoMapIntensity = 1
            alphaMap = nil
            clearcoat = nil
            clearcoatMap = nil
            clearcoatRoughness = nil
            clearcoatRoughnessMap = nil
            ior = nil
        } else if let points = material as? PointsMaterial {
            color = points.color
            map = points.map
            roughness = 1
            metalness = 0
            roughnessMap = nil
            metalnessMap = nil
            normalMap = nil
            normalScale = 1
            emissive = nil
            emissiveMap = nil
            emissiveIntensity = 1
            aoMap = nil
            aoMapIntensity = 1
            alphaMap = points.alphaMap
            clearcoat = nil
            clearcoatMap = nil
            clearcoatRoughness = nil
            clearcoatRoughnessMap = nil
            ior = nil
        } else if let line = material as? LineBasicMaterial {
            color = line.color
            map = nil
            roughness = 1
            metalness = 0
            roughnessMap = nil
            metalnessMap = nil
            normalMap = nil
            normalScale = 1
            emissive = nil
            emissiveMap = nil
            emissiveIntensity = 1
            aoMap = nil
            aoMapIntensity = 1
            alphaMap = nil
            clearcoat = nil
            clearcoatMap = nil
            clearcoatRoughness = nil
            clearcoatRoughnessMap = nil
            ior = nil
        } else if let sprite = material as? SpriteMaterial {
            color = sprite.color
            map = sprite.map
            roughness = 1
            metalness = 0
            roughnessMap = nil
            metalnessMap = nil
            normalMap = nil
            normalScale = 1
            emissive = nil
            emissiveMap = nil
            emissiveIntensity = 1
            aoMap = nil
            aoMapIntensity = 1
            alphaMap = nil
            clearcoat = nil
            clearcoatMap = nil
            clearcoatRoughness = nil
            clearcoatRoughnessMap = nil
            ior = nil
        } else {
            color = Color(1, 1, 1)
            map = nil
            roughness = 1
            metalness = 0
            roughnessMap = nil
            metalnessMap = nil
            normalMap = nil
            normalScale = 1
            emissive = nil
            emissiveMap = nil
            emissiveIntensity = 1
            aoMap = nil
            aoMapIntensity = 1
            alphaMap = nil
            clearcoat = nil
            clearcoatMap = nil
            clearcoatRoughness = nil
            clearcoatRoughnessMap = nil
            ior = nil
        }
    }
}

@MainActor
private final class USDZWriter {
    let options: USDZExporter.Options
    let textureUtils: (any USDZTextureUtils)?

    private var files: [USDZFile] = []
    private var fileNames: Set<String> = []
    private var usedNames: Set<String> = []
    private var materialOrder: [Material] = []
    private var textureOrder: [USDZTextureRecord] = []
    private var textureIndices: [String: Int] = [:]
    private var animationTracks: [ObjectIdentifier: USDZAnimationTracks] = [:]
    private var materialLookup: [ObjectIdentifier: Bool] = [:]

    init(options: USDZExporter.Options, textureUtils: (any USDZTextureUtils)?) {
        self.options = options
        self.textureUtils = textureUtils
    }

    func write(_ scene: Object3D) throws -> Data {
        let modelFileName = "model.usda"
        files.append(USDZFile(name: modelFileName, data: Data()))
        fileNames.insert(modelFileName)

        animationTracks = buildAnimationTracks(scene)

        let root = USDNode("Root", "Xform")
        let scenesNode = USDNode("Scenes", "Scope")
        scenesNode.addMetadata("kind", "\"sceneLibrary\"")
        root.addChild(scenesNode)

        let sceneName = "Scene"
        let sceneNode = USDNode(sceneName, "Xform")
        sceneNode.addMetadata(
            "customData",
            block: [
                "bool preliminary_collidesWithEnvironment = 0",
                "string sceneName = \"\(sceneName)\"",
            ],
        )
        sceneNode.addMetadata("sceneName", "\"\(sceneName)\"")
        if options.includeAnchoringProperties {
            sceneNode.addProperty(
                "token preliminary:anchoring:type = \"\(options.ar.anchoring.type)\""
            )
            sceneNode.addProperty(
                "token preliminary:planeAnchoring:alignment = \"\(options.ar.planeAnchoring.alignment)\""
            )
        }
        scenesNode.addChild(sceneNode)

        if let sceneObject = scene as? Scene {
            buildHierarchy(sceneObject, parent: sceneNode)
        } else {
            buildNode(scene, parent: sceneNode)
        }

        let materialsNode = USDNode("Materials")
        for material in materialOrder {
            materialsNode.addChild(buildMaterial(material))
        }

        let timeRange: (fps: CGFloat, endTimeCode: CGFloat)?
        if !animationTracks.isEmpty {
            var maxDuration: CGFloat = 0
            for clip in options.animations where clip.duration > maxDuration {
                maxDuration = clip.duration
            }
            timeRange = (options.animationFrameRate, maxDuration * options.animationFrameRate)
        } else {
            timeRange = nil
        }

        let usda =
            buildHeader(timeRange: timeRange)
            + "\n"
            + root.render()
            + "\n\n"
            + materialsNode.render()
        files[0].data = Data(usda.utf8)

        for record in textureOrder {
            let encoded = try encodeTexture(record.texture)
            let extensionName = encoded.isJPEG ? "jpg" : "png"
            files.append(
                USDZFile(
                    name: "textures/Texture_\(record.key).\(extensionName)",
                    data: encoded.data,
                )
            )
        }

        var writer = ZipWriter()
        do {
            for file in files {
                try writer.addEntry(file.name, file.data, alignment: 64)
            }
            return try writer.finalize()
        } catch let error as ZipWriteError {
            switch error {
            case .sizeOverflow, .tooManyEntries:
                throw USDZExportError.archiveTooLarge
            default:
                throw USDZExportError.archiveTooLarge
            }
        }
    }

    // MARK: - Header and hierarchy

    private func buildHeader(timeRange: (fps: CGFloat, endTimeCode: CGFloat)?) -> String {
        var timeMetadata = ""
        if let timeRange {
            timeMetadata = """
                \n\tstartTimeCode = 0
                \tendTimeCode = \(usdNumber(timeRange.endTimeCode))
                \ttimeCodesPerSecond = \(usdNumber(timeRange.fps))
                \tframesPerSecond = \(usdNumber(timeRange.fps))
                """
        }
        return """
            #usda 1.0
            (
            \tcustomLayerData = {
            \t\tstring creator = "Three.js USDZExporter"
            \t}
            \tdefaultPrim = "Root"
            \tmetersPerUnit = 1
            \tupAxis = "Y"\(timeMetadata)
            )
            """
    }

    private func buildAnimationTracks(_ scene: Object3D) -> [ObjectIdentifier: USDZAnimationTracks] {
        var tracksByObject: [ObjectIdentifier: USDZAnimationTracks] = [:]
        for clip in options.animations {
            for track in clip.tracks {
                guard let binding = try? PropertyBinding.parseTrackName(track.name) else { continue }
                guard let target = PropertyBinding.findNode(scene, binding.nodeName) else { continue }
                let key = ObjectIdentifier(target)
                var entry = tracksByObject[key] ?? USDZAnimationTracks()
                switch binding.propertyName {
                case "position":
                    if let vector = track as? VectorKeyframeTrack { entry.position = vector }
                case "quaternion":
                    if let quaternion = track as? QuaternionKeyframeTrack { entry.quaternion = quaternion }
                case "scale":
                    if let vector = track as? VectorKeyframeTrack { entry.scale = vector }
                default:
                    continue
                }
                tracksByObject[key] = entry
            }
        }
        return tracksByObject
    }

    private func getName(_ object: Object3D) -> String {
        var name = object.name.filter { character in
            character.isASCII && (character.isLetter || character.isNumber || character == "_")
        }
        if let first = name.first, first.isNumber {
            name = "_" + name
        }
        if name.isEmpty {
            name = object is Camera ? "Camera" : "Object"
        }
        if usedNames.contains(name) {
            name = "\(name)_\(object.id)"
        }
        usedNames.insert(name)
        return name
    }

    private func buildHierarchy(_ object: Object3D, parent: USDNode) {
        for child in object.children {
            buildNode(child, parent: parent)
        }
    }

    private func buildNode(_ object: Object3D, parent: USDNode) {
        if !object.visible && options.onlyVisible { return }

        let childNode: USDNode
        if let mesh = object as? Mesh {
            let geometry = mesh.geometry
            let isMultiMaterial = mesh.materialArray != nil
            let meshMaterials = mesh.materialArray ?? [mesh.material]
            for material in meshMaterials {
                registerMaterial(material)
            }
            let resolvedMaterials = meshMaterials
            if !isMultiMaterial {
                let geometryFileName = "geometries/Geometry_\(geometry.id).usda"
                if !fileNames.contains(geometryFileName) {
                    let meshObject = buildMeshObject(geometry)
                    fileNames.insert(geometryFileName)
                    files.append(
                        USDZFile(
                            name: geometryFileName,
                            data: Data((buildHeader(timeRange: nil) + "\n" + meshObject.render()).utf8),
                        )
                    )
                }
            }
            childNode = buildMesh(mesh, geometry: geometry, materials: resolvedMaterials)
        } else if let camera = object as? Camera {
            childNode = buildCamera(camera)
        } else if let light = object as? Light, let lightNode = buildLight(object, light: light) {
            childNode = lightNode
        } else {
            childNode = buildXform(object)
        }

        parent.addChild(childNode)
        buildHierarchy(object, parent: childNode)
    }

    private func registerMaterial(_ material: Material) {
        let key = ObjectIdentifier(material)
        guard materialLookup[key] == nil else { return }
        materialLookup[key] = true
        materialOrder.append(material)
    }

    private func addTransformProperties(_ node: USDNode, _ object: Object3D) {
        let tracks = animationTracks[ObjectIdentifier(object)]
        if object.pivot == nil && tracks == nil {
            if object.matrixAutoUpdate {
                object.updateMatrix()
            }
            node.addProperty("matrix4d xformOp:transform = \(buildMatrix(object.matrix))")
            node.addProperty("uniform token[] xformOpOrder = [\"xformOp:transform\"]")
            return
        }

        let fps = options.animationFrameRate
        let position = object.position
        let quaternion = object.quaternion
        let scale = object.scale

        if let track = tracks?.position {
            node.addProperty(buildVector3TimeSamples("xformOp:translate", track: track, fps: fps))
        } else {
            node.addProperty("float3 xformOp:translate = \(usdVector3(position))")
        }

        if let pivot = object.pivot {
            node.addProperty("float3 xformOp:translate:pivot = \(usdVector3(pivot))")
        }

        if let track = tracks?.quaternion {
            node.addProperty(buildQuaternionTimeSamples(track, fps: fps))
        } else {
            node.addProperty(
                "quatf xformOp:orient = (\(usdNumber(quaternion.w)), \(usdNumber(quaternion.x)), \(usdNumber(quaternion.y)), \(usdNumber(quaternion.z)))"
            )
        }

        if let track = tracks?.scale {
            node.addProperty(buildVector3TimeSamples("xformOp:scale", track: track, fps: fps))
        } else {
            node.addProperty("float3 xformOp:scale = \(usdVector3(scale))")
        }

        if object.pivot != nil {
            node.addProperty(
                "uniform token[] xformOpOrder = [\"xformOp:translate\", \"xformOp:translate:pivot\", \"xformOp:orient\", \"xformOp:scale\", \"!invert!xformOp:translate:pivot\"]"
            )
        } else {
            node.addProperty(
                "uniform token[] xformOpOrder = [\"xformOp:translate\", \"xformOp:orient\", \"xformOp:scale\"]"
            )
        }
    }

    private func buildXform(_ object: Object3D) -> USDNode {
        let node = USDNode(getName(object), "Xform")
        addTransformProperties(node, object)
        return node
    }

    private func buildVector3TimeSamples(_ opName: String, track: VectorKeyframeTrack, fps: CGFloat) -> String {
        var samples: [String] = []
        let times = track.times
        let values = track.values
        samples.reserveCapacity(times.count)
        for index in 0..<times.count {
            let offset = index * 3
            guard offset + 2 < values.count else { break }
            samples.append(
                "\(usdNumber(times[index] * fps)): (\(usdNumber(values[offset])), \(usdNumber(values[offset + 1])), \(usdNumber(values[offset + 2])))"
            )
        }
        return "float3 \(opName).timeSamples = {\n\t\(samples.joined(separator: ",\n\t")),\n}"
    }

    private func buildQuaternionTimeSamples(_ track: QuaternionKeyframeTrack, fps: CGFloat) -> String {
        var samples: [String] = []
        let times = track.times
        let values = track.values
        samples.reserveCapacity(times.count)
        for index in 0..<times.count {
            let offset = index * 4
            guard offset + 3 < values.count else { break }
            samples.append(
                "\(usdNumber(times[index] * fps)): (\(usdNumber(values[offset + 3])), \(usdNumber(values[offset])), \(usdNumber(values[offset + 1])), \(usdNumber(values[offset + 2])))"
            )
        }
        return "quatf xformOp:orient.timeSamples = {\n\t\(samples.joined(separator: ",\n\t")),\n}"
    }

    private func buildMatrix(_ matrix: Matrix4) -> String {
        let array = matrix.elements
        func row(_ offset: Int) -> String {
            "(\(usdMatrixNumber(array[offset])), \(usdMatrixNumber(array[offset + 1])), \(usdMatrixNumber(array[offset + 2])), \(usdMatrixNumber(array[offset + 3])))"
        }
        return "( \(row(0)), \(row(4)), \(row(8)), \(row(12)) )"
    }

    // MARK: - Mesh

    private func buildMesh(_ object: Mesh, geometry: BufferGeometry, materials: [Material]) -> USDNode {
        let node = buildXform(object)
        if materials.count == 1 {
            node.addMetadata(
                "prepend references",
                "@./geometries/Geometry_\(geometry.id).usda@</Geometry>",
            )
            node.addMetadata("prepend apiSchemas", "[\"MaterialBindingAPI\"]")
            node.addProperty("rel material:binding = </Materials/Material_\(materials[0].id)>")
        } else {
            node.addChild(buildMeshNode(geometry, materials: materials))
        }
        return node
    }

    private func buildMeshObject(_ geometry: BufferGeometry) -> USDNode {
        let node = USDNode("Geometry")
        node.addChild(buildMeshNode(geometry))
        return node
    }

    private func buildMeshNode(_ geometry: BufferGeometry, materials: [Material]? = nil) -> USDNode {
        let node = USDNode("Geometry", "Mesh")
        let attributes = geometry.attributes
        let position = attributes["position"]
        let count = position?.count ?? 0

        node.addProperty("int[] faceVertexCounts = [\(buildMeshVertexCount(geometry))]")
        node.addProperty("int[] faceVertexIndices = [\(buildMeshVertexIndices(geometry))]")
        node.addProperty(
            "normal3f[] normals = [\(buildVector3Array(attributes["normal"], count: count))]",
            metadata: ["interpolation = \"vertex\""],
        )
        node.addProperty("point3f[] points = [\(buildVector3Array(position, count: count))]")

        let uvNames: [(String, String)] = [("uv", ""), ("uv1", "1"), ("uv2", "2"), ("uv3", "3")]
        for (attributeName, suffix) in uvNames {
            if let attribute = attributes[attributeName] {
                node.addProperty(
                    "texCoord2f[] primvars:st\(suffix) = [\(buildVector2Array(attribute))]",
                    metadata: ["interpolation = \"vertex\""],
                )
            }
        }

        if let color = attributes["color"] {
            node.addProperty(
                "color3f[] primvars:displayColor = [\(buildVector3Array(color, count: count))]",
                metadata: ["interpolation = \"vertex\""],
            )
        }

        node.addProperty("uniform token subdivisionScheme = \"none\"")

        if let materials {
            let indexCount = geometry.getIndex()?.count ?? count
            let totalFaces = indexCount / 3
            for (index, group) in geometry.groups.enumerated() {
                let materialIndex = group.materialIndex
                guard materialIndex >= 0, materialIndex < materials.count else { continue }
                let material = materials[materialIndex]
                let startFace = group.start / 3
                let endFace = min(startFace + group.count / 3, totalFaces)
                guard startFace < endFace else { continue }
                let indices = (startFace..<endFace).map(String.init).joined(separator: ", ")
                let subset = USDNode("subset_\(index)", "GeomSubset")
                subset.addMetadata("prepend apiSchemas", "[\"MaterialBindingAPI\"]")
                subset.addProperty("uniform token elementType = \"face\"")
                subset.addProperty("uniform token familyName = \"materialBind\"")
                subset.addProperty("int[] indices = [\(indices)]")
                subset.addProperty("rel material:binding = </Materials/Material_\(material.id)>")
                node.addChild(subset)
            }
        }
        return node
    }

    private func buildMeshVertexCount(_ geometry: BufferGeometry) -> String {
        let count = geometry.getIndex()?.count ?? geometry.attributes["position"]?.count ?? 0
        let faceCount = count / 3
        guard faceCount > 0 else { return "" }
        return Array(repeating: "3", count: faceCount).joined(separator: ", ")
    }

    private func buildMeshVertexIndices(_ geometry: BufferGeometry) -> String {
        if let index = geometry.getIndex() {
            var values: [String] = []
            values.reserveCapacity(index.count)
            for item in 0..<index.count {
                values.append(exportNumber(index.getX(item)))
            }
            return values.joined(separator: ", ")
        }
        let count = geometry.attributes["position"]?.count ?? 0
        return (0..<count).map(String.init).joined(separator: ", ")
    }

    private func buildVector3Array(_ attribute: (any GeometryAttribute)?, count: Int) -> String {
        guard let attribute else {
            return Array(repeating: "(0, 0, 0)", count: count).joined(separator: ", ")
        }
        var values: [String] = []
        values.reserveCapacity(attribute.count)
        for index in 0..<attribute.count {
            let x = attribute.getX(index)
            let y = attribute.getY(index)
            let z = attribute.getZ(index)
            values.append("(\(usdNumber(x)), \(usdNumber(y)), \(usdNumber(z)))")
        }
        return values.joined(separator: ", ")
    }

    private func buildVector2Array(_ attribute: any GeometryAttribute) -> String {
        var values: [String] = []
        values.reserveCapacity(attribute.count)
        for index in 0..<attribute.count {
            let x = attribute.getX(index)
            let y = attribute.getY(index)
            values.append("(\(usdNumber(x)), \(usdNumber(1 - y)))")
        }
        return values.joined(separator: ", ")
    }

    // MARK: - Camera and lights

    private func buildCamera(_ camera: Camera) -> USDNode {
        let node = USDNode(getName(camera), "Camera")
        addTransformProperties(node, camera)

        let projection: String
        let near: CGFloat
        let far: CGFloat
        let horizontalAperture: CGFloat
        let verticalAperture: CGFloat
        let focalLength: CGFloat?
        let focusDistance: CGFloat?

        if let orthographic = camera as? OrthographicCamera {
            projection = "orthographic"
            near = orthographic.near
            far = orthographic.far
            horizontalAperture = (abs(orthographic.left) + abs(orthographic.right)) * 10
            verticalAperture = (abs(orthographic.top) + abs(orthographic.bottom)) * 10
            focalLength = nil
            focusDistance = nil
        } else if let perspective = camera as? PerspectiveCamera {
            projection = "perspective"
            near = perspective.near
            far = perspective.far
            horizontalAperture = perspective.getFilmWidth()
            verticalAperture = perspective.getFilmHeight()
            focalLength = perspective.getFocalLength()
            focusDistance = perspective.focus
        } else {
            projection = "perspective"
            near = 0.1
            far = 2000
            horizontalAperture = 35
            verticalAperture = 35
            focalLength = 50
            focusDistance = 10
        }

        node.addProperty("token projection = \"\(projection)\"")
        node.addProperty("float2 clippingRange = (\(usdNumber(near)), \(usdNumber(far)))")
        node.addProperty("float horizontalAperture = \(usdNumber(horizontalAperture))")
        node.addProperty("float verticalAperture = \(usdNumber(verticalAperture))")
        if projection == "perspective", let focalLength, let focusDistance {
            node.addProperty("float focalLength = \(usdNumber(focalLength))")
            node.addProperty("float focusDistance = \(usdNumber(focusDistance))")
        }
        return node
    }

    private func buildLight(_ object: Object3D, light: Light) -> USDNode? {
        let type: String
        var extra: [String] = []
        if let spot = light as? SpotLight {
            type = "SphereLight"
            extra.append("float inputs:shaping:cone:angle = \(usdNumber(spot.angle * MathUtils.RAD2DEG))")
            extra.append("float inputs:shaping:cone:softness = \(usdNumber(spot.penumbra))")
        } else if light is PointLight {
            type = "SphereLight"
        } else if light is DirectionalLight {
            type = "DistantLight"
        } else if let rect = light as? RectAreaLight {
            type = "RectLight"
            extra.append("float inputs:width = \(usdNumber(rect.width))")
            extra.append("float inputs:height = \(usdNumber(rect.height))")
        } else {
            return nil
        }

        let node = USDNode(getName(object), type)
        addTransformProperties(node, object)
        node.addProperty("float inputs:intensity = \(usdNumber(light.intensity))")
        node.addProperty("color3f inputs:color = \(usdColor(light.color))")
        for property in extra {
            node.addProperty(property)
        }
        return node
    }

    // MARK: - Materials

    private func registerTexture(_ texture: Texture, key: String) {
        if textureIndices[key] == nil {
            textureIndices[key] = textureOrder.count
            textureOrder.append(USDZTextureRecord(key: key, texture: texture))
        } else {
            textureOrder[textureIndices[key]!] = USDZTextureRecord(key: key, texture: texture)
        }
    }

    private func textureKey(_ texture: Texture) -> String {
        "\(texture.source.id)_\(texture.flipY ? "true" : "false")"
    }

    private func textureExtension(_ texture: Texture) -> String {
        (texture.userData["mimeType"] as? String) == "image/jpeg" ? "jpg" : "png"
    }

    private func textureWrapping(_ wrapping: TextureWrapping) -> String {
        switch wrapping {
        case .repeatMode: "repeat"
        case .clampToEdge: "clamp"
        case .mirroredRepeat: "mirror"
        }
    }

    private func buildMaterial(_ material: Material) -> USDNode {
        let state = USDZMaterialState(material)
        let materialNode = USDNode("Material_\(material.id)", "Material")

        func textureNodes(_ texture: Texture, mapType: String, color: Color?) -> [USDNode] {
            let key = textureKey(texture)
            registerTexture(texture, key: key)
            let uv = texture.channel > 0 ? "st\(texture.channel)" : "st"

            let repeatValue = texture.repeat
            var offset = texture.offset
            let rotation = texture.rotation
            let xRotationOffset = sin(rotation)
            let yRotationOffset = cos(rotation)
            offset.y = 1 - offset.y - repeatValue.y
            if options.quickLookCompatible {
                offset.x /= repeatValue.x
                offset.y /= repeatValue.y
                offset.x += xRotationOffset / repeatValue.x
                offset.y += yRotationOffset - 1
            } else {
                offset.x += xRotationOffset * repeatValue.x
                offset.y += (1 - yRotationOffset) * repeatValue.y
            }

            let primvarReader = USDNode("PrimvarReader_\(mapType)", "Shader")
            primvarReader.addProperty("uniform token info:id = \"UsdPrimvarReader_float2\"")
            primvarReader.addProperty("float2 inputs:fallback = (0.0, 0.0)")
            primvarReader.addProperty("string inputs:varname = \"\(uv)\"")
            primvarReader.addProperty("float2 outputs:result")

            let transform = USDNode("Transform2d_\(mapType)", "Shader")
            transform.addProperty("uniform token info:id = \"UsdTransform2d\"")
            transform.addProperty(
                "float2 inputs:in.connect = </Materials/Material_\(material.id)/PrimvarReader_\(mapType).outputs:result>"
            )
            transform.addProperty(
                "float inputs:rotation = \(usdFixed(rotation * MathUtils.RAD2DEG, usdPrecision))"
            )
            transform.addProperty("float2 inputs:scale = \(usdVector2(repeatValue))")
            transform.addProperty("float2 inputs:translation = \(usdVector2(offset))")
            transform.addProperty("float2 outputs:result")

            let textureNode = USDNode("Texture_\(texture.id)_\(mapType)", "Shader")
            textureNode.addProperty("uniform token info:id = \"UsdUVTexture\"")
            textureNode.addProperty(
                "asset inputs:file = @textures/Texture_\(key).\(textureExtension(texture))@"
            )
            textureNode.addProperty(
                "float2 inputs:st.connect = </Materials/Material_\(material.id)/Transform2d_\(mapType).outputs:result>"
            )
            if let color {
                let alpha = mapType == "diffuse" ? material.opacity : 1
                textureNode.addProperty("float4 inputs:scale = \(usdColor4(color, alpha: alpha))")
            }
            if mapType == "normal" {
                let scale = state.normalScale
                textureNode.addProperty(
                    "float4 inputs:scale = (\(usdNumber(2 * scale)), \(usdNumber(2 * scale)), 2, 1)"
                )
                textureNode.addProperty(
                    "float4 inputs:bias = (\(usdNumber(-scale)), \(usdNumber(-scale)), -1, 0)"
                )
            }
            textureNode.addProperty(
                "token inputs:sourceColorSpace = \"\(texture.colorSpace == NoColorSpace ? "raw" : "sRGB")\""
            )
            textureNode.addProperty("token inputs:wrapS = \"\(textureWrapping(texture.wrapS))\"")
            textureNode.addProperty("token inputs:wrapT = \"\(textureWrapping(texture.wrapT))\"")
            textureNode.addProperty("float outputs:r")
            textureNode.addProperty("float outputs:g")
            textureNode.addProperty("float outputs:b")
            textureNode.addProperty("float3 outputs:rgb")
            if material.transparent || material.alphaTest > 0 {
                textureNode.addProperty("float outputs:a")
            }
            return [primvarReader, transform, textureNode]
        }

        let previewSurface = USDNode("PreviewSurface", "Shader")
        previewSurface.addProperty("uniform token info:id = \"UsdPreviewSurface\"")

        var diffuseAlphaConnected = false
        if let map = state.map {
            previewSurface.addProperty(
                "color3f inputs:diffuseColor.connect = </Materials/Material_\(material.id)/Texture_\(map.id)_diffuse.outputs:rgb>"
            )
            if state.alphaMap == nil {
                if material.transparent {
                    previewSurface.addProperty(
                        "float inputs:opacity.connect = </Materials/Material_\(material.id)/Texture_\(map.id)_diffuse.outputs:a>"
                    )
                    diffuseAlphaConnected = true
                } else if material.alphaTest > 0 {
                    previewSurface.addProperty(
                        "float inputs:opacity.connect = </Materials/Material_\(material.id)/Texture_\(map.id)_diffuse.outputs:a>"
                    )
                    previewSurface.addProperty("float inputs:opacityThreshold = \(usdNumber(material.alphaTest))")
                    diffuseAlphaConnected = true
                }
            }
            for node in textureNodes(map, mapType: "diffuse", color: state.color) {
                materialNode.addChild(node)
            }
        } else {
            previewSurface.addProperty("color3f inputs:diffuseColor = \(usdColor(state.color))")
        }

        if let emissive = state.emissive {
            if let emissiveMap = state.emissiveMap {
                previewSurface.addProperty(
                    "color3f inputs:emissiveColor.connect = </Materials/Material_\(material.id)/Texture_\(emissiveMap.id)_emissive.outputs:rgb>"
                )
                let scaled = Color(
                    emissive.r * state.emissiveIntensity,
                    emissive.g * state.emissiveIntensity,
                    emissive.b * state.emissiveIntensity,
                )
                for node in textureNodes(emissiveMap, mapType: "emissive", color: scaled) {
                    materialNode.addChild(node)
                }
            } else if emissive.getHex() > 0 {
                previewSurface.addProperty("color3f inputs:emissiveColor = \(usdColor(emissive))")
            }
        }

        if let normalMap = state.normalMap {
            previewSurface.addProperty(
                "normal3f inputs:normal.connect = </Materials/Material_\(material.id)/Texture_\(normalMap.id)_normal.outputs:rgb>"
            )
            for node in textureNodes(normalMap, mapType: "normal", color: nil) {
                materialNode.addChild(node)
            }
        }

        if let aoMap = state.aoMap {
            previewSurface.addProperty(
                "float inputs:occlusion.connect = </Materials/Material_\(material.id)/Texture_\(aoMap.id)_occlusion.outputs:r>"
            )
            let intensity = state.aoMapIntensity
            let aoColor = Color(intensity, intensity, intensity)
            for node in textureNodes(aoMap, mapType: "occlusion", color: aoColor) {
                materialNode.addChild(node)
            }
        }

        if let roughnessMap = state.roughnessMap {
            previewSurface.addProperty(
                "float inputs:roughness.connect = </Materials/Material_\(material.id)/Texture_\(roughnessMap.id)_roughness.outputs:g>"
            )
            let roughnessColor = Color(state.roughness, state.roughness, state.roughness)
            for node in textureNodes(roughnessMap, mapType: "roughness", color: roughnessColor) {
                materialNode.addChild(node)
            }
        } else {
            previewSurface.addProperty("float inputs:roughness = \(usdNumber(state.roughness))")
        }

        if let metalnessMap = state.metalnessMap {
            previewSurface.addProperty(
                "float inputs:metallic.connect = </Materials/Material_\(material.id)/Texture_\(metalnessMap.id)_metallic.outputs:b>"
            )
            let metalnessColor = Color(state.metalness, state.metalness, state.metalness)
            for node in textureNodes(metalnessMap, mapType: "metallic", color: metalnessColor) {
                materialNode.addChild(node)
            }
        } else {
            previewSurface.addProperty("float inputs:metallic = \(usdNumber(state.metalness))")
        }

        if let alphaMap = state.alphaMap {
            previewSurface.addProperty(
                "float inputs:opacity.connect = </Materials/Material_\(material.id)/Texture_\(alphaMap.id)_opacity.outputs:r>"
            )
            previewSurface.addProperty("float inputs:opacityThreshold = 0.0001")
            for node in textureNodes(alphaMap, mapType: "opacity", color: nil) {
                materialNode.addChild(node)
            }
        } else if !diffuseAlphaConnected {
            previewSurface.addProperty("float inputs:opacity = \(usdNumber(material.opacity))")
        }

        if let clearcoat = state.clearcoat {
            if let clearcoatMap = state.clearcoatMap {
                previewSurface.addProperty(
                    "float inputs:clearcoat.connect = </Materials/Material_\(material.id)/Texture_\(clearcoatMap.id)_clearcoat.outputs:r>"
                )
                let clearcoatColor = Color(clearcoat, clearcoat, clearcoat)
                for node in textureNodes(clearcoatMap, mapType: "clearcoat", color: clearcoatColor) {
                    materialNode.addChild(node)
                }
            } else {
                previewSurface.addProperty("float inputs:clearcoat = \(usdNumber(clearcoat))")
            }
            let clearcoatRoughness = state.clearcoatRoughness ?? 0
            if let map = state.clearcoatRoughnessMap {
                previewSurface.addProperty(
                    "float inputs:clearcoatRoughness.connect = </Materials/Material_\(material.id)/Texture_\(map.id)_clearcoatRoughness.outputs:g>"
                )
                let color = Color(clearcoatRoughness, clearcoatRoughness, clearcoatRoughness)
                for node in textureNodes(map, mapType: "clearcoatRoughness", color: color) {
                    materialNode.addChild(node)
                }
            } else {
                previewSurface.addProperty("float inputs:clearcoatRoughness = \(usdNumber(clearcoatRoughness))")
            }
            previewSurface.addProperty("float inputs:ior = \(usdNumber(state.ior ?? 1.5))")
        }

        previewSurface.addProperty("int inputs:useSpecularWorkflow = 0")
        previewSurface.addProperty("token outputs:surface")
        materialNode.addChild(previewSurface)
        materialNode.addProperty(
            "token outputs:surface.connect = </Materials/Material_\(material.id)/PreviewSurface.outputs:surface>"
        )
        return materialNode
    }

    // MARK: - Textures

    private struct EncodedTexture {
        let data: Data
        let isJPEG: Bool
    }

    private func encodeTexture(_ inputTexture: Texture) throws -> EncodedTexture {
        var texture = inputTexture
        if let compressed = texture as? CompressedTexture {
            guard let textureUtils else {
                throw USDZExportError.compressedTextureRequiresTextureUtils
            }
            let decompressed = try textureUtils.decompress(compressed)
            guard decompressed.image != nil else {
                throw USDZExportError.invalidDecompressedTexture
            }
            texture = decompressed
        }
        guard let source = texture.image else {
            throw USDZExportError.invalidImageData
        }
        if let dataTexture = texture as? DataTexture {
            guard dataTexture.format == .rgba, dataTexture.type == .unsignedByte else {
                throw USDZExportError.unsupportedTextureFormat
            }
        }
        let image = try usdzCGImage(from: source)
        let width = cappedDimension(image.width, maxTextureSize: options.maxTextureSize)
        let height = cappedDimension(image.height, maxTextureSize: options.maxTextureSize)
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard
            let context = CGContext(
                data: nil,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
            )
        else {
            throw USDZExportError.imageEncodingFailed("Unable to create an image context.")
        }
        context.interpolationQuality = .high
        if texture.flipY {
            context.translateBy(x: 0, y: CGFloat(height))
            context.scaleBy(x: 1, y: -1)
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let resized = context.makeImage() else {
            throw USDZExportError.imageEncodingFailed("Unable to render texture image.")
        }

        let isJPEG = (texture.userData["mimeType"] as? String) == "image/jpeg"
        let typeIdentifier: CFString = isJPEG ? "public.jpeg" as CFString : "public.png" as CFString
        let output = NSMutableData()
        guard
            let destination = CGImageDestinationCreateWithData(
                output,
                typeIdentifier,
                1,
                nil,
            )
        else {
            throw USDZExportError.imageEncodingFailed(
                isJPEG ? "Unable to encode JPEG image." : "Unable to encode PNG image."
            )
        }
        if isJPEG {
            CGImageDestinationAddImage(
                destination,
                resized,
                [kCGImageDestinationLossyCompressionQuality: 0.92] as CFDictionary,
            )
        } else {
            CGImageDestinationAddImage(destination, resized, nil)
        }
        guard CGImageDestinationFinalize(destination) else {
            throw USDZExportError.imageEncodingFailed(
                isJPEG ? "Unable to encode JPEG image." : "Unable to encode PNG image."
            )
        }
        return EncodedTexture(data: output as Data, isJPEG: isJPEG)
    }
}

@MainActor
private func usdzCGImage(from source: ImageSource) throws -> CGImage {
    switch source {
    case .cgImage(let image):
        return image
    case .canvas(let canvas):
        guard let image = canvas.cgImage else {
            throw USDZExportError.invalidImageData
        }
        return image
    case .data(let data, let width, let height, let depth):
        guard depth <= 1 else {
            throw USDZExportError.unsupportedTextureFormat
        }
        guard width > 0, height > 0 else {
            throw USDZExportError.invalidImageData
        }
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        for index in 0..<min(bytes.count, data.count) {
            bytes[index] = data[data.startIndex + index]
        }
        return try usdzRGBAImage(bytes, width: width, height: height)
    case .typedArray(let array, let width, let height, let depth):
        guard depth <= 1 else {
            throw USDZExportError.unsupportedTextureFormat
        }
        guard let array, width > 0, height > 0 else {
            throw USDZExportError.invalidImageData
        }
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let isFloat = array.kind == .float32
        for index in 0..<min(bytes.count, array.length) {
            let value = array[index]
            if isFloat {
                bytes[index] = UInt8(clamping: Int((value * 255).rounded()))
            } else {
                bytes[index] = UInt8(clamping: Int(value.rounded()))
            }
        }
        return try usdzRGBAImage(bytes, width: width, height: height)
    case .images(let images):
        guard let first = images.first else {
            throw USDZExportError.invalidImageData
        }
        return try usdzCGImage(from: first)
    case .pixelBuffer, .dimensions, .video, .compressedCube:
        throw USDZExportError.unsupportedTextureImage
    }
}

private func usdzRGBAImage(_ bytes: [UInt8], width: Int, height: Int) throws -> CGImage {
    guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
        let provider = CGDataProvider(data: Data(bytes) as CFData),
        let image = CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent,
        )
    else {
        throw USDZExportError.imageEncodingFailed("Unable to create an image from pixel data.")
    }
    return image
}
