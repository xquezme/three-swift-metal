import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

private let usdVariantPathRegex = try? NSRegularExpression(
    pattern: #"^(.+?)/\{(\w+)=(\w+)\}/(.+)$"#
)

private let usdReferenceRegex = try? NSRegularExpression(
    pattern: #"@([^@]+)@(?:<([^>]+)>)?"#
)

private let usdVariantSegmentRegex = try? NSRegularExpression(
    pattern: #"^\{([^}=]+)=([^}]*)\}"#
)

private func flattenNumbers(_ value: USDAFieldValue, into result: inout [CGFloat]) {
    switch value {
    case .number(let number):
        result.append(CGFloat(number))
    case .string(let string):
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        if let number = Double(trimmed), number.isFinite {
            result.append(CGFloat(number))
        }
    case .bool(let flag):
        result.append(flag ? 1 : 0)
    case .array(let items):
        for item in items {
            flattenNumbers(item, into: &result)
        }
    case .undefined, .null, .object:
        break
    }
}

private func numbers(_ value: USDAFieldValue?) -> [CGFloat]? {
    guard let value, value.isDefined else { return nil }
    switch value {
    case .array(let items):
        var result: [CGFloat] = []
        for item in items {
            flattenNumbers(item, into: &result)
        }
        return result
    case .number(let number):
        return [CGFloat(number)]
    case .string(let string):
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let number = Double(trimmed), number.isFinite else { return nil }
        return [CGFloat(number)]
    case .bool(let flag):
        return [flag ? 1 : 0]
    case .undefined, .null, .object:
        return nil
    }
}

private func ints(_ value: USDAFieldValue?) -> [Int]? {
    guard let values = numbers(value) else { return nil }
    return values.map { Int($0.rounded(.towardZero)) }
}

private func arrayLength(_ value: USDAFieldValue?) -> Int {
    guard let value else { return 0 }
    switch value {
    case .array(let items):
        return items.count
    case .string(let string):
        return string.count
    default:
        return 0
    }
}

private func strings(_ value: USDAFieldValue?) -> [String]? {
    guard let value else { return nil }
    switch value {
    case .array(let items):
        var result: [String] = []
        for item in items {
            switch item {
            case .string(let string):
                result.append(string)
            case .number(let number):
                result.append(String(number))
            case .bool(let flag):
                result.append(flag ? "true" : "false")
            default:
                break
            }
        }
        return result
    case .string(let string):
        return [string]
    default:
        return nil
    }
}

private func jsNumber(_ value: USDAFieldValue?) -> Double? {
    guard let value, value.isDefined else { return nil }
    switch value {
    case .number(let number):
        return number
    case .bool(let flag):
        return flag ? 1 : 0
    case .string(let string):
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return 0 }
        if let number = Double(trimmed) { return number }
        return nil
    case .array(let items):
        if items.isEmpty { return 0 }
        if items.count == 1 { return jsNumber(items[0]) }
        return nil
    case .null:
        return 0
    case .undefined, .object:
        return nil
    }
}

private func finiteFloat(_ value: USDAFieldValue?) -> CGFloat? {
    guard let number = jsNumber(value), number.isFinite else { return nil }
    guard number >= Double(-CGFloat.greatestFiniteMagnitude),
        number <= Double(CGFloat.greatestFiniteMagnitude)
    else {
        return nil
    }
    return CGFloat(number)
}

private func anyFloatArray(_ value: Any?) -> [CGFloat]? {
    switch value {
    case let values as [CGFloat]:
        return values
    case let values as [Double]:
        return values.map { CGFloat($0) }
    case let values as [Int]:
        return values.map { CGFloat($0) }
    case let values as [Any]:
        var result: [CGFloat] = []
        for item in values {
            switch item {
            case let number as CGFloat:
                result.append(number)
            case let number as Double:
                result.append(CGFloat(number))
            case let number as Int:
                result.append(CGFloat(number))
            case let number as NSNumber:
                result.append(number.doubleValue)
            default:
                return nil
            }
        }
        return result
    default:
        return nil
    }
}

extension USDAFieldValue {
    fileprivate var isDefined: Bool {
        if case .undefined = self { return false }
        return true
    }
}

private struct USDGeomSubset {
    let name: String
    let indices: [Int]
    let materialPath: String?
}

private struct USDHoleMap {
    var parentToHoles: [Int: [Int]] = [:]
    var holeFaces: Set<Int> = []
}

private struct USDSkeletonData {
    let skeleton: Skeleton
    let joints: [String]
    let rootBones: [Bone]
    let animationPath: String?
    let path: String
}

private struct USDSkinnedMeshEntry {
    let mesh: SkinnedMesh
    let skeletonPath: String?
    let path: String
    let localJoints: [String]?
    let geomBindTransform: [CGFloat]?
}

/// Composes a scene graph from parsed USD data.
///
/// Handles reference and payload resolution, variant selection, transforms,
/// geometry, materials, textures, cameras, lights, skeletons, and animation.
///
/// ```js
/// const composer = new USDComposer( manager );
/// const group = composer.compose( parsedData );
/// ```
///
/// ```swift
/// let composer = USDComposer(manager)
/// let group = composer.compose(parsedData)
/// ```
@MainActor
public final class USDComposer {
    private static let cameraDefaults:
        (
            projection: String, clippingRange: [CGFloat], horizontalAperture: CGFloat, verticalAperture: CGFloat,
            horizontalApertureOffset: CGFloat, verticalApertureOffset: CGFloat, focalLength: CGFloat,
            focusDistance: CGFloat, fStop: CGFloat
        ) = (
            projection: "perspective",
            clippingRange: [1, 1_000_000],
            horizontalAperture: 20.955,
            verticalAperture: 15.2908,
            horizontalApertureOffset: 0,
            verticalApertureOffset: 0,
            focalLength: 50,
            focusDistance: 0,
            fStop: 0,
        )

    private static let epsilon = CGFloat(Double.ulpOfOne)

    /// The loading manager used for texture requests.
    public let manager: LoadingManager?

    /// The image loader used to load texture assets.
    public let imageLoader: ImageLoader

    /// Cached textures keyed by file path or connection cache key.
    public var textureCache: [String: Texture] = [:]

    /// Texture loading tasks started by composition.
    public private(set) var texturePromises: [Task<Void, Never>] = []

    /// Specs keyed by absolute prim or property path.
    public var specsByPath: [String: USDASpec] = [:]

    /// Referenced asset data keyed by path.
    public var assets: [String: Any] = [:]

    /// External variant selections keyed by variant set name.
    public var externalVariantSelections: [String: String] = [:]

    /// Base path used to resolve relative references.
    public var basePath: String = ""

    private var childrenByPath: [String: [(name: String, path: String)]] = [:]
    private var attributesByPrimPath: [String: [String: USDASpec]] = [:]
    private var materialsByRoot: [String: [String]] = [:]
    private var shadersByMaterialPath: [String: [String]] = [:]
    private var geomSubsetsByMeshPath: [String: [String]] = [:]

    private var fps: Double = 24
    private var skinnedMeshes: [USDSkinnedMeshEntry] = []
    private var skeletons: [String: USDSkeletonData] = [:]

    /// Creates a composer with an optional loading manager.
    public init(_ manager: LoadingManager? = nil) {
        self.manager = manager
        imageLoader = ImageLoader(manager)
    }

    /// Composes a scene graph from parsed USD data.
    ///
    /// - Parameters:
    ///   - parsedData: Specs produced by `USDAParser` or `USDCParser`.
    ///   - assets: Referenced parsed data or texture data keyed by path.
    ///   - variantSelections: External variant selections keyed by set name.
    ///   - basePath: Base path for relative references.
    /// - Returns: A group that contains the composed scene graph.
    public func compose(
        _ parsedData: USDAParsedData,
        _ assets: [String: Any] = [:],
        _ variantSelections: [String: String] = [:],
        _ basePath: String = "",
    ) -> Group {
        specsByPath = parsedData.specsByPath
        self.assets = assets
        externalVariantSelections = variantSelections
        self.basePath = basePath
        skinnedMeshes = []
        skeletons = [:]
        texturePromises = []

        buildIndexes()

        let rootSpec = specsByPath["/"]
        let rootFields = rootSpec?.fields ?? USDASpecFields()
        if let value = rootFields.timeCodesPerSecond, value != 0, value.isFinite {
            fps = value
        } else if let value = rootFields.framesPerSecond, value != 0, value.isFinite {
            fps = value
        } else {
            fps = 24
        }

        let group = Group()
        buildHierarchy(group, "/")

        bindSkeletons()

        if skeletons.count == 1, let skeleton = skeletons.values.first {
            group.userData["skeleton"] = skeleton.skeleton
        }

        group.animations = buildAnimations()

        if let metersPerUnit = rootFields.metersPerUnit, metersPerUnit != 1 {
            group.scale.setScalar(CGFloat(metersPerUnit))
        }

        if rootSpec != nil, rootFields.upAxis == "Z" {
            var rotation = group.rotation
            rotation.x = -CGFloat.pi / 2
            group.rotation = rotation
        }

        return group
    }

    /// Composes a scene graph using labeled arguments.
    public func compose(
        _ parsedData: USDAParsedData,
        assets: [String: Any],
        variantSelections: [String: String] = [:],
        basePath: String = "",
    ) -> Group {
        compose(parsedData, assets, variantSelections, basePath)
    }

    /// Applies USD transform operations to an object.
    ///
    /// - Parameters:
    ///   - object: The object to transform.
    ///   - fields: The prim fields that contain the transform op order.
    ///   - attrs: The resolved attribute values that contain transform ops.
    public func applyTransform(
        _ object: Object3D,
        _ fields: USDASpecFields,
        _ attrs: [String: USDAFieldValue] = [:],
    ) {
        let ordered = fields.xformOpOrder ?? []

        if !ordered.isEmpty {
            var matrix = Matrix4()
            var tempMatrix = Matrix4()
            var scaleValues: [CGFloat]?

            for rawOp in ordered {
                let isInverse = rawOp.hasPrefix("!invert!")
                let opName = isInverse ? String(rawOp.dropFirst(8)) : rawOp

                switch opName {
                case "xformOp:transform":
                    guard let m = numbers(attrs["xformOp:transform"]), m.count == 16 else {
                        continue
                    }
                    tempMatrix.set(
                        m[0],
                        m[4],
                        m[8],
                        m[12],
                        m[1],
                        m[5],
                        m[9],
                        m[13],
                        m[2],
                        m[6],
                        m[10],
                        m[14],
                        m[3],
                        m[7],
                        m[11],
                        m[15],
                    )
                case "xformOp:translate":
                    guard let t = numbers(attrs["xformOp:translate"]), t.count >= 3 else {
                        continue
                    }
                    tempMatrix.makeTranslation(t[0], t[1], t[2])
                case "xformOp:translate:pivot":
                    guard let t = numbers(attrs["xformOp:translate:pivot"]), t.count >= 3 else {
                        continue
                    }
                    tempMatrix.makeTranslation(t[0], t[1], t[2])
                case "xformOp:scale":
                    guard let value = attrs["xformOp:scale"], value.isDefined else { continue }
                    if case .array = value {
                        guard let s = numbers(value), s.count >= 3 else { continue }
                        tempMatrix.makeScale(s[0], s[1], s[2])
                        scaleValues = [s[0], s[1], s[2]]
                    } else if let s = finiteFloat(value) {
                        tempMatrix.makeScale(s, s, s)
                        scaleValues = [s, s, s]
                    } else {
                        continue
                    }
                case "xformOp:rotateXYZ":
                    guard let r = numbers(attrs["xformOp:rotateXYZ"]), r.count >= 3 else {
                        continue
                    }
                    let euler = Euler(
                        r[0] * CGFloat.pi / 180,
                        r[1] * CGFloat.pi / 180,
                        r[2] * CGFloat.pi / 180,
                        .zyx,
                    )
                    tempMatrix.makeRotationFromEuler(euler)
                case "xformOp:rotateX":
                    guard let r = finiteFloat(attrs["xformOp:rotateX"]) else { continue }
                    tempMatrix.makeRotationX(r * CGFloat.pi / 180)
                case "xformOp:rotateY":
                    guard let r = finiteFloat(attrs["xformOp:rotateY"]) else { continue }
                    tempMatrix.makeRotationY(r * CGFloat.pi / 180)
                case "xformOp:rotateZ":
                    guard let r = finiteFloat(attrs["xformOp:rotateZ"]) else { continue }
                    tempMatrix.makeRotationZ(r * CGFloat.pi / 180)
                case "xformOp:orient":
                    guard let q = numbers(attrs["xformOp:orient"]), q.count == 4 else { continue }
                    let quat = Quaternion(q[0], q[1], q[2], q[3])
                    tempMatrix.makeRotationFromQuaternion(quat)
                default:
                    continue
                }

                if isInverse {
                    tempMatrix.invert()
                }
                matrix.multiply(tempMatrix)
            }

            object.matrix = matrix
            var position = Vector3()
            var quaternion = Quaternion()
            var scale = Vector3(1, 1, 1)
            var decomposed = matrix
            decomposed.decompose(&position, &quaternion, &scale)
            object.position = position
            object.quaternion = quaternion
            object.scale = scale

            if let scaleValues {
                let negX = scaleValues[0] < 0
                let negY = scaleValues[1] < 0
                let negZ = scaleValues[2] < 0
                let negCount = (negX ? 1 : 0) + (negY ? 1 : 0) + (negZ ? 1 : 0)

                if negCount == 3 {
                    object.scale.set(scaleValues[0], scaleValues[1], scaleValues[2])
                    var adjusted = object.quaternion
                    adjusted.set(
                        adjusted.x,
                        -adjusted.y,
                        adjusted.z,
                        -adjusted.w,
                    )
                    object.quaternion = adjusted
                }
            }

            return
        }

        if let t = numbers(attrs["xformOp:translate"]), t.count >= 3 {
            object.position.set(t[0], t[1], t[2])
        }

        if let p = numbers(attrs["xformOp:translate:pivot"]), p.count >= 3 {
            object.pivot = Vector3(p[0], p[1], p[2])
        }

        if let value = attrs["xformOp:scale"], value.isDefined {
            if case .array = value {
                if let s = numbers(value), s.count >= 3 {
                    object.scale.set(s[0], s[1], s[2])
                }
            } else if let s = finiteFloat(value) {
                object.scale.set(s, s, s)
            }
        }

        if let r = numbers(attrs["xformOp:rotateXYZ"]), r.count >= 3 {
            var rotation = object.rotation
            rotation.set(
                r[0] * CGFloat.pi / 180,
                r[1] * CGFloat.pi / 180,
                r[2] * CGFloat.pi / 180,
            )
            object.rotation = rotation
        }

        if let q = numbers(attrs["xformOp:orient"]), q.count == 4 {
            var quaternion = object.quaternion
            quaternion.set(q[0], q[1], q[2], q[3])
            object.quaternion = quaternion
        }
    }

    /// Applies USD transform operations using labeled arguments.
    public func applyTransform(
        _ object: Object3D,
        fields: USDASpecFields,
        attrs: [String: USDAFieldValue] = [:],
    ) {
        applyTransform(object, fields, attrs)
    }

    // MARK: - Indexing

    private func buildIndexes() {
        childrenByPath = [:]
        attributesByPrimPath = [:]
        materialsByRoot = [:]
        shadersByMaterialPath = [:]
        geomSubsetsByMeshPath = [:]

        for path in specsByPath.keys.sorted() {
            guard let spec = specsByPath[path] else { continue }

            if spec.specType == .prim {
                if let slash = path.lastIndex(of: "/") {
                    let offset = path.distance(from: path.startIndex, to: slash)
                    if offset > 0 {
                        let parentPath = String(path[..<slash])
                        let childName = String(path[path.index(after: slash)...])
                        childrenByPath[parentPath, default: []].append((name: childName, path: path))
                    } else if offset == 0, path.count > 1 {
                        let childName = String(path.dropFirst())
                        childrenByPath["/", default: []].append((name: childName, path: path))
                    }
                }

                let typeName = spec.fields.typeName

                if typeName == "Material" {
                    let parts = path.components(separatedBy: "/")
                    let rootPath = parts.count > 1 ? "/" + parts[1] : "/"
                    materialsByRoot[rootPath, default: []].append(path)
                }

                if typeName == "Shader", let slash = path.lastIndex(of: "/") {
                    let slashOffset = path.distance(from: path.startIndex, to: slash)
                    if slashOffset > 0 {
                        var ancestorPath = String(path[..<slash])
                        while !ancestorPath.isEmpty {
                            if let ancestorSpec = specsByPath[ancestorPath],
                                ancestorSpec.specType == .prim,
                                ancestorSpec.fields.typeName == "Material"
                            {
                                shadersByMaterialPath[ancestorPath, default: []].append(path)
                                break
                            }
                            guard let ancestorSlash = ancestorPath.lastIndex(of: "/") else {
                                break
                            }
                            let offset = ancestorPath.distance(
                                from: ancestorPath.startIndex,
                                to: ancestorSlash,
                            )
                            if offset <= 0 { break }
                            ancestorPath = String(ancestorPath[..<ancestorSlash])
                        }
                    }
                }

                if typeName == "GeomSubset", let slash = path.lastIndex(of: "/") {
                    let slashOffset = path.distance(from: path.startIndex, to: slash)
                    if slashOffset > 0 {
                        let meshPath = String(path[..<slash])
                        geomSubsetsByMeshPath[meshPath, default: []].append(path)
                    }
                }
            } else if spec.specType == .attribute || spec.specType == .relationship {
                guard let dot = path.lastIndex(of: ".") else { continue }
                let dotOffset = path.distance(from: path.startIndex, to: dot)
                if dotOffset > 0 {
                    let primPath = String(path[..<dot])
                    let attrName = String(path[path.index(after: dot)...])
                    attributesByPrimPath[primPath, default: [:]][attrName] = spec
                }
            }
        }
    }

    // MARK: - Hierarchy

    private func buildHierarchy(_ parent: Object3D, _ parentPath: String) {
        var childEntries: [(name: String, path: String)] = []
        var seenPaths = Set<String>()

        if var directChildren = childrenByPath[parentPath] {
            if let order = specsByPath[parentPath]?.fields.primChildren {
                let ranks = Dictionary(order.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
                directChildren.sort { first, second in
                    let firstRank = ranks[first.name] ?? Int.max
                    let secondRank = ranks[second.name] ?? Int.max
                    if firstRank == secondRank {
                        return first.path < second.path
                    }
                    return firstRank < secondRank
                }
            }
            for child in directChildren where !seenPaths.contains(child.path) {
                seenPaths.insert(child.path)
                childEntries.append(child)
            }
        }

        let variantPaths = getVariantPaths(parentPath)
        for variantPath in variantPaths {
            guard let variantChildren = childrenByPath[variantPath] else { continue }
            for child in variantChildren where !seenPaths.contains(child.path) {
                seenPaths.insert(child.path)
                childEntries.append(child)
            }
        }

        for child in childEntries {
            guard let spec = specsByPath[child.path], spec.specType == .prim else { continue }
            let typeName = spec.fields.typeName
            let name = child.name
            let path = child.path

            let refValues = getReferences(spec)
            if !refValues.isEmpty {
                let localVariants = getLocalVariantSelections(spec.fields)
                var resolvedGroups: [Object3D] = []
                for refValue in refValues {
                    if let referencedGroup = resolveReference(refValue, localVariants) {
                        resolvedGroups.append(referencedGroup)
                    }
                }

                if !resolvedGroups.isEmpty {
                    let attrs = getAttributes(path)

                    if resolvedGroups.count == 1 {
                        let singleMesh = findSingleMesh(resolvedGroups[0])
                        if let singleMesh, typeName == "Xform" || typeName == nil || typeName == "" {
                            singleMesh.name = name
                            applyTransform(singleMesh, spec.fields, attrs)
                            applyMaterialBinding(singleMesh, path)
                            parent.add(singleMesh)
                            buildHierarchy(singleMesh, path)
                            continue
                        }
                    }

                    let object = Object3D()
                    object.name = name
                    applyTransform(object, spec.fields, attrs)

                    for referencedGroup in resolvedGroups {
                        while let firstChild = referencedGroup.children.first {
                            object.add(firstChild)
                        }
                    }

                    parent.add(object)
                    buildHierarchy(object, path)
                    continue
                }
            }

            if typeName == "SkelRoot" {
                let object = Object3D()
                object.name = name
                object.userData["isSkelRoot"] = true
                let attrs = getAttributes(path)
                applyTransform(object, spec.fields, attrs)
                parent.add(object)
                buildHierarchy(object, path)
            } else if typeName == "Skeleton" {
                if let skeleton = buildSkeleton(path) {
                    skeletons[path] = skeleton
                }
                buildHierarchy(parent, path)
            } else if typeName == "SkelAnimation" {
                continue
            } else if typeName == "Mesh" {
                if let object = buildMesh(path, spec) {
                    parent.add(object)
                    buildHierarchy(object, path)
                }
            } else if typeName == "Camera" {
                let object = buildCamera(path)
                object.name = name
                let attrs = getAttributes(path)
                applyTransform(object, spec.fields, attrs)
                parent.add(object)
                buildHierarchy(object, path)
            } else if typeName == "DistantLight" || typeName == "SphereLight"
                || typeName == "RectLight" || typeName == "DiskLight"
            {
                let object = buildLight(path, typeName ?? "")
                object.name = name
                let attrs = getAttributes(path)
                applyTransform(object, spec.fields, attrs)
                parent.add(object)
                buildHierarchy(object, path)
            } else if typeName == "Cube" || typeName == "Sphere" || typeName == "Cylinder"
                || typeName == "Cone" || typeName == "Capsule"
            {
                if let object = buildGeomPrimitive(path, spec, typeName ?? "") {
                    parent.add(object)
                    buildHierarchy(object, path)
                }
            } else if typeName == "Material" || typeName == "Shader" || typeName == "GeomSubset" {
                continue
            } else {
                let object = Object3D()
                object.name = name
                let attrs = getAttributes(path)
                applyTransform(object, spec.fields, attrs)
                parent.add(object)
                buildHierarchy(object, path)
            }
        }
    }

    private func getVariantPaths(_ parentPath: String) -> [String] {
        var variantSetNames = Set<String>()

        if let parentSpec = specsByPath[parentPath] {
            if let selection = parentSpec.fields.variantSelection {
                for name in selection.keys {
                    variantSetNames.insert(name)
                }
            }
        }

        let prefix = parentPath + "/{"
        for path in specsByPath.keys where path.hasPrefix(prefix) {
            let remainder = String(path.dropFirst(prefix.count))
            let full = "{" + remainder
            if let regex = usdVariantSegmentRegex {
                let range = NSRange(location: 0, length: (full as NSString).length)
                if let match = regex.firstMatch(in: full, options: [], range: range),
                    match.numberOfRanges > 1,
                    let setRange = Range(match.range(at: 1), in: full)
                {
                    variantSetNames.insert(String(full[setRange]))
                }
            }
        }

        for name in externalVariantSelections.keys {
            let selectionPrefix = parentPath + "/{" + name + "="
            if specsByPath.keys.contains(where: { $0.hasPrefix(selectionPrefix) }) {
                variantSetNames.insert(name)
            }
        }

        var variantPaths: [String] = []
        for variantSetName in variantSetNames.sorted() {
            var selectedVariant: String?
            if let external = externalVariantSelections[variantSetName], !external.isEmpty {
                selectedVariant = external
            }
            if selectedVariant == nil,
                let selection = specsByPath[parentPath]?.fields.variantSelection,
                let internalValue = selection[variantSetName],
                !internalValue.isEmpty
            {
                selectedVariant = internalValue
            }
            if selectedVariant == nil {
                let variantPrefix = parentPath + "/{" + variantSetName + "="
                for path in specsByPath.keys.sorted() where path.hasPrefix(variantPrefix) {
                    let remainder = String(path.dropFirst(variantPrefix.count))
                    if let close = remainder.firstIndex(of: "}") {
                        let variant = String(remainder[..<close])
                        if !variant.isEmpty {
                            selectedVariant = variant
                            break
                        }
                    }
                }
            }
            if let selectedVariant, !selectedVariant.isEmpty {
                variantPaths.append(parentPath + "/{" + variantSetName + "=" + selectedVariant + "}")
            }
        }
        return variantPaths
    }

    // MARK: - References

    private func resolveFilePath(_ refPath: String) -> String {
        var cleanPath = refPath
        if cleanPath.hasPrefix("./") {
            cleanPath = String(cleanPath.dropFirst(2))
        }
        if basePath.isEmpty { return cleanPath }
        let base = basePath.hasSuffix("/") ? basePath : basePath + "/"
        return LoaderUtils.resolveURL(cleanPath, base)
    }

    private func getBasePath(_ filePath: String) -> String {
        guard let slash = filePath.lastIndex(of: "/") else { return "" }
        return String(filePath[..<slash])
    }

    private func resolveReference(
        _ refValue: String,
        _ localVariants: [String: String] = [:],
    ) -> Object3D? {
        guard !refValue.isEmpty, let regex = usdReferenceRegex else { return nil }
        let range = NSRange(location: 0, length: (refValue as NSString).length)
        guard let match = regex.firstMatch(in: refValue, options: [], range: range),
            match.numberOfRanges > 1,
            let pathRange = Range(match.range(at: 1), in: refValue)
        else {
            return nil
        }

        let filePath = String(refValue[pathRange])
        var primPath: String?
        if match.numberOfRanges > 2, let primRange = Range(match.range(at: 2), in: refValue) {
            primPath = String(refValue[primRange])
        }

        let resolvedPath = resolveFilePath(filePath)
        var mergedVariants = localVariants
        for (key, value) in externalVariantSelections {
            mergedVariants[key] = value
        }

        guard let referencedData = assets[resolvedPath] else { return nil }

        if let parsedData = referencedData as? USDAParsedData {
            let composer = USDComposer(manager)
            composer.imageLoader.setCrossOrigin(imageLoader.crossOrigin)
            composer.imageLoader.setPriority(imageLoader.priority)
            composer.imageLoader.setCache(imageLoader.cache)
            let newBasePath = getBasePath(resolvedPath)
            let composedGroup = composer.compose(
                parsedData,
                assets,
                mergedVariants,
                newBasePath,
            )
            texturePromises.append(contentsOf: composer.texturePromises)

            if let primPath, !primPath.isEmpty {
                let primName = primPath.components(separatedBy: "/").last ?? primPath
                if let targetObject = composedGroup.children.first(where: { $0.name == primName }) {
                    composedGroup.remove(targetObject)
                    let wrapper = Group()
                    wrapper.add(targetObject)
                    return wrapper
                }
            }

            return composedGroup
        }

        if let object = referencedData as? Object3D {
            return object.clone()
        }

        return nil
    }

    private func findSingleMesh(_ group: Object3D) -> Mesh? {
        for child in group.children {
            if let mesh = child as? Mesh {
                group.remove(child)
                return mesh
            }
        }

        if group.children.count == 1 {
            let child = group.children[0]
            if child.children.count == 1 {
                let grandchild = child.children[0]
                if let mesh = grandchild as? Mesh, !hasNonIdentityTransform(child) {
                    child.remove(grandchild)
                    return mesh
                }
            }
        }

        return nil
    }

    private func hasNonIdentityTransform(_ object: Object3D) -> Bool {
        let position = object.position
        let rotation = object.rotation
        let scale = object.scale

        let hasPosition = position.x != 0 || position.y != 0 || position.z != 0
        let hasRotation = rotation.x != 0 || rotation.y != 0 || rotation.z != 0
        let hasScale = scale.x != 1 || scale.y != 1 || scale.z != 1

        return hasPosition || hasRotation || hasScale
    }

    private func getLocalVariantSelections(_ fields: USDASpecFields) -> [String: String] {
        fields.variantSelection ?? [:]
    }

    private func getReferences(_ spec: USDASpec) -> [String] {
        var results: [String] = []

        if let references = spec.fields.references, let first = references.first {
            if let regex = usdReferenceRegex {
                let range = NSRange(location: 0, length: (first as NSString).length)
                let matches = regex.matches(in: first, options: [], range: range)
                for match in matches {
                    if let matchRange = Range(match.range, in: first) {
                        results.append(String(first[matchRange]))
                    }
                }
            }
        }

        if results.isEmpty, let payload = spec.fields.payload, !payload.isEmpty {
            results.append(payload)
        }

        return results
    }

    // MARK: - Attributes

    /// Resolves an attribute value by following connections before fallback values.
    public func _resolveAttributeValue(
        _ path: String,
        _ visited: Set<String> = [],
    ) -> USDAFieldValue? {
        let cleanPath = path.replacingOccurrences(of: "<", with: "")
            .replacingOccurrences(of: ">", with: "")
        if visited.contains(cleanPath) { return nil }

        guard let fields = specsByPath[cleanPath]?.fields else { return nil }
        var nextVisited = visited
        nextVisited.insert(cleanPath)

        if let connectionPaths = fields.connectionPaths {
            for connectionPath in connectionPaths {
                if let value = _resolveAttributeValue(connectionPath, nextVisited),
                    value.isDefined
                {
                    return value
                }
            }
        }

        if let defaultValue = fields.default, defaultValue.isDefined {
            return defaultValue
        }

        if let timeSamples = fields.timeSamples,
            !timeSamples.times.isEmpty,
            !timeSamples.values.isEmpty
        {
            let index = timeSamples.times.firstIndex(of: 0) ?? 0
            let resolvedIndex = index < timeSamples.values.count ? index : 0
            let value = timeSamples.values[resolvedIndex]
            return value.isDefined ? value : nil
        }

        return nil
    }

    /// Returns resolved attributes for a prim path.
    public func _getAttributes(_ path: String) -> [String: USDAFieldValue] {
        getAttributes(path)
    }

    private func getAttributes(_ path: String) -> [String: USDAFieldValue] {
        var attrs: [String: USDAFieldValue] = [:]
        collectAttributesFromPath(path, into: &attrs)

        let nsPath = path as NSString
        let fullRange = NSRange(location: 0, length: nsPath.length)
        if let regex = usdVariantPathRegex,
            let match = regex.firstMatch(in: path, options: [], range: fullRange),
            match.numberOfRanges > 4,
            let baseRange = Range(match.range(at: 1), in: path),
            let relativeRange = Range(match.range(at: 4), in: path)
        {
            let basePath = String(path[baseRange])
            let relativePath = String(path[relativeRange])
            let variantPaths = getVariantPaths(basePath)
            for variantPath in variantPaths {
                if path.hasPrefix(variantPath) { continue }
                let overridePath = variantPath + "/" + relativePath
                collectAttributesFromPath(overridePath, into: &attrs)
            }
        } else {
            let parts = path.components(separatedBy: "/")
            if parts.count > 2 {
                for index in 1..<(parts.count - 1) {
                    let ancestorPath = parts[0...index].joined(separator: "/")
                    let relativePath = parts[(index + 1)...].joined(separator: "/")
                    let variantPaths = getVariantPaths(ancestorPath)
                    for variantPath in variantPaths {
                        let overridePath = variantPath + "/" + relativePath
                        collectAttributesFromPath(overridePath, into: &attrs)
                    }
                }
            }
        }

        return attrs
    }

    private func collectAttributesFromPath(
        _ path: String,
        into attrs: inout [String: USDAFieldValue],
    ) {
        guard let attrMap = attributesByPrimPath[path] else { return }

        for attrName in attrMap.keys.sorted() {
            guard let attrSpec = attrMap[attrName] else { continue }
            if let value = _resolveAttributeValue(path + "." + attrName), value.isDefined {
                attrs[attrName] = value
            }
            if let elementSize = attrSpec.fields.elementSize {
                attrs[attrName + ":elementSize"] = .number(Double(elementSize))
            }
            if attrName.hasPrefix("primvars:"), let typeName = attrSpec.fields.typeName {
                attrs[attrName + ":typeName"] = .string(typeName)
            }
        }
    }

    // MARK: - Primitive geometry

    private func buildGeomPrimitive(_ path: String, _ spec: USDASpec, _ typeName: String) -> Mesh? {
        let attrs = getAttributes(path)
        let name = path.components(separatedBy: "/").last ?? ""

        let geometry: BufferGeometry
        switch typeName {
        case "Cube":
            let value = finiteFloat(attrs["size"])
            let size = (value == nil || value == 0) ? CGFloat(2) : value!
            geometry = BoxGeometry(size, size, size)
        case "Sphere":
            let value = finiteFloat(attrs["radius"])
            let radius = (value == nil || value == 0) ? CGFloat(1) : value!
            geometry = SphereGeometry(radius, 32, 16)
        case "Cylinder":
            let heightValue = finiteFloat(attrs["height"])
            let height = (heightValue == nil || heightValue == 0) ? CGFloat(2) : heightValue!
            let radiusValue = finiteFloat(attrs["radius"])
            let radius = (radiusValue == nil || radiusValue == 0) ? CGFloat(1) : radiusValue!
            geometry = CylinderGeometry(radius, radius, height, 32)
        case "Cone":
            let heightValue = finiteFloat(attrs["height"])
            let height = (heightValue == nil || heightValue == 0) ? CGFloat(2) : heightValue!
            let radiusValue = finiteFloat(attrs["radius"])
            let radius = (radiusValue == nil || radiusValue == 0) ? CGFloat(1) : radiusValue!
            geometry = ConeGeometry(radius, height, 32)
        case "Capsule":
            let heightValue = finiteFloat(attrs["height"])
            let height = (heightValue == nil || heightValue == 0) ? CGFloat(1) : heightValue!
            let radiusValue = finiteFloat(attrs["radius"])
            let radius = (radiusValue == nil || radiusValue == 0) ? CGFloat(0.5) : radiusValue!
            geometry = CapsuleGeometry(radius, height, 16, 32)
        default:
            return nil
        }

        let axisString = attrs["axis"]?.stringValue
        let axis = (axisString == nil || axisString!.isEmpty) ? "Z" : axisString!
        if axis == "X" {
            geometry.rotateZ(-CGFloat.pi / 2)
        } else if axis == "Z" {
            geometry.rotateX(CGFloat.pi / 2)
        }

        let material = buildMaterial(path, spec.fields)
        let mesh = Mesh(geometry, material)
        mesh.name = name
        applyTransform(mesh, spec.fields, attrs)
        return mesh
    }

    // MARK: - Mesh geometry

    private func buildMesh(_ path: String, _ spec: USDASpec) -> Mesh? {
        let attrs = getAttributes(path)

        let jointIndices = attrs["primvars:skel:jointIndices"]
        let jointWeights = attrs["primvars:skel:jointWeights"]
        let hasSkinning =
            jointIndices != nil && jointWeights != nil
            && arrayLength(jointIndices) > 0
            && arrayLength(jointWeights) > 0

        let geomSubsets = getGeomSubsets(path)
        let usesMaterialArray = !geomSubsets.isEmpty

        let geometry: BufferGeometry
        let materials: [MeshPhysicalMaterial]
        if usesMaterialArray {
            geometry = buildGeometryWithSubsets(attrs, geomSubsets, hasSkinning)
            let meshMaterialPath = getMaterialPath(path, spec.fields)
            materials = geomSubsets.map { subset in
                buildMaterialForPath(subset.materialPath ?? meshMaterialPath)
            }
        } else {
            geometry = buildGeometry(path, attrs, hasSkinning)
            materials = [buildMaterial(path, spec.fields)]
        }

        if let displayColorValue = attrs["primvars:displayColor"] {
            let displayColor = numbers(displayColorValue) ?? []
            if displayColor.count >= 3 {
                for material in materials {
                    if material.color.r == 1, material.color.g == 1,
                        material.color.b == 1, material.map == nil
                    {
                        material.color.setRGB(
                            displayColor[0],
                            displayColor[1],
                            displayColor[2],
                            LinearSRGBColorSpace,
                        )
                    }
                }
            }
        }

        if let displayOpacityValue = attrs["primvars:displayOpacity"] {
            let displayOpacity = numbers(displayOpacityValue) ?? []
            if displayOpacity.count == 1, geomSubsets.isEmpty {
                let opacity = displayOpacity[0]
                if opacity < 1 {
                    for material in materials
                    where material.opacity == 1 && material.transparent == false {
                        material.opacity = opacity
                        material.transparent = true
                    }
                }
            }
        }

        let mesh: Mesh
        if hasSkinning {
            let skinned = SkinnedMesh()
            skinned.geometry = geometry
            if usesMaterialArray {
                skinned.materialArray = materials.map { $0 as Material }
            } else {
                skinned.material = materials[0]
            }

            var skelBindingSpec = specsByPath[path + ".skel:skeleton"]
            if skelBindingSpec == nil {
                skelBindingSpec = specsByPath[path + ".rel skel:skeleton"]
            }

            var skeletonPath: String?
            if let skelBindingSpec {
                if let targetPaths = skelBindingSpec.fields.targetPaths,
                    let first = targetPaths.first, !first.isEmpty
                {
                    skeletonPath = first
                } else if let defaultValue = skelBindingSpec.fields.default,
                    let stringValue = defaultValue.stringValue
                {
                    skeletonPath =
                        stringValue
                        .replacingOccurrences(of: "<", with: "")
                        .replacingOccurrences(of: ">", with: "")
                }
            }

            let localJoints = strings(attrs["skel:joints"])
            let geomBindTransform = numbers(attrs["primvars:skel:geomBindTransform"])

            skinnedMeshes.append(
                USDSkinnedMeshEntry(
                    mesh: skinned,
                    skeletonPath: skeletonPath,
                    path: path,
                    localJoints: localJoints,
                    geomBindTransform: geomBindTransform,
                )
            )
            mesh = skinned
        } else {
            if usesMaterialArray {
                mesh = Mesh(geometry, materials.map { $0 as Material })
            } else {
                mesh = Mesh(geometry, materials[0])
            }
        }

        mesh.name = path.components(separatedBy: "/").last ?? ""
        applyTransform(mesh, spec.fields, attrs)
        return mesh
    }

    private func findUVPrimvar(
        _ fields: [String: USDAFieldValue]
    ) -> (uvs: [CGFloat]?, uvIndices: [Int]?) {
        for key in fields.keys.sorted() where key.hasPrefix("primvars:") {
            if key.hasSuffix(":typeName") || key.hasSuffix(":elementSize")
                || key.hasSuffix(":indices")
            {
                continue
            }
            if key.contains("skel:") { continue }

            let typeName = fields[key + ":typeName"]?.stringValue
            if let typeName, typeName.contains("texCoord") {
                return (
                    uvs: numbers(fields[key]),
                    uvIndices: ints(fields[key + ":indices"]),
                )
            }
        }

        let uvs = fields["primvars:st"] ?? fields["primvars:UVMap"]
        let uvIndices = fields["primvars:st:indices"]
        return (numbers(uvs), ints(uvIndices))
    }

    private func findUV2Primvar(
        _ fields: [String: USDAFieldValue]
    ) -> (uvs2: [CGFloat]?, uv2Indices: [Int]?) {
        (
            uvs2: numbers(fields["primvars:st1"]),
            uv2Indices: ints(fields["primvars:st1:indices"]),
        )
    }

    private func buildHoleMap(_ polygonHoles: [CGFloat]?) -> USDHoleMap {
        var result = USDHoleMap()
        guard let polygonHoles, !polygonHoles.isEmpty else { return result }

        var index = 0
        while index < polygonHoles.count {
            guard index + 1 < polygonHoles.count else { break }
            let holeFace = Int(polygonHoles[index].rounded(.towardZero))
            let parentFace = Int(polygonHoles[index + 1].rounded(.towardZero))
            result.holeFaces.insert(holeFace)
            result.parentToHoles[parentFace, default: []].append(holeFace)
            index += 2
        }
        return result
    }

    private func triangulateIndicesWithPattern(
        _ indices: [Int],
        _ counts: [Int],
        _ points: [CGFloat]?,
        _ holeMap: USDHoleMap,
    ) -> (indices: [Int], pattern: [Int]) {
        var triangulated: [Int] = []
        var pattern: [Int] = []

        var faceOffsets: [Int] = []
        faceOffsets.reserveCapacity(counts.count)
        var offsetAccum = 0
        for count in counts {
            faceOffsets.append(offsetAccum)
            offsetAccum += count
        }

        var offset = 0
        for faceIndex in 0..<counts.count {
            let count = counts[faceIndex]

            if holeMap.holeFaces.contains(faceIndex) {
                offset += count
                continue
            }

            let holes = holeMap.parentToHoles[faceIndex]

            if let holes, !holes.isEmpty, let points, !points.isEmpty {
                var vertexToFaceVertex: [Int: Int] = [:]
                var faceIndices: [Int] = []
                for j in 0..<count {
                    guard offset + j < indices.count else { continue }
                    let vertexIndex = indices[offset + j]
                    faceIndices.append(vertexIndex)
                    vertexToFaceVertex[vertexIndex] = offset + j
                }

                var holeContours: [[Int]] = []
                for holeFaceIndex in holes {
                    guard holeFaceIndex >= 0, holeFaceIndex < counts.count else { continue }
                    let holeOffset = faceOffsets[holeFaceIndex]
                    let holeCount = counts[holeFaceIndex]
                    var holeIndices: [Int] = []
                    for j in 0..<holeCount {
                        guard holeOffset + j < indices.count else { continue }
                        let vertexIndex = indices[holeOffset + j]
                        holeIndices.append(vertexIndex)
                        vertexToFaceVertex[vertexIndex] = holeOffset + j
                    }
                    holeContours.append(holeIndices)
                }

                let triangles = triangulateNGonWithHoles(faceIndices, holeContours, points)
                for triangle in triangles where triangle.count >= 3 {
                    triangulated.append(triangle[0])
                    triangulated.append(triangle[1])
                    triangulated.append(triangle[2])
                    pattern.append(vertexToFaceVertex[triangle[0]] ?? offset)
                    pattern.append(vertexToFaceVertex[triangle[1]] ?? offset)
                    pattern.append(vertexToFaceVertex[triangle[2]] ?? offset)
                }
            } else if count == 3 {
                guard offset + 2 < indices.count else {
                    offset += count
                    continue
                }
                triangulated.append(indices[offset])
                triangulated.append(indices[offset + 1])
                triangulated.append(indices[offset + 2])
                pattern.append(offset)
                pattern.append(offset + 1)
                pattern.append(offset + 2)
            } else if count == 4 {
                guard offset + 3 < indices.count else {
                    offset += count
                    continue
                }
                triangulated.append(indices[offset])
                triangulated.append(indices[offset + 1])
                triangulated.append(indices[offset + 2])
                triangulated.append(indices[offset])
                triangulated.append(indices[offset + 2])
                triangulated.append(indices[offset + 3])
                pattern.append(offset)
                pattern.append(offset + 1)
                pattern.append(offset + 2)
                pattern.append(offset)
                pattern.append(offset + 2)
                pattern.append(offset + 3)
            } else if count > 4 {
                if let points, !points.isEmpty {
                    var faceIndices: [Int] = []
                    for j in 0..<count {
                        guard offset + j < indices.count else { continue }
                        faceIndices.append(indices[offset + j])
                    }
                    let triangles = triangulateNGon(faceIndices, points)
                    for triangle in triangles where triangle.count >= 3 {
                        triangulated.append(triangle[0])
                        triangulated.append(triangle[1])
                        triangulated.append(triangle[2])
                        let firstIndex = faceIndices.firstIndex(of: triangle[0]) ?? 0
                        let secondIndex = faceIndices.firstIndex(of: triangle[1]) ?? 0
                        let thirdIndex = faceIndices.firstIndex(of: triangle[2]) ?? 0
                        pattern.append(offset + firstIndex)
                        pattern.append(offset + secondIndex)
                        pattern.append(offset + thirdIndex)
                    }
                } else {
                    for j in 1..<(count - 1) {
                        guard offset + j + 1 < indices.count else { break }
                        triangulated.append(indices[offset])
                        triangulated.append(indices[offset + j])
                        triangulated.append(indices[offset + j + 1])
                        pattern.append(offset)
                        pattern.append(offset + j)
                        pattern.append(offset + j + 1)
                    }
                }
            }

            offset += count
        }

        return (triangulated, pattern)
    }

    private func applyTriangulationPattern(_ indices: [Int], _ pattern: [Int]) -> [Int] {
        var result: [Int] = []
        result.reserveCapacity(pattern.count)
        for patternIndex in pattern {
            if patternIndex >= 0, patternIndex < indices.count {
                result.append(indices[patternIndex])
            } else {
                result.append(0)
            }
        }
        return result
    }

    private func triangulateNGon(_ faceIndices: [Int], _ points: [CGFloat]) -> [[Int]] {
        var contour3D: [Vector3] = []
        for index in faceIndices {
            guard index >= 0, index * 3 + 2 < points.count else {
                contour3D.append(Vector3())
                continue
            }
            contour3D.append(
                Vector3(
                    points[index * 3],
                    points[index * 3 + 1],
                    points[index * 3 + 2],
                )
            )
        }

        var normal = Vector3()
        if !contour3D.isEmpty {
            for index in 0..<contour3D.count {
                let current = contour3D[index]
                let next = contour3D[(index + 1) % contour3D.count]
                normal.x += (current.y - next.y) * (current.z + next.z)
                normal.y += (current.z - next.z) * (current.x + next.x)
                normal.z += (current.x - next.x) * (current.y + next.y)
            }
        }
        normal.normalize()

        var tangent = Vector3()
        var bitangent = Vector3()
        if abs(normal.y) > 0.9 {
            tangent.set(1, 0, 0)
        } else {
            tangent.set(0, 1, 0)
        }
        bitangent.crossVectors(normal, tangent)
        bitangent.normalize()
        tangent.crossVectors(bitangent, normal)
        tangent.normalize()

        var contour2D: [Vector2] = []
        for point in contour3D {
            contour2D.append(Vector2(point.dot(tangent), point.dot(bitangent)))
        }

        let triangles = ShapeUtils.triangulateShape(contour2D, [])
        var result: [[Int]] = []
        for triangle in triangles where triangle.count >= 3 {
            guard triangle[0] < faceIndices.count,
                triangle[1] < faceIndices.count,
                triangle[2] < faceIndices.count
            else {
                continue
            }
            result.append([
                faceIndices[triangle[0]],
                faceIndices[triangle[1]],
                faceIndices[triangle[2]],
            ])
        }
        return result
    }

    private func triangulateNGonWithHoles(
        _ outerIndices: [Int],
        _ holeContours: [[Int]],
        _ points: [CGFloat],
    ) -> [[Int]] {
        var outer3D: [Vector3] = []
        for index in outerIndices {
            guard index >= 0, index * 3 + 2 < points.count else {
                outer3D.append(Vector3())
                continue
            }
            outer3D.append(
                Vector3(
                    points[index * 3],
                    points[index * 3 + 1],
                    points[index * 3 + 2],
                )
            )
        }

        var normal = Vector3()
        if !outer3D.isEmpty {
            for index in 0..<outer3D.count {
                let current = outer3D[index]
                let next = outer3D[(index + 1) % outer3D.count]
                normal.x += (current.y - next.y) * (current.z + next.z)
                normal.y += (current.z - next.z) * (current.x + next.x)
                normal.z += (current.x - next.x) * (current.y + next.y)
            }
        }
        normal.normalize()

        var tangent = Vector3()
        var bitangent = Vector3()
        if abs(normal.y) > 0.9 {
            tangent.set(1, 0, 0)
        } else {
            tangent.set(0, 1, 0)
        }
        bitangent.crossVectors(normal, tangent)
        bitangent.normalize()
        tangent.crossVectors(bitangent, normal)
        tangent.normalize()

        var outer2D: [Vector2] = []
        for point in outer3D {
            outer2D.append(Vector2(point.dot(tangent), point.dot(bitangent)))
        }

        var holes2D: [[Vector2]] = []
        for holeIndices in holeContours {
            var hole2D: [Vector2] = []
            for index in holeIndices {
                if index >= 0, index * 3 + 2 < points.count {
                    let point = Vector3(
                        points[index * 3],
                        points[index * 3 + 1],
                        points[index * 3 + 2],
                    )
                    hole2D.append(Vector2(point.dot(tangent), point.dot(bitangent)))
                }
            }
            holes2D.append(hole2D)
        }

        var allIndices = outerIndices
        for holeIndices in holeContours {
            allIndices.append(contentsOf: holeIndices)
        }

        let triangles = ShapeUtils.triangulateShape(outer2D, holes2D)
        var result: [[Int]] = []
        for triangle in triangles where triangle.count >= 3 {
            guard triangle[0] < allIndices.count,
                triangle[1] < allIndices.count,
                triangle[2] < allIndices.count
            else {
                continue
            }
            result.append([
                allIndices[triangle[0]],
                allIndices[triangle[1]],
                allIndices[triangle[2]],
            ])
        }
        return result
    }

    private func expandAttribute(
        _ data: [CGFloat],
        _ indices: [Int],
        _ itemSize: Int,
    ) -> [CGFloat] {
        var expanded = [CGFloat](repeating: 0, count: indices.count * itemSize)
        for index in 0..<indices.count {
            let sourceIndex = indices[index]
            for component in 0..<itemSize {
                let destination = index * itemSize + component
                let source = sourceIndex * itemSize + component
                if source >= 0, source < data.count {
                    expanded[destination] = data[source]
                }
            }
        }
        return expanded
    }

    private func computeVertexNormals(_ points: [CGFloat], _ indices: [Int]) -> [CGFloat] {
        let numVertices = points.count / 3
        var normals = [CGFloat](repeating: 0, count: numVertices * 3)

        var index = 0
        while index + 2 < indices.count {
            let a = indices[index]
            let b = indices[index + 1]
            let c = indices[index + 2]
            if a >= 0, a < numVertices, b >= 0, b < numVertices, c >= 0, c < numVertices {
                let ax = points[a * 3]
                let ay = points[a * 3 + 1]
                let az = points[a * 3 + 2]
                let bx = points[b * 3]
                let by = points[b * 3 + 1]
                let bz = points[b * 3 + 2]
                let cx = points[c * 3]
                let cy = points[c * 3 + 1]
                let cz = points[c * 3 + 2]

                let e1x = bx - ax
                let e1y = by - ay
                let e1z = bz - az
                let e2x = cx - ax
                let e2y = cy - ay
                let e2z = cz - az

                let nx = e1y * e2z - e1z * e2y
                let ny = e1z * e2x - e1x * e2z
                let nz = e1x * e2y - e1y * e2x

                normals[a * 3] += nx
                normals[a * 3 + 1] += ny
                normals[a * 3 + 2] += nz
                normals[b * 3] += nx
                normals[b * 3 + 1] += ny
                normals[b * 3 + 2] += nz
                normals[c * 3] += nx
                normals[c * 3 + 1] += ny
                normals[c * 3 + 2] += nz
            }
            index += 3
        }

        for vertex in 0..<numVertices {
            let x = normals[vertex * 3]
            let y = normals[vertex * 3 + 1]
            let z = normals[vertex * 3 + 2]
            let length = (x * x + y * y + z * z).squareRoot()
            if length > 0 {
                normals[vertex * 3] /= length
                normals[vertex * 3 + 1] /= length
                normals[vertex * 3 + 2] /= length
            }
        }
        return normals
    }

    private func buildGeometry(
        _ path: String,
        _ fields: [String: USDAFieldValue],
        _ hasSkinning: Bool,
    ) -> BufferGeometry {
        let geometry = BufferGeometry()

        guard let points = numbers(fields["points"]), !points.isEmpty else {
            return geometry
        }

        let faceVertexIndices = ints(fields["faceVertexIndices"])
        let faceVertexCounts = ints(fields["faceVertexCounts"])

        let polygonHoles = numbers(fields["primvars:arnold:polygon_holes"])
        let holeMap = buildHoleMap(polygonHoles)

        var indices = faceVertexIndices
        var triPattern: [Int]?

        if let faceVertexCounts, !faceVertexCounts.isEmpty {
            let result = triangulateIndicesWithPattern(
                faceVertexIndices ?? [],
                faceVertexCounts,
                points,
                holeMap,
            )
            indices = result.indices
            triPattern = result.pattern
        }

        var positions = points
        if let indices, !indices.isEmpty {
            positions = expandAttribute(points, indices, 3)
        }

        geometry.setAttribute(
            "position",
            BufferAttribute(TypedArray(positions, kind: .float32), 3),
        )

        let normals = numbers(fields["normals"]) ?? numbers(fields["primvars:normals"])
        let normalIndicesRaw =
            ints(fields["normals:indices"])
            ?? ints(fields["primvars:normals:indices"])

        if let normals, !normals.isEmpty {
            var normalData = normals
            if let normalIndicesRaw, !normalIndicesRaw.isEmpty, let triPattern {
                let triangulated = applyTriangulationPattern(normalIndicesRaw, triPattern)
                normalData = expandAttribute(normals, triangulated, 3)
            } else if normals.count == points.count {
                if let indices, !indices.isEmpty {
                    normalData = expandAttribute(normals, indices, 3)
                }
            } else if let triPattern {
                let identity = Array(0..<(normals.count / 3))
                let normalIndices = applyTriangulationPattern(identity, triPattern)
                normalData = expandAttribute(normals, normalIndices, 3)
            }
            geometry.setAttribute(
                "normal",
                BufferAttribute(TypedArray(normalData, kind: .float32), 3),
            )
        } else {
            let vertexNormals = computeVertexNormals(points, indices ?? [])
            let expandedNormals: [CGFloat]
            if let indices, !indices.isEmpty {
                expandedNormals = expandAttribute(vertexNormals, indices, 3)
            } else {
                expandedNormals = vertexNormals
            }
            geometry.setAttribute(
                "normal",
                BufferAttribute(TypedArray(expandedNormals, kind: .float32), 3),
            )
        }

        let uvResult = findUVPrimvar(fields)
        let numFaceVertices = faceVertexIndices?.count ?? 0

        if let uvs = uvResult.uvs, !uvs.isEmpty {
            var uvData = uvs
            let uvIndices = uvResult.uvIndices
            if let uvIndices, !uvIndices.isEmpty, let triPattern {
                let triangulated = applyTriangulationPattern(uvIndices, triPattern)
                uvData = expandAttribute(uvs, triangulated, 2)
            } else if let indices, !indices.isEmpty, uvs.count / 2 == points.count / 3 {
                uvData = expandAttribute(uvs, indices, 2)
            } else if let triPattern, uvs.count / 2 == numFaceVertices {
                let identity = Array(0..<numFaceVertices)
                let uvIndicesFromPattern = applyTriangulationPattern(identity, triPattern)
                uvData = expandAttribute(uvs, uvIndicesFromPattern, 2)
            }
            geometry.setAttribute(
                "uv",
                BufferAttribute(TypedArray(uvData, kind: .float32), 2),
            )
        }

        let uv2Result = findUV2Primvar(fields)
        if let uvs2 = uv2Result.uvs2, !uvs2.isEmpty {
            var uv2Data = uvs2
            let uv2Indices = uv2Result.uv2Indices
            if let uv2Indices, !uv2Indices.isEmpty, let triPattern {
                let triangulated = applyTriangulationPattern(uv2Indices, triPattern)
                uv2Data = expandAttribute(uvs2, triangulated, 2)
            } else if let indices, !indices.isEmpty, uvs2.count / 2 == points.count / 3 {
                uv2Data = expandAttribute(uvs2, indices, 2)
            } else if let triPattern, uvs2.count / 2 == numFaceVertices {
                let identity = Array(0..<numFaceVertices)
                let uv2IndicesFromPattern = applyTriangulationPattern(identity, triPattern)
                uv2Data = expandAttribute(uvs2, uv2IndicesFromPattern, 2)
            }
            geometry.setAttribute(
                "uv1",
                BufferAttribute(TypedArray(uv2Data, kind: .float32), 2),
            )
        }

        if hasSkinning {
            let jointIndices = numbers(fields["primvars:skel:jointIndices"])
            let jointWeights = numbers(fields["primvars:skel:jointWeights"])
            let elementSizeValue = finiteFloat(fields["primvars:skel:jointIndices:elementSize"])
            let elementSize =
                (elementSizeValue == nil || elementSizeValue == 0)
                ? 4
                : Int(elementSizeValue!)

            if let jointIndices, let jointWeights {
                let numVertices = positions.count / 3
                var skinIndexData = jointIndices
                var skinWeightData = jointWeights

                if let indices, !indices.isEmpty {
                    skinIndexData = expandAttribute(jointIndices, indices, elementSize)
                    skinWeightData = expandAttribute(jointWeights, indices, elementSize)
                }

                var skinIndices = [CGFloat](repeating: 0, count: numVertices * 4)
                var skinWeights = [CGFloat](repeating: 0, count: numVertices * 4)
                selectTopWeights(
                    skinIndexData,
                    skinWeightData,
                    elementSize,
                    numVertices,
                    &skinIndices,
                    &skinWeights,
                )

                geometry.setAttribute(
                    "skinIndex",
                    BufferAttribute(TypedArray(skinIndices, kind: .uint16), 4),
                )
                geometry.setAttribute(
                    "skinWeight",
                    BufferAttribute(TypedArray(skinWeights, kind: .float32), 4),
                )
            }
        }

        return geometry
    }

    private func buildGeometryWithSubsets(
        _ fields: [String: USDAFieldValue],
        _ geomSubsets: [USDGeomSubset],
        _ hasSkinning: Bool,
    ) -> BufferGeometry {
        let geometry = BufferGeometry()

        guard let points = numbers(fields["points"]), !points.isEmpty else {
            return geometry
        }

        let faceVertexIndices = ints(fields["faceVertexIndices"]) ?? []
        guard let faceVertexCounts = ints(fields["faceVertexCounts"]),
            !faceVertexCounts.isEmpty
        else {
            return geometry
        }

        let polygonHoles = numbers(fields["primvars:arnold:polygon_holes"])
        let holeMap = buildHoleMap(polygonHoles)
        let holeFaces = holeMap.holeFaces
        let parentToHoles = holeMap.parentToHoles

        let uvResult = findUVPrimvar(fields)
        let uv2Result = findUV2Primvar(fields)
        let normals = numbers(fields["normals"]) ?? numbers(fields["primvars:normals"])
        let normalIndicesRaw =
            ints(fields["normals:indices"])
            ?? ints(fields["primvars:normals:indices"])

        let jointIndices = hasSkinning ? numbers(fields["primvars:skel:jointIndices"]) : nil
        let jointWeights = hasSkinning ? numbers(fields["primvars:skel:jointWeights"]) : nil
        let elementSizeValue = finiteFloat(fields["primvars:skel:jointIndices:elementSize"])
        let elementSize =
            (elementSizeValue == nil || elementSizeValue == 0)
            ? 4
            : Int(elementSizeValue!)

        var faceTriangleOffset: [Int] = []
        var triangleCount = 0

        for index in 0..<faceVertexCounts.count {
            faceTriangleOffset.append(triangleCount)
            if holeFaces.contains(index) { continue }

            let count = faceVertexCounts[index]
            if let holes = parentToHoles[index], !holes.isEmpty {
                var totalVertices = count
                for holeIndex in holes where holeIndex >= 0 && holeIndex < faceVertexCounts.count {
                    totalVertices += faceVertexCounts[holeIndex]
                }
                triangleCount += totalVertices - 2
            } else if count >= 3 {
                triangleCount += count - 2
            }
        }

        var triangleToSubset = [Int](repeating: -1, count: max(0, triangleCount))

        for subsetIndex in 0..<geomSubsets.count {
            let subset = geomSubsets[subsetIndex]
            for faceIndex in subset.indices {
                guard faceIndex >= 0, faceIndex < faceVertexCounts.count else { continue }
                let triangleStart = faceTriangleOffset[faceIndex]
                let count = faceVertexCounts[faceIndex] - 2
                if count <= 0 { continue }
                for offset in 0..<count {
                    let triangleIndex = triangleStart + offset
                    if triangleIndex >= 0, triangleIndex < triangleToSubset.count {
                        triangleToSubset[triangleIndex] = subsetIndex
                    }
                }
            }
        }

        var sortedTriangles: [(original: Int, subset: Int)] = []
        sortedTriangles.reserveCapacity(triangleCount)
        for triangle in 0..<triangleCount {
            sortedTriangles.append((original: triangle, subset: triangleToSubset[triangle]))
        }
        sortedTriangles.sort { first, second in
            if first.subset == second.subset {
                return first.original < second.original
            }
            return first.subset < second.subset
        }

        var groups: [(start: Int, count: Int, materialIndex: Int)] = []
        var currentSubset = sortedTriangles.first?.subset ?? -1
        var groupStart = 0

        for index in 0..<sortedTriangles.count where sortedTriangles[index].subset != currentSubset {
            if currentSubset >= 0 {
                groups.append(
                    (
                        start: groupStart * 3,
                        count: (index - groupStart) * 3,
                        materialIndex: currentSubset,
                    )
                )
            }
            currentSubset = sortedTriangles[index].subset
            groupStart = index
        }

        if currentSubset >= 0, sortedTriangles.count > groupStart {
            groups.append(
                (
                    start: groupStart * 3,
                    count: (sortedTriangles.count - groupStart) * 3,
                    materialIndex: currentSubset,
                )
            )
        }

        for group in groups {
            geometry.addGroup(group.start, group.count, group.materialIndex)
        }

        let triangulated = triangulateIndicesWithPattern(
            faceVertexIndices,
            faceVertexCounts,
            points,
            holeMap,
        )
        let origIndices = triangulated.indices
        let triPattern = triangulated.pattern
        let numFaceVertices = faceVertexCounts.reduce(0, +)

        let uvs = uvResult.uvs
        let uvIndices = uvResult.uvIndices
        let uvs2 = uv2Result.uvs2
        let uv2Indices = uv2Result.uv2Indices

        let hasFaceVaryingUvs =
            (uvs != nil && uvIndices == nil && (uvs?.count ?? 0) / 2 == numFaceVertices)
            || (uvs2 != nil && uv2Indices == nil && (uvs2?.count ?? 0) / 2 == numFaceVertices)
        let faceVaryingIdentity: [Int]? =
            hasFaceVaryingUvs
            ? applyTriangulationPattern(Array(0..<numFaceVertices), triPattern)
            : nil

        let origUvIndices: [Int]?
        if let uvIndices {
            origUvIndices = applyTriangulationPattern(uvIndices, triPattern)
        } else if let uvs, uvs.count / 2 == numFaceVertices {
            origUvIndices = faceVaryingIdentity
        } else {
            origUvIndices = nil
        }

        let origUv2Indices: [Int]?
        if let uv2Indices {
            origUv2Indices = applyTriangulationPattern(uv2Indices, triPattern)
        } else if let uvs2, uvs2.count / 2 == numFaceVertices {
            origUv2Indices = faceVaryingIdentity
        } else {
            origUv2Indices = nil
        }

        let hasIndexedNormals =
            normals != nil && normalIndicesRaw != nil
            && !(normalIndicesRaw?.isEmpty ?? true)
        let hasFaceVaryingNormals = normals != nil && (normals?.count ?? 0) / 3 == numFaceVertices
        let origNormalIndices: [Int]?
        if hasIndexedNormals, let normalIndicesRaw {
            origNormalIndices = applyTriangulationPattern(normalIndicesRaw, triPattern)
        } else if hasFaceVaryingNormals {
            origNormalIndices = applyTriangulationPattern(Array(0..<numFaceVertices), triPattern)
        } else {
            origNormalIndices = nil
        }

        let vertexNormals: [CGFloat]?
        if normals == nil, !origIndices.isEmpty {
            vertexNormals = computeVertexNormals(points, origIndices)
        } else {
            vertexNormals = nil
        }

        let vertexCount = triangleCount * 3
        var positions = [CGFloat](repeating: 0, count: vertexCount * 3)
        var uvData = uvs != nil ? [CGFloat](repeating: 0, count: vertexCount * 2) : nil
        var uv1Data = uvs2 != nil ? [CGFloat](repeating: 0, count: vertexCount * 2) : nil
        var normalData =
            (normals != nil || vertexNormals != nil)
            ? [CGFloat](repeating: 0, count: vertexCount * 3)
            : nil
        var skinSrcIndices =
            jointIndices != nil
            ? [CGFloat](repeating: 0, count: vertexCount * elementSize)
            : nil
        var skinSrcWeights =
            jointWeights != nil
            ? [CGFloat](repeating: 0, count: vertexCount * elementSize)
            : nil

        for index in 0..<sortedTriangles.count {
            let originalTriangle = sortedTriangles[index].original
            for vertex in 0..<3 {
                let originalIndex = originalTriangle * 3 + vertex
                let newIndex = index * 3 + vertex

                guard originalIndex < origIndices.count else { continue }
                let pointIndex = origIndices[originalIndex]

                if pointIndex * 3 + 2 < points.count {
                    positions[newIndex * 3] = points[pointIndex * 3]
                    positions[newIndex * 3 + 1] = points[pointIndex * 3 + 1]
                    positions[newIndex * 3 + 2] = points[pointIndex * 3 + 2]
                }

                if uvData != nil, let uvs {
                    if let origUvIndices {
                        if originalIndex < origUvIndices.count {
                            let uvIndex = origUvIndices[originalIndex]
                            if uvIndex * 2 + 1 < uvs.count {
                                uvData![newIndex * 2] = uvs[uvIndex * 2]
                                uvData![newIndex * 2 + 1] = uvs[uvIndex * 2 + 1]
                            }
                        }
                    } else if uvs.count / 2 == points.count / 3, pointIndex * 2 + 1 < uvs.count {
                        uvData![newIndex * 2] = uvs[pointIndex * 2]
                        uvData![newIndex * 2 + 1] = uvs[pointIndex * 2 + 1]
                    }
                }

                if uv1Data != nil, let uvs2 {
                    if let origUv2Indices {
                        if originalIndex < origUv2Indices.count {
                            let uvIndex = origUv2Indices[originalIndex]
                            if uvIndex * 2 + 1 < uvs2.count {
                                uv1Data![newIndex * 2] = uvs2[uvIndex * 2]
                                uv1Data![newIndex * 2 + 1] = uvs2[uvIndex * 2 + 1]
                            }
                        }
                    } else if uvs2.count / 2 == points.count / 3, pointIndex * 2 + 1 < uvs2.count {
                        uv1Data![newIndex * 2] = uvs2[pointIndex * 2]
                        uv1Data![newIndex * 2 + 1] = uvs2[pointIndex * 2 + 1]
                    }
                }

                if normalData != nil {
                    if let normals, let origNormalIndices {
                        if originalIndex < origNormalIndices.count {
                            let normalIndex = origNormalIndices[originalIndex]
                            if normalIndex * 3 + 2 < normals.count {
                                normalData![newIndex * 3] = normals[normalIndex * 3]
                                normalData![newIndex * 3 + 1] = normals[normalIndex * 3 + 1]
                                normalData![newIndex * 3 + 2] = normals[normalIndex * 3 + 2]
                            }
                        }
                    } else if let normals, normals.count == points.count,
                        pointIndex * 3 + 2 < normals.count
                    {
                        normalData![newIndex * 3] = normals[pointIndex * 3]
                        normalData![newIndex * 3 + 1] = normals[pointIndex * 3 + 1]
                        normalData![newIndex * 3 + 2] = normals[pointIndex * 3 + 2]
                    } else if let vertexNormals, pointIndex * 3 + 2 < vertexNormals.count {
                        normalData![newIndex * 3] = vertexNormals[pointIndex * 3]
                        normalData![newIndex * 3 + 1] = vertexNormals[pointIndex * 3 + 1]
                        normalData![newIndex * 3 + 2] = vertexNormals[pointIndex * 3 + 2]
                    }
                }

                if skinSrcIndices != nil, skinSrcWeights != nil,
                    let jointIndices, let jointWeights
                {
                    for component in 0..<elementSize {
                        let source = pointIndex * elementSize + component
                        let destination = newIndex * elementSize + component
                        if source >= 0, source < jointIndices.count {
                            skinSrcIndices![destination] = jointIndices[source]
                        }
                        if source >= 0, source < jointWeights.count {
                            skinSrcWeights![destination] = jointWeights[source]
                        }
                    }
                }
            }
        }

        geometry.setAttribute(
            "position",
            BufferAttribute(TypedArray(positions, kind: .float32), 3),
        )

        if let uvData {
            geometry.setAttribute(
                "uv",
                BufferAttribute(TypedArray(uvData, kind: .float32), 2),
            )
        }

        if let uv1Data {
            geometry.setAttribute(
                "uv1",
                BufferAttribute(TypedArray(uv1Data, kind: .float32), 2),
            )
        }

        if let normalData {
            geometry.setAttribute(
                "normal",
                BufferAttribute(TypedArray(normalData, kind: .float32), 3),
            )
        }

        if let skinSrcIndices, let skinSrcWeights {
            var skinIndexData = [CGFloat](repeating: 0, count: vertexCount * 4)
            var skinWeightData = [CGFloat](repeating: 0, count: vertexCount * 4)
            selectTopWeights(
                skinSrcIndices,
                skinSrcWeights,
                elementSize,
                vertexCount,
                &skinIndexData,
                &skinWeightData,
            )
            geometry.setAttribute(
                "skinIndex",
                BufferAttribute(TypedArray(skinIndexData, kind: .uint16), 4),
            )
            geometry.setAttribute(
                "skinWeight",
                BufferAttribute(TypedArray(skinWeightData, kind: .float32), 4),
            )
        }

        return geometry
    }

    private func selectTopWeights(
        _ srcIndices: [CGFloat],
        _ srcWeights: [CGFloat],
        _ elementSize: Int,
        _ numVertices: Int,
        _ dstIndices: inout [CGFloat],
        _ dstWeights: inout [CGFloat],
    ) {
        func sourceValue(_ values: [CGFloat], _ index: Int) -> CGFloat {
            index >= 0 && index < values.count ? values[index] : 0
        }

        if elementSize <= 4 {
            for vertex in 0..<numVertices {
                for component in 0..<4 {
                    if component < elementSize {
                        let source = vertex * elementSize + component
                        dstIndices[vertex * 4 + component] = sourceValue(srcIndices, source)
                        dstWeights[vertex * 4 + component] = sourceValue(srcWeights, source)
                    } else {
                        dstIndices[vertex * 4 + component] = 0
                        dstWeights[vertex * 4 + component] = 0
                    }
                }
            }
            return
        }

        var order = [Int](repeating: 0, count: elementSize)

        for vertex in 0..<numVertices {
            let base = vertex * elementSize
            for index in 0..<elementSize {
                order[index] = index
            }

            for slot in 0..<4 {
                var maxIndex = slot
                var maxWeight = sourceValue(srcWeights, base + order[slot])

                if slot + 1 < elementSize {
                    for candidate in (slot + 1)..<elementSize {
                        let weight = sourceValue(srcWeights, base + order[candidate])
                        if weight > maxWeight {
                            maxWeight = weight
                            maxIndex = candidate
                        }
                    }
                }

                if maxIndex != slot {
                    order.swapAt(slot, maxIndex)
                }
            }

            var total: CGFloat = 0
            for component in 0..<4 {
                total += sourceValue(srcWeights, base + order[component])
            }

            for component in 0..<4 {
                let source = order[component]
                if total > 0 {
                    dstIndices[vertex * 4 + component] = sourceValue(
                        srcIndices,
                        base + source,
                    )
                    dstWeights[vertex * 4 + component] =
                        sourceValue(
                            srcWeights,
                            base + source,
                        ) / total
                } else {
                    dstIndices[vertex * 4 + component] = 0
                    dstWeights[vertex * 4 + component] = 0
                }
            }
        }
    }

    // MARK: - Cameras and lights

    private func buildCamera(_ path: String) -> Camera {
        let attrs = getAttributes(path)
        let projectionToken = attrs["projection"]
        let projection: String
        if let string = projectionToken?.stringValue {
            projection = string.lowercased()
        } else {
            projection = Self.cameraDefaults.projection
        }

        let clippingRange = numbers(attrs["clippingRange"]) ?? Self.cameraDefaults.clippingRange
        let near = max(
            Self.epsilon,
            parseNumber(
                clippingRange.count > 0 ? .number(Double(clippingRange[0])) : nil,
                Self.cameraDefaults.clippingRange[0],
            ),
        )
        let far = max(
            near + Self.epsilon,
            parseNumber(
                clippingRange.count > 1 ? .number(Double(clippingRange[1])) : nil,
                Self.cameraDefaults.clippingRange[1],
            ),
        )
        let horizontalAperture = parseNumber(
            attrs["horizontalAperture"],
            Self.cameraDefaults.horizontalAperture,
        )
        let verticalAperture = parseNumber(
            attrs["verticalAperture"],
            Self.cameraDefaults.verticalAperture,
        )
        let horizontalApertureOffset = parseNumber(
            attrs["horizontalApertureOffset"],
            Self.cameraDefaults.horizontalApertureOffset,
        )
        let verticalApertureOffset = parseNumber(
            attrs["verticalApertureOffset"],
            Self.cameraDefaults.verticalApertureOffset,
        )
        let focalLength = parseNumber(attrs["focalLength"], Self.cameraDefaults.focalLength)
        let focusDistance = parseNumber(attrs["focusDistance"], Self.cameraDefaults.focusDistance)
        let fStop = parseNumber(attrs["fStop"], Self.cameraDefaults.fStop)

        let camera: Camera
        if projection == "orthographic" {
            let width = horizontalAperture / 10
            let height = verticalAperture / 10
            let offsetX = horizontalApertureOffset / 10
            let offsetY = verticalApertureOffset / 10
            camera = OrthographicCamera(
                offsetX - width * 0.5,
                offsetX + width * 0.5,
                offsetY + height * 0.5,
                offsetY - height * 0.5,
                near,
                far,
            )
        } else {
            let safeVerticalAperture = max(Self.epsilon, verticalAperture)
            let safeFocalLength = max(Self.epsilon, focalLength)
            let aspect = horizontalAperture / safeVerticalAperture
            let fov = 2 * atan(safeVerticalAperture / (2 * safeFocalLength)) * 180 / CGFloat.pi
            let perspective = PerspectiveCamera(fov, aspect, near, far)
            perspective.filmGauge = max(horizontalAperture, verticalAperture)
            perspective.filmOffset = horizontalApertureOffset
            perspective.focus = focusDistance
            perspective.setFocalLength(safeFocalLength)
            if verticalApertureOffset != 0 {
                perspective.userData["verticalApertureOffset"] = verticalApertureOffset
            }
            camera = perspective
        }

        camera.userData["fStop"] = fStop
        camera.userData["usdProjection"] = projection
        return camera
    }

    private func buildLight(_ path: String, _ typeName: String) -> Light {
        let attrs = getAttributes(path)

        let intensity = parseNumber(attrs["inputs:intensity"], 1)
        let baseColor = numbers(attrs["inputs:color"]) ?? [1, 1, 1]
        let enableColorTemperature: Bool
        if case .bool(true)? = attrs["inputs:enableColorTemperature"] {
            enableColorTemperature = true
        } else {
            enableColorTemperature = false
        }
        let colorTemperature = parseNumber(attrs["inputs:colorTemperature"], 6500)

        var color = Color(
            baseColor.count > 0 ? baseColor[0] : 1,
            baseColor.count > 1 ? baseColor[1] : 1,
            baseColor.count > 2 ? baseColor[2] : 1,
        )

        if enableColorTemperature {
            let temperature = colorTemperatureToRGB(colorTemperature)
            color.multiply(temperature)
        }

        if typeName == "DistantLight" {
            return DirectionalLight(color, intensity)
        }
        if typeName == "SphereLight" {
            let coneAngle = parseNumber(attrs["shaping:cone:angle"], 0)
            if coneAngle > 0 {
                let angle = coneAngle * CGFloat.pi / 180
                let softness = parseNumber(attrs["shaping:cone:softness"], 0)
                return SpotLight(color, intensity, 0, angle, softness)
            }
            return PointLight(color, intensity)
        }
        if typeName == "RectLight" {
            let width = parseNumber(attrs["inputs:width"], 1)
            let height = parseNumber(attrs["inputs:height"], 1)
            return RectAreaLight(color, intensity, width, height)
        }
        if typeName == "DiskLight" {
            let radius = parseNumber(attrs["inputs:radius"], 0.5)
            let side = radius * 2
            return RectAreaLight(color, intensity, side, side)
        }
        return DirectionalLight(color, intensity)
    }

    private func colorTemperatureToRGB(_ kelvin: CGFloat) -> Color {
        let temp = Double(kelvin) / 100.0
        let r: Double
        let g: Double
        let b: Double

        if temp <= 66 {
            r = 1
            g = 0.39008157876901960784 * log(temp) - 0.63184144378862745098
        } else {
            r = 1.29293618606274509804 * pow(temp - 60, -0.1332047592)
            g = 1.12989086089529411765 * pow(temp - 60, -0.0755148492)
        }

        if temp >= 66 {
            b = 1
        } else if temp <= 19 {
            b = 0
        } else {
            b = 0.54320678911019607843 * log(temp - 10) - 1.19625408914
        }

        func clamp(_ value: Double) -> CGFloat {
            CGFloat(min(max(value, 0), 1))
        }

        return Color(clamp(r), clamp(g), clamp(b))
    }

    private func parseNumber(_ value: USDAFieldValue?, _ fallback: CGFloat) -> CGFloat {
        finiteFloat(value) ?? fallback
    }

    private func getGeomSubsets(_ meshPath: String) -> [USDGeomSubset] {
        var subsets: [USDGeomSubset] = []
        guard let subsetPaths = geomSubsetsByMeshPath[meshPath] else { return subsets }

        for path in subsetPaths {
            let attrs = getAttributes(path)
            guard let indices = ints(attrs["indices"]), !indices.isEmpty else { continue }
            let materialPath = getMaterialBindingTarget(path)
            subsets.append(
                USDGeomSubset(
                    name: path.components(separatedBy: "/").last ?? "",
                    indices: indices,
                    materialPath: materialPath,
                )
            )
        }
        return subsets
    }

    // MARK: - Material bindings

    /// Returns the material binding relationship spec for a prim.
    public func _getMaterialBindingSpec(_ primPath: String) -> USDASpec? {
        getMaterialBindingSpec(primPath)
    }

    private func getMaterialBindingSpec(_ primPath: String) -> USDASpec? {
        let attrName = "material:binding"
        let directPath = primPath + "." + attrName
        var bindingSpec = specsByPath[directPath]

        let parts = primPath.components(separatedBy: "/")
        if parts.count > 1 {
            for index in 1..<parts.count {
                let ancestorPath = parts[0...index].joined(separator: "/")
                let relativePath =
                    index + 1 < parts.count
                    ? parts[(index + 1)...].joined(separator: "/")
                    : ""
                let variantPaths = getVariantPaths(ancestorPath)
                for variantPath in variantPaths {
                    let overridePath =
                        relativePath.isEmpty
                        ? variantPath + "." + attrName
                        : variantPath + "/" + relativePath + "." + attrName
                    if let overrideSpec = specsByPath[overridePath],
                        let targetPaths = overrideSpec.fields.targetPaths,
                        !targetPaths.isEmpty
                    {
                        bindingSpec = overrideSpec
                    }
                }
            }
        }

        return bindingSpec
    }

    /// Returns the resolved material binding target for a prim.
    public func _getMaterialBindingTarget(_ primPath: String) -> String? {
        getMaterialBindingTarget(primPath)
    }

    private func getMaterialBindingTarget(_ primPath: String) -> String? {
        let parts = primPath.split(separator: "/").map(String.init)
        var resolvedBinding: USDASpec?

        for index in 0..<parts.count {
            let ancestorPath = "/" + parts[0...index].joined(separator: "/")
            guard let bindingSpec = getMaterialBindingSpec(ancestorPath) else { continue }
            guard let targetPaths = bindingSpec.fields.targetPaths, !targetPaths.isEmpty else {
                continue
            }

            if resolvedBinding == nil
                || resolvedBinding?.fields.bindMaterialAs != "strongerThanDescendants"
            {
                resolvedBinding = bindingSpec
            }
        }

        guard let targetPaths = resolvedBinding?.fields.targetPaths,
            let first = targetPaths.first, !first.isEmpty
        else {
            return nil
        }
        return first
    }

    private func getMaterialPath(_ meshPath: String, _ fields: USDASpecFields) -> String? {
        getMaterialBindingTarget(meshPath)
    }

    private func buildMaterial(_ meshPath: String, _ fields: USDASpecFields) -> MeshPhysicalMaterial {
        let material = MeshPhysicalMaterial()
        var materialPath = getMaterialBindingTarget(meshPath)

        if materialPath == nil {
            var materialPaths: [String] = []
            let prefix = meshPath + "/"
            for path in specsByPath.keys.sorted() where path.hasPrefix(prefix) {
                guard path.hasSuffix(".material:binding") else { continue }
                guard let bindingSpec = specsByPath[path],
                    let targetPaths = bindingSpec.fields.targetPaths,
                    let first = targetPaths.first
                else {
                    continue
                }
                materialPaths.append(first)
            }
            if !materialPaths.isEmpty {
                materialPath = pickBestMaterial(materialPaths)
            }
        }

        if materialPath == nil {
            let meshParts = meshPath.components(separatedBy: "/")
            if meshParts.count > 1 {
                let rootPath = "/" + meshParts[1]
                if let materialsInRoot = materialsByRoot[rootPath] {
                    for path in materialsInRoot
                    where path.hasPrefix(rootPath + "/Looks/")
                        || path.hasPrefix(rootPath + "/Materials/")
                    {
                        materialPath = path
                        break
                    }
                }
            }
        }

        if let materialPath {
            applyMaterial(material, materialPath)
        }
        return material
    }

    private func buildMaterialForPath(_ materialPath: String?) -> MeshPhysicalMaterial {
        let material = MeshPhysicalMaterial()
        if let materialPath {
            applyMaterial(material, materialPath)
        }
        return material
    }

    private func applyMaterialBinding(_ mesh: Mesh, _ primPath: String) {
        guard var materialPath = getMaterialBindingTarget(primPath) else { return }
        if materialPath.hasPrefix("<") {
            materialPath.removeFirst()
        }
        if materialPath.hasSuffix(">") {
            materialPath.removeLast()
        }
        let material = MeshPhysicalMaterial()
        applyMaterial(material, materialPath)
        mesh.material = material
        mesh.materialArray = nil
    }

    private func pickBestMaterial(_ materialPaths: [String]) -> String? {
        for materialPath in materialPaths {
            guard let shaderPaths = shadersByMaterialPath[materialPath] else { continue }
            for path in shaderPaths {
                let attrs = getAttributes(path)
                if attrs["info:id"]?.stringValue == "UsdUVTexture",
                    let file = attrs["inputs:file"]?.stringValue,
                    !file.isEmpty
                {
                    return materialPath
                }
            }
        }
        return materialPaths.first
    }

    private func applyMaterial(_ material: MeshPhysicalMaterial, _ materialPath: String) {
        guard specsByPath[materialPath] != nil else { return }
        guard let shaderPaths = shadersByMaterialPath[materialPath] else { return }

        for path in shaderPaths where specsByPath[path] != nil {
            let shaderAttrs = getAttributes(path)
            let infoId = shaderAttrs["info:id"]?.stringValue ?? ""

            if infoId == "UsdPreviewSurface" || infoId == "ND_UsdPreviewSurface_surfaceshader" {
                applyPreviewSurface(material, path)
            } else if infoId == "arnold:openpbr_surface" {
                applyOpenPBRSurface(material, path)
            }
        }
    }

    private func applyTextureOrValue(
        _ material: MeshPhysicalMaterial,
        _ shaderPath: String,
        _ fields: [String: USDAFieldValue],
        _ attrName: String,
        _ textureProperty: String,
        _ colorSpace: ColorSpace,
        _ valueCallback: ((USDAFieldValue) -> Void)?,
        _ openPBR: Bool,
    ) -> Bool {
        let attrPath = shaderPath + "." + attrName
        let spec = specsByPath[attrPath]

        if let connectionPaths = spec?.fields.connectionPaths, !connectionPaths.isEmpty {
            let paths = openPBR ? connectionPaths : [connectionPaths[0]]
            for connectionPath in paths {
                let texture =
                    openPBR
                    ? getTextureFromOpenPBRConnection(connectionPath)
                    : getTextureFromConnection(connectionPath)
                if let texture {
                    texture.colorSpace = colorSpace
                    setMaterialTexture(material, textureProperty, texture)
                    return true
                }
            }
        }

        if let attr = fields[attrName], attr.isDefined, let valueCallback {
            valueCallback(attr)
        }

        return false
    }

    private func setMaterialTexture(
        _ material: MeshPhysicalMaterial,
        _ property: String,
        _ texture: Texture,
    ) {
        switch property {
        case "map":
            material.map = texture
        case "emissiveMap":
            material.emissiveMap = texture
        case "normalMap":
            material.normalMap = texture
        case "roughnessMap":
            material.roughnessMap = texture
        case "metalnessMap":
            material.metalnessMap = texture
        case "aoMap":
            material.aoMap = texture
        case "specularColorMap":
            material.specularColorMap = texture
        default:
            break
        }
    }

    private func applyPreviewSurface(_ material: MeshPhysicalMaterial, _ shaderPath: String) {
        let fields = getAttributes(shaderPath)

        @discardableResult
        func applyTexture(
            _ attrName: String,
            _ textureProperty: String,
            _ colorSpace: ColorSpace,
            _ valueCallback: ((USDAFieldValue) -> Void)?,
        ) -> Bool {
            applyTextureOrValue(
                material,
                shaderPath,
                fields,
                attrName,
                textureProperty,
                colorSpace,
                valueCallback,
                false,
            )
        }

        applyTexture("inputs:diffuseColor", "map", SRGBColorSpace) { color in
            if let values = numbers(color), values.count >= 3 {
                material.color.setRGB(
                    values[0],
                    values[1],
                    values[2],
                    LinearSRGBColorSpace,
                )
            }
        }

        if let map = material.map, let scale = anyFloatArray(map.userData["scale"]),
            scale.count >= 3
        {
            material.color.setRGB(scale[0], scale[1], scale[2], LinearSRGBColorSpace)
        }

        applyTexture("inputs:emissiveColor", "emissiveMap", SRGBColorSpace) { color in
            if let values = numbers(color), values.count >= 3 {
                material.emissive.setRGB(
                    values[0],
                    values[1],
                    values[2],
                    LinearSRGBColorSpace,
                )
            }
        }

        if let emissiveMap = material.emissiveMap {
            if let scale = anyFloatArray(emissiveMap.userData["scale"]), scale.count >= 3 {
                material.emissive.setRGB(
                    scale[0],
                    scale[1],
                    scale[2],
                    LinearSRGBColorSpace,
                )
            } else {
                material.emissive.set(0xffffff)
            }
        }

        applyTexture("inputs:normal", "normalMap", NoColorSpace, nil)

        if let normalMap = material.normalMap,
            let scale = anyFloatArray(normalMap.userData["scale"]), scale.count >= 2
        {
            material.normalScale = Vector2(scale[0], scale[1])
        }

        let hasRoughnessMap = applyTexture(
            "inputs:roughness",
            "roughnessMap",
            NoColorSpace,
        ) { value in
            if let number = jsNumber(value), number.isFinite {
                material.roughness = CGFloat(number)
            }
        }
        if hasRoughnessMap {
            material.roughness = 1.0
        }

        let hasMetalnessMap = applyTexture(
            "inputs:metallic",
            "metalnessMap",
            NoColorSpace,
        ) { value in
            if let number = jsNumber(value), number.isFinite {
                material.metalness = CGFloat(number)
            }
        }
        if hasMetalnessMap {
            material.metalness = 1.0
        }

        applyTexture("inputs:occlusion", "aoMap", NoColorSpace, nil)

        if let value = fields["inputs:ior"], value.isDefined, let number = finiteFloat(value) {
            material.ior = number
        }

        applyTexture("inputs:specularColor", "specularColorMap", SRGBColorSpace) { color in
            if let values = numbers(color), values.count >= 3 {
                material.specularColor.setRGB(
                    values[0],
                    values[1],
                    values[2],
                    LinearSRGBColorSpace,
                )
            }
        }

        if let specularColorMap = material.specularColorMap,
            let scale = anyFloatArray(specularColorMap.userData["scale"]),
            scale.count >= 3
        {
            material.specularColor.setRGB(
                scale[0],
                scale[1],
                scale[2],
                LinearSRGBColorSpace,
            )
        }

        if let value = fields["inputs:clearcoat"], value.isDefined,
            let number = finiteFloat(value)
        {
            material.clearcoat = number
        }

        if let value = fields["inputs:clearcoatRoughness"], value.isDefined,
            let number = finiteFloat(value)
        {
            material.clearcoatRoughness = number
        }

        let opacityThreshold: CGFloat
        if let value = fields["inputs:opacityThreshold"], value.isDefined,
            let number = finiteFloat(value)
        {
            opacityThreshold = number
        } else {
            opacityThreshold = 0
        }

        let opacitySpec = specsByPath[shaderPath + ".inputs:opacity"]
        let hasOpacityConnection = !(opacitySpec?.fields.connectionPaths?.isEmpty ?? true)

        if hasOpacityConnection {
            if opacityThreshold > 0 {
                material.alphaTest = opacityThreshold
                material.transparent = false
            } else {
                material.transparent = true
            }
        } else {
            let opacity: CGFloat
            if let value = fields["inputs:opacity"], value.isDefined,
                let number = finiteFloat(value)
            {
                opacity = number
            } else {
                opacity = 1.0
            }
            if opacity < 1.0 {
                material.transparent = true
                material.opacity = opacity
            }
        }
    }

    private func applyOpenPBRSurface(_ material: MeshPhysicalMaterial, _ shaderPath: String) {
        let fields = getAttributes(shaderPath)

        @discardableResult
        func applyTexture(
            _ attrName: String,
            _ textureProperty: String,
            _ colorSpace: ColorSpace,
            _ valueCallback: ((USDAFieldValue) -> Void)?,
        ) -> Bool {
            applyTextureOrValue(
                material,
                shaderPath,
                fields,
                attrName,
                textureProperty,
                colorSpace,
                valueCallback,
                true,
            )
        }

        applyTexture("inputs:base_color", "map", SRGBColorSpace) { color in
            if let values = numbers(color), values.count >= 3 {
                material.color.setRGB(
                    values[0],
                    values[1],
                    values[2],
                    LinearSRGBColorSpace,
                )
            }
        }

        if let map = material.map, let scale = anyFloatArray(map.userData["scale"]),
            scale.count >= 3
        {
            material.color.setRGB(scale[0], scale[1], scale[2], LinearSRGBColorSpace)
        }

        applyTexture("inputs:base_metalness", "metalnessMap", NoColorSpace) { value in
            if let number = jsNumber(value), number.isFinite {
                material.metalness = CGFloat(number)
            }
        }

        applyTexture("inputs:specular_roughness", "roughnessMap", NoColorSpace) { value in
            if let number = jsNumber(value), number.isFinite {
                material.roughness = CGFloat(number)
            }
        }

        let hasEmissionMap = applyTexture(
            "inputs:emission_color",
            "emissiveMap",
            SRGBColorSpace,
        ) { color in
            if let values = numbers(color), values.count >= 3 {
                material.emissive.setRGB(
                    values[0],
                    values[1],
                    values[2],
                    LinearSRGBColorSpace,
                )
            }
        }

        if let value = fields["inputs:emission_luminance"], value.isDefined,
            let luminance = finiteFloat(value), luminance > 0
        {
            if hasEmissionMap {
                material.emissiveIntensity = luminance
            } else {
                material.emissive.multiplyScalar(luminance)
            }
        }

        if let value = fields["inputs:transmission_weight"], value.isDefined,
            let transmissionWeight = finiteFloat(value), transmissionWeight > 0
        {
            material.transmission = transmissionWeight

            var transmissionDepth: CGFloat?
            if let depthValue = fields["inputs:transmission_depth"], depthValue.isDefined,
                let depth = finiteFloat(depthValue)
            {
                transmissionDepth = depth
                material.thickness = depth
            }

            if let colorValue = fields["inputs:transmission_color"], colorValue.isDefined,
                let color = numbers(colorValue), color.count >= 3
            {
                material.attenuationColor.setRGB(
                    color[0],
                    color[1],
                    color[2],
                    LinearSRGBColorSpace,
                )
                material.attenuationDistance =
                    (transmissionDepth ?? 1.0) == 0
                    ? 1.0
                    : (transmissionDepth ?? 1.0)
            }
        }

        if let value = fields["inputs:geometry_opacity"], value.isDefined,
            let opacity = finiteFloat(value), opacity < 1.0
        {
            material.opacity = opacity
            material.transparent = true
        }

        if let value = fields["inputs:specular_ior"], value.isDefined,
            let ior = finiteFloat(value)
        {
            material.ior = ior
        }

        if let value = fields["inputs:coat_weight"], value.isDefined,
            let coatWeight = finiteFloat(value), coatWeight > 0
        {
            material.clearcoat = coatWeight
            if let roughnessValue = fields["inputs:coat_roughness"],
                roughnessValue.isDefined,
                let roughness = finiteFloat(roughnessValue)
            {
                material.clearcoatRoughness = roughness
            }
        }

        if let value = fields["inputs:thin_film_weight"], value.isDefined,
            let thinFilmWeight = finiteFloat(value), thinFilmWeight > 0
        {
            material.iridescence = thinFilmWeight

            if let iorValue = fields["inputs:thin_film_ior"], iorValue.isDefined,
                let thinFilmIOR = finiteFloat(iorValue)
            {
                material.iridescenceIOR = thinFilmIOR
            }

            if let thicknessValue = fields["inputs:thin_film_thickness"],
                thicknessValue.isDefined,
                let thinFilmThickness = finiteFloat(thicknessValue)
            {
                let thicknessNm = thinFilmThickness * 1000
                material.iridescenceThicknessMinimum = thicknessNm
                material.iridescenceThicknessMaximum = thicknessNm
            }
        }

        if let value = fields["inputs:specular_weight"], value.isDefined,
            let specularWeight = finiteFloat(value)
        {
            material.specularIntensity = specularWeight
        }

        if let value = fields["inputs:specular_color"], value.isDefined,
            let color = numbers(value), color.count >= 3
        {
            material.specularColor.setRGB(
                color[0],
                color[1],
                color[2],
                LinearSRGBColorSpace,
            )
        }

        if let value = fields["inputs:specular_roughness_anisotropy"],
            value.isDefined,
            let anisotropy = finiteFloat(value), anisotropy > 0
        {
            material.anisotropy = anisotropy
        }

        applyTexture("inputs:geometry_normal", "normalMap", NoColorSpace, nil)
    }

    private func getTextureFromOpenPBRConnection(_ connPath: String) -> Texture? {
        let cleanPath =
            connPath
            .replacingOccurrences(of: "<", with: "")
            .replacingOccurrences(of: ">", with: "")
        let parts = cleanPath.components(separatedBy: ".")
        let shaderPath = parts.first ?? cleanPath
        guard let shaderSpec = specsByPath[shaderPath] else { return nil }

        let attrs = getAttributes(shaderPath)
        let infoId = attrs["info:id"]?.stringValue ?? ""
        let typeName = shaderSpec.fields.typeName

        if typeName == "NodeGraph" {
            let outputName = parts.count > 1 ? parts[1] : ""
            let outputAttrPath = shaderPath + "." + outputName
            if let outputSpec = specsByPath[outputAttrPath],
                let connectionPaths = outputSpec.fields.connectionPaths,
                let first = connectionPaths.first
            {
                return getTextureFromOpenPBRConnection(first)
            }
            return nil
        }

        if infoId == "arnold:image" {
            guard let filePath = attrs["inputs:filename"]?.stringValue,
                !filePath.isEmpty
            else {
                return nil
            }
            return loadTextureFromPath(filePath)
        }

        if infoId.hasPrefix("ND_image_") {
            guard let filePath = attrs["inputs:file"]?.stringValue,
                !filePath.isEmpty
            else {
                return nil
            }
            return loadTextureFromPath(filePath)
        }

        if infoId == "MayaND_fileTexture_color4" {
            let inColorPath = shaderPath + ".inputs:inColor"
            if let inColorSpec = specsByPath[inColorPath],
                let connectionPaths = inColorSpec.fields.connectionPaths,
                let first = connectionPaths.first
            {
                return getTextureFromOpenPBRConnection(first)
            }
            return nil
        }

        if infoId.hasPrefix("ND_convert_") {
            let inPath = shaderPath + ".inputs:in"
            if let inSpec = specsByPath[inPath],
                let connectionPaths = inSpec.fields.connectionPaths,
                let first = connectionPaths.first
            {
                return getTextureFromOpenPBRConnection(first)
            }
            return nil
        }

        if infoId == "arnold:bump2d" {
            let bumpMapPath = shaderPath + ".inputs:bump_map"
            if let bumpMapSpec = specsByPath[bumpMapPath],
                let connectionPaths = bumpMapSpec.fields.connectionPaths,
                let first = connectionPaths.first
            {
                return getTextureFromOpenPBRConnection(first)
            }
            return nil
        }

        if infoId == "arnold:color_correct" {
            let inputPath = shaderPath + ".inputs:input"
            if let inputSpec = specsByPath[inputPath],
                let connectionPaths = inputSpec.fields.connectionPaths,
                let first = connectionPaths.first
            {
                return getTextureFromOpenPBRConnection(first)
            }
            return nil
        }

        if let slash = shaderPath.lastIndex(of: "/") {
            let parentPath = String(shaderPath[..<slash])
            if !parentPath.isEmpty, specsByPath[parentPath] != nil {
                let parentAttrs = getAttributes(parentPath)
                let parentInfoId = parentAttrs["info:id"]?.stringValue ?? ""
                if parentInfoId == "arnold:image",
                    let filePath = parentAttrs["inputs:filename"]?.stringValue,
                    !filePath.isEmpty
                {
                    return loadTextureFromPath(filePath)
                }
            }
        }

        return nil
    }

    private func loadTextureFromPath(_ filePath: String) -> Texture? {
        guard !filePath.isEmpty else { return nil }
        if let cached = textureCache[filePath] {
            return cached
        }
        let texture = loadTexture(filePath, nil, nil)
        if let texture {
            textureCache[filePath] = texture
        }
        return texture
    }

    private func getTextureFromConnection(_ connPath: String) -> Texture? {
        let shaderPath = connPath.components(separatedBy: ".").first ?? connPath
        guard specsByPath[shaderPath] != nil else { return nil }

        let attrs = getAttributes(shaderPath)
        let infoId = attrs["info:id"]?.stringValue ?? ""
        guard infoId == "UsdUVTexture" else { return nil }

        guard let filePath = attrs["inputs:file"]?.stringValue, !filePath.isEmpty else {
            return nil
        }

        var transformAttrs: [String: USDAFieldValue]?
        var uvChannel = 0
        let stAttrPath = shaderPath + ".inputs:st"
        let stAttrSpec = specsByPath[stAttrPath]

        if let connectionPaths = stAttrSpec?.fields.connectionPaths,
            let stConnPath = connectionPaths.first
        {
            let stPath =
                stripAngleBrackets(stConnPath).components(separatedBy: ".").first
                ?? stConnPath
            if specsByPath[stPath] != nil {
                let stAttrs = getAttributes(stPath)
                let stInfoId = stAttrs["info:id"]?.stringValue ?? ""

                if stInfoId == "UsdTransform2d" {
                    transformAttrs = stAttrs
                    let inAttrPath = stPath + ".inputs:in"
                    let inAttrSpec = specsByPath[inAttrPath]
                    if let inConnPath = inAttrSpec?.fields.connectionPaths?.first {
                        let primvarPath =
                            stripAngleBrackets(inConnPath)
                            .components(separatedBy: ".").first ?? inConnPath
                        let primvarAttrs = getAttributes(primvarPath)
                        let varname = primvarAttrs["inputs:varname"]?.stringValue
                        if varname == "st1" {
                            uvChannel = 1
                        } else if varname == "st2" {
                            uvChannel = 2
                        }
                    }
                } else if stInfoId == "UsdPrimvarReader_float2" {
                    let varname = stAttrs["inputs:varname"]?.stringValue
                    if varname == "st1" {
                        uvChannel = 1
                    } else if varname == "st2" {
                        uvChannel = 2
                    }
                }
            }
        }

        let scale = numbers(attrs["inputs:scale"])
        let bias = numbers(attrs["inputs:bias"])

        var cacheKey = filePath
        if let scale {
            cacheKey += ":s" + scale.map { String(Double($0)) }.joined(separator: ",")
        }
        if let bias {
            cacheKey += ":b" + bias.map { String(Double($0)) }.joined(separator: ",")
        }

        if let cached = textureCache[cacheKey] {
            return cached
        }

        let texture = loadTexture(filePath, attrs, transformAttrs)
        if let texture {
            if let scale {
                texture.userData["scale"] = scale
            }
            if let bias {
                texture.userData["bias"] = bias
            }
            if uvChannel != 0 {
                texture.channel = uvChannel
            }
            textureCache[cacheKey] = texture
        }
        return texture
    }

    private func stripAngleBrackets(_ value: String) -> String {
        value.replacingOccurrences(of: "<", with: "").replacingOccurrences(of: ">", with: "")
    }

    private func applyTextureTransforms(
        _ texture: Texture,
        _ attrs: [String: USDAFieldValue]?,
    ) {
        guard let attrs else { return }

        if let scale = numbers(attrs["inputs:scale"]), scale.count >= 2 {
            texture.repeat.set(scale[0], scale[1])
        }

        if let translation = numbers(attrs["inputs:translation"]), translation.count >= 2 {
            texture.offset.set(translation[0], translation[1])
        }

        if let rotation = finiteFloat(attrs["inputs:rotation"]) {
            texture.rotation = rotation * CGFloat.pi / 180
        }
    }

    private func loadTexture(
        _ filePath: String,
        _ textureAttrs: [String: USDAFieldValue]?,
        _ transformAttrs: [String: USDAFieldValue]?,
    ) -> Texture? {
        var cleanPath = filePath
        if cleanPath.hasPrefix("@") { cleanPath.removeFirst() }
        if cleanPath.hasSuffix("@") { cleanPath.removeLast() }

        let resolvedPath = resolveFilePath(cleanPath)
        var assetData = assets[resolvedPath]

        if assetData == nil {
            assetData = assets[cleanPath]
        }

        if assetData == nil {
            let baseName = cleanPath.components(separatedBy: "/").last ?? cleanPath
            for key in assets.keys.sorted() where key.hasSuffix(baseName) || key.hasSuffix("/" + baseName) {
                return createTextureFromData(
                    assets[key] as Any,
                    textureAttrs,
                    transformAttrs,
                )
            }

            if !basePath.isEmpty {
                return createTextureFromData(resolvedPath, textureAttrs, transformAttrs)
            }

            if manager != nil {
                return createTextureFromData(baseName, textureAttrs, transformAttrs)
            }

            return nil
        }

        return createTextureFromData(assetData as Any, textureAttrs, transformAttrs)
    }

    /// Creates a texture from raw data or a URL string.
    public func _createTextureFromData(
        _ data: Any,
        _ textureAttrs: [String: USDAFieldValue]? = nil,
        _ transformAttrs: [String: USDAFieldValue]? = nil,
    ) -> Texture? {
        createTextureFromData(data, textureAttrs, transformAttrs)
    }

    private func createTextureFromData(
        _ data: Any,
        _ textureAttrs: [String: USDAFieldValue]?,
        _ transformAttrs: [String: USDAFieldValue]?,
    ) -> Texture? {
        let texture = Texture()

        if let url = data as? String {
            let loader = imageLoader
            let task = Task { @MainActor in
                do {
                    let image = try await loader.loadImageAsync(url)
                    texture.image = image
                    if let textureAttrs {
                        texture.wrapS = self.getWrapMode(textureAttrs["inputs:wrapS"])
                        texture.wrapT = self.getWrapMode(textureAttrs["inputs:wrapT"])
                    }
                    self.applyTextureTransforms(texture, transformAttrs)
                    texture.needsUpdate = true
                } catch {
                    // The texture remains available without an image.
                }
            }
            texturePromises.append(task)
            return texture
        }

        let byteData: Data?
        if let data = data as? Data {
            byteData = data
        } else if let bytes = data as? [UInt8] {
            byteData = Data(bytes)
        } else {
            return nil
        }

        guard let byteData else { return nil }

        if let image = try? ImageLoader.decodeImageSource(data: byteData) {
            texture.image = image
            if let textureAttrs {
                texture.wrapS = getWrapMode(textureAttrs["inputs:wrapS"])
                texture.wrapT = getWrapMode(textureAttrs["inputs:wrapT"])
            }
            applyTextureTransforms(texture, transformAttrs)
            texture.needsUpdate = true
        }

        return texture
    }

    private func getWrapMode(_ wrapValue: USDAFieldValue?) -> TextureWrapping {
        if wrapValue?.stringValue == "repeat" { return RepeatWrapping }
        if wrapValue?.stringValue == "mirror" { return MirroredRepeatWrapping }
        if wrapValue?.stringValue == "clamp" { return ClampToEdgeWrapping }
        return RepeatWrapping
    }

    // MARK: - Skeletons and animation

    private func buildSkeleton(_ path: String) -> USDSkeletonData? {
        let attrs = getAttributes(path)

        guard let joints = strings(attrs["joints"]), !joints.isEmpty else {
            return nil
        }

        let rawBindTransforms = attrs["bindTransforms"]
        let rawRestTransforms = attrs["restTransforms"]

        let bindTransforms = flattenMatrixArray(rawBindTransforms, joints.count)
        let restTransforms = flattenMatrixArray(rawRestTransforms, joints.count)

        var bones: [Bone] = []
        var bonesByPath: [String: (bone: Bone, index: Int)] = [:]
        var boneInverses: [Matrix4] = []

        for index in 0..<joints.count {
            let jointPath = joints[index]
            let jointName = jointPath.components(separatedBy: "/").last ?? jointPath

            let bone = Bone()
            bone.name = jointName
            bones.append(bone)
            bonesByPath[jointPath] = (bone: bone, index: index)

            if let bindTransforms, bindTransforms.count >= (index + 1) * 16 {
                var bindMatrix = Matrix4()
                let offset = index * 16
                bindMatrix.set(
                    bindTransforms[offset],
                    bindTransforms[offset + 4],
                    bindTransforms[offset + 8],
                    bindTransforms[offset + 12],
                    bindTransforms[offset + 1],
                    bindTransforms[offset + 5],
                    bindTransforms[offset + 9],
                    bindTransforms[offset + 13],
                    bindTransforms[offset + 2],
                    bindTransforms[offset + 6],
                    bindTransforms[offset + 10],
                    bindTransforms[offset + 14],
                    bindTransforms[offset + 3],
                    bindTransforms[offset + 7],
                    bindTransforms[offset + 11],
                    bindTransforms[offset + 15],
                )
                var inverseBindMatrix = bindMatrix.clone()
                inverseBindMatrix.invert()
                boneInverses.append(inverseBindMatrix)
            } else {
                boneInverses.append(Matrix4())
            }
        }

        for index in 0..<joints.count {
            let jointsParts = joints[index].components(separatedBy: "/")
            if jointsParts.count > 1 {
                let parentPath = jointsParts.dropLast().joined(separator: "/")
                if let parentData = bonesByPath[parentPath] {
                    parentData.bone.add(bones[index])
                }
            }
        }

        if let restTransforms, restTransforms.count >= joints.count * 16 {
            for index in 0..<joints.count {
                var matrix = Matrix4()
                let offset = index * 16
                matrix.set(
                    restTransforms[offset],
                    restTransforms[offset + 4],
                    restTransforms[offset + 8],
                    restTransforms[offset + 12],
                    restTransforms[offset + 1],
                    restTransforms[offset + 5],
                    restTransforms[offset + 9],
                    restTransforms[offset + 13],
                    restTransforms[offset + 2],
                    restTransforms[offset + 6],
                    restTransforms[offset + 10],
                    restTransforms[offset + 14],
                    restTransforms[offset + 3],
                    restTransforms[offset + 7],
                    restTransforms[offset + 11],
                    restTransforms[offset + 15],
                )
                var position = Vector3()
                var quaternion = Quaternion()
                var scale = Vector3(1, 1, 1)
                matrix.decompose(&position, &quaternion, &scale)
                bones[index].position = position
                bones[index].quaternion = quaternion
                bones[index].scale = scale
            }
        }

        let rootBones = bones.filter { bone in
            guard let parent = bone.parent else { return true }
            return !(parent is Bone)
        }

        let animationSourceSpec = specsByPath[path + ".skel:animationSource"]
        var animationPath: String?
        if let targetPaths = animationSourceSpec?.fields.targetPaths,
            let first = targetPaths.first, !first.isEmpty
        {
            animationPath = first
        }

        return USDSkeletonData(
            skeleton: Skeleton(bones, boneInverses),
            joints: joints,
            rootBones: rootBones,
            animationPath: animationPath,
            path: path,
        )
    }

    private func bindSkeletons() {
        for meshData in skinnedMeshes {
            let mesh = meshData.mesh
            var skeletonData: USDSkeletonData?

            if let skeletonPath = meshData.skeletonPath,
                let data = skeletons[skeletonPath]
            {
                skeletonData = data
            }

            if skeletonData == nil, let skeletonPath = meshData.skeletonPath {
                for key in skeletons.keys.sorted() {
                    if skeletonPath.contains(key) || key.contains(skeletonPath) {
                        skeletonData = skeletons[key]
                        break
                    }
                }
            }

            if skeletonData == nil, let key = skeletons.keys.sorted().first {
                skeletonData = skeletons[key]
            }

            guard let skeletonData else { continue }

            let skeleton = skeletonData.skeleton
            let rootBones = skeletonData.rootBones
            let joints = skeletonData.joints

            if let localJoints = meshData.localJoints, !localJoints.isEmpty {
                if let skinIndex = mesh.geometry.attributes["skinIndex"] as? BufferAttribute {
                    var localToGlobal = [Int](repeating: 0, count: localJoints.count)
                    for index in 0..<localJoints.count {
                        let jointName = localJoints[index]
                        if let globalIndex = joints.firstIndex(of: jointName) {
                            localToGlobal[index] = globalIndex
                        } else {
                            localToGlobal[index] = 0
                        }
                    }

                    let array = skinIndex.array
                    for index in 0..<array.length {
                        let localIndex = Int(array[index])
                        if localIndex >= 0, localIndex < localToGlobal.count {
                            array[index] = CGFloat(localToGlobal[localIndex])
                        }
                    }
                }
            }

            for rootBone in rootBones {
                mesh.add(rootBone)
            }

            var bindMatrix = Matrix4()
            if let transform = meshData.geomBindTransform, transform.count == 16 {
                bindMatrix.set(
                    transform[0],
                    transform[4],
                    transform[8],
                    transform[12],
                    transform[1],
                    transform[5],
                    transform[9],
                    transform[13],
                    transform[2],
                    transform[6],
                    transform[10],
                    transform[14],
                    transform[3],
                    transform[7],
                    transform[11],
                    transform[15],
                )
            }

            mesh.bind(skeleton, bindMatrix)
        }
    }

    private func buildAnimations() -> [Any] {
        var animations: [Any] = []

        for path in specsByPath.keys.sorted() {
            guard let spec = specsByPath[path] else { continue }
            guard spec.specType == .prim, spec.fields.typeName == "SkelAnimation" else {
                continue
            }
            if let clip = buildAnimationClip(path) {
                animations.append(clip)
            }
        }

        let transformTracks = buildTransformAnimations()
        if !transformTracks.isEmpty {
            animations.append(AnimationClip("TransformAnimation", -1, transformTracks))
        }

        return animations
    }

    private func buildTransformAnimations() -> [KeyframeTrack] {
        var tracks: [KeyframeTrack] = []

        for path in specsByPath.keys.sorted() {
            guard let spec = specsByPath[path], spec.specType == .prim else { continue }
            let typeName = spec.fields.typeName
            guard typeName == "Xform" || typeName == "Scope" || typeName == "Mesh" else {
                continue
            }

            let objectName = path.components(separatedBy: "/").last ?? path

            let orientPath = path + ".xformOp:orient"
            if let orientSpec = specsByPath[orientPath],
                let timeSamples = orientSpec.fields.timeSamples
            {
                var keyframeTimes: [CGFloat] = []
                var keyframeValues: [CGFloat] = []
                for index in 0..<timeSamples.times.count {
                    guard index < timeSamples.values.count,
                        let q = numbers(timeSamples.values[index]), q.count >= 4
                    else {
                        continue
                    }
                    keyframeTimes.append(CGFloat(timeSamples.times[index] / fps))
                    keyframeValues.append(contentsOf: [q[0], q[1], q[2], q[3]])
                }
                if !keyframeTimes.isEmpty {
                    tracks.append(
                        QuaternionKeyframeTrack(
                            objectName + ".quaternion",
                            keyframeTimes,
                            keyframeValues,
                        )
                    )
                }
            }

            let rotateXYZPath = path + ".xformOp:rotateXYZ"
            if let rotateSpec = specsByPath[rotateXYZPath],
                let timeSamples = rotateSpec.fields.timeSamples
            {
                var keyframeTimes: [CGFloat] = []
                var keyframeValues: [CGFloat] = []
                for index in 0..<timeSamples.times.count {
                    guard index < timeSamples.values.count,
                        let r = numbers(timeSamples.values[index]), r.count >= 3
                    else {
                        continue
                    }
                    keyframeTimes.append(CGFloat(timeSamples.times[index] / fps))
                    let euler = Euler(
                        r[0] * CGFloat.pi / 180,
                        r[1] * CGFloat.pi / 180,
                        r[2] * CGFloat.pi / 180,
                        .zyx,
                    )
                    var quaternion = Quaternion()
                    quaternion.setFromEuler(euler)
                    keyframeValues.append(
                        contentsOf: [quaternion.x, quaternion.y, quaternion.z, quaternion.w]
                    )
                }
                if !keyframeTimes.isEmpty {
                    tracks.append(
                        QuaternionKeyframeTrack(
                            objectName + ".quaternion",
                            keyframeTimes,
                            keyframeValues,
                        )
                    )
                }
            }

            let translatePath = path + ".xformOp:translate"
            if let translateSpec = specsByPath[translatePath],
                let timeSamples = translateSpec.fields.timeSamples
            {
                var keyframeTimes: [CGFloat] = []
                var keyframeValues: [CGFloat] = []
                for index in 0..<timeSamples.times.count {
                    guard index < timeSamples.values.count,
                        let t = numbers(timeSamples.values[index]), t.count >= 3
                    else {
                        continue
                    }
                    keyframeTimes.append(CGFloat(timeSamples.times[index] / fps))
                    keyframeValues.append(contentsOf: [t[0], t[1], t[2]])
                }
                if !keyframeTimes.isEmpty {
                    tracks.append(
                        VectorKeyframeTrack(
                            objectName + ".position",
                            keyframeTimes,
                            keyframeValues,
                        )
                    )
                }
            }

            let scalePath = path + ".xformOp:scale"
            if let scaleSpec = specsByPath[scalePath],
                let timeSamples = scaleSpec.fields.timeSamples
            {
                var keyframeTimes: [CGFloat] = []
                var keyframeValues: [CGFloat] = []
                for index in 0..<timeSamples.times.count {
                    guard index < timeSamples.values.count,
                        let s = numbers(timeSamples.values[index]), !s.isEmpty
                    else {
                        continue
                    }
                    let values: [CGFloat]
                    if s.count >= 3 {
                        values = [s[0], s[1], s[2]]
                    } else {
                        values = [s[0], s[0], s[0]]
                    }
                    keyframeTimes.append(CGFloat(timeSamples.times[index] / fps))
                    keyframeValues.append(contentsOf: values)
                }
                if !keyframeTimes.isEmpty {
                    tracks.append(
                        VectorKeyframeTrack(
                            objectName + ".scale",
                            keyframeTimes,
                            keyframeValues,
                        )
                    )
                }
            }

            if let attrMap = attributesByPrimPath[path] {
                for prop in attrMap.keys.sorted() where prop.hasPrefix("xformOp:transform") {
                    let transformPath = path + "." + prop
                    guard let transformSpec = specsByPath[transformPath],
                        let timeSamples = transformSpec.fields.timeSamples
                    else {
                        continue
                    }

                    var positionTimes: [CGFloat] = []
                    var positionValues: [CGFloat] = []
                    var quaternionTimes: [CGFloat] = []
                    var quaternionValues: [CGFloat] = []
                    var scaleTimes: [CGFloat] = []
                    var scaleValues: [CGFloat] = []

                    for index in 0..<timeSamples.times.count {
                        guard index < timeSamples.values.count,
                            let m = numbers(timeSamples.values[index]),
                            m.count >= 16
                        else {
                            continue
                        }
                        let time = CGFloat(timeSamples.times[index] / fps)
                        var matrix = Matrix4()
                        matrix.set(
                            m[0],
                            m[4],
                            m[8],
                            m[12],
                            m[1],
                            m[5],
                            m[9],
                            m[13],
                            m[2],
                            m[6],
                            m[10],
                            m[14],
                            m[3],
                            m[7],
                            m[11],
                            m[15],
                        )
                        var position = Vector3()
                        var quaternion = Quaternion()
                        var scale = Vector3(1, 1, 1)
                        matrix.decompose(&position, &quaternion, &scale)

                        positionTimes.append(time)
                        positionValues.append(
                            contentsOf: [position.x, position.y, position.z]
                        )
                        quaternionTimes.append(time)
                        quaternionValues.append(
                            contentsOf: [
                                quaternion.x,
                                quaternion.y,
                                quaternion.z,
                                quaternion.w,
                            ]
                        )
                        scaleTimes.append(time)
                        scaleValues.append(contentsOf: [scale.x, scale.y, scale.z])
                    }

                    if !positionTimes.isEmpty {
                        tracks.append(
                            VectorKeyframeTrack(
                                objectName + ".position",
                                positionTimes,
                                positionValues,
                            )
                        )
                        tracks.append(
                            QuaternionKeyframeTrack(
                                objectName + ".quaternion",
                                quaternionTimes,
                                quaternionValues,
                            )
                        )
                        tracks.append(
                            VectorKeyframeTrack(
                                objectName + ".scale",
                                scaleTimes,
                                scaleValues,
                            )
                        )
                    }

                    break
                }
            }
        }

        return tracks
    }

    private func buildAnimationClip(_ path: String) -> AnimationClip? {
        let attrs = getAttributes(path)
        guard let joints = strings(attrs["joints"]), !joints.isEmpty else { return nil }

        var tracks: [KeyframeTrack] = []

        if let rotationsAttr = getTimeSampledAttribute(path, "rotations") {
            for jointIndex in 0..<joints.count {
                let jointName =
                    joints[jointIndex].components(separatedBy: "/").last
                    ?? joints[jointIndex]
                var keyframeTimes: [CGFloat] = []
                var keyframeValues: [CGFloat] = []
                for timeIndex in 0..<rotationsAttr.times.count {
                    guard timeIndex < rotationsAttr.values.count,
                        let quatData = numbers(rotationsAttr.values[timeIndex]),
                        quatData.count >= (jointIndex + 1) * 4
                    else {
                        continue
                    }
                    keyframeTimes.append(CGFloat(rotationsAttr.times[timeIndex] / fps))
                    let offset = jointIndex * 4
                    keyframeValues.append(
                        contentsOf: [
                            quatData[offset],
                            quatData[offset + 1],
                            quatData[offset + 2],
                            quatData[offset + 3],
                        ]
                    )
                }
                if !keyframeTimes.isEmpty {
                    tracks.append(
                        QuaternionKeyframeTrack(
                            jointName + ".quaternion",
                            keyframeTimes,
                            keyframeValues,
                        )
                    )
                }
            }
        }

        if let translationsAttr = getTimeSampledAttribute(path, "translations") {
            for jointIndex in 0..<joints.count {
                let jointName =
                    joints[jointIndex].components(separatedBy: "/").last
                    ?? joints[jointIndex]
                var keyframeTimes: [CGFloat] = []
                var keyframeValues: [CGFloat] = []
                for timeIndex in 0..<translationsAttr.times.count {
                    guard timeIndex < translationsAttr.values.count,
                        let translationData = numbers(translationsAttr.values[timeIndex]),
                        translationData.count >= (jointIndex + 1) * 3
                    else {
                        continue
                    }
                    keyframeTimes.append(CGFloat(translationsAttr.times[timeIndex] / fps))
                    let offset = jointIndex * 3
                    keyframeValues.append(
                        contentsOf: [
                            translationData[offset],
                            translationData[offset + 1],
                            translationData[offset + 2],
                        ]
                    )
                }
                if !keyframeTimes.isEmpty {
                    tracks.append(
                        VectorKeyframeTrack(
                            jointName + ".position",
                            keyframeTimes,
                            keyframeValues,
                        )
                    )
                }
            }
        }

        if let scalesAttr = getTimeSampledAttribute(path, "scales") {
            for jointIndex in 0..<joints.count {
                let jointName =
                    joints[jointIndex].components(separatedBy: "/").last
                    ?? joints[jointIndex]
                var keyframeTimes: [CGFloat] = []
                var keyframeValues: [CGFloat] = []
                for timeIndex in 0..<scalesAttr.times.count {
                    guard timeIndex < scalesAttr.values.count,
                        let scaleData = numbers(scalesAttr.values[timeIndex]),
                        scaleData.count >= (jointIndex + 1) * 3
                    else {
                        continue
                    }
                    keyframeTimes.append(CGFloat(scalesAttr.times[timeIndex] / fps))
                    let offset = jointIndex * 3
                    keyframeValues.append(
                        contentsOf: [
                            scaleData[offset],
                            scaleData[offset + 1],
                            scaleData[offset + 2],
                        ]
                    )
                }
                if !keyframeTimes.isEmpty {
                    tracks.append(
                        VectorKeyframeTrack(
                            jointName + ".scale",
                            keyframeTimes,
                            keyframeValues,
                        )
                    )
                }
            }
        }

        if tracks.isEmpty { return nil }

        let clipName = path.components(separatedBy: "/").last ?? path
        return AnimationClip(clipName, -1, tracks)
    }

    private func getTimeSampledAttribute(
        _ primPath: String,
        _ attrName: String,
    ) -> USDATimeSamples? {
        let attrPath = primPath + "." + attrName
        guard let attrSpec = specsByPath[attrPath],
            let timeSamples = attrSpec.fields.timeSamples,
            !timeSamples.times.isEmpty
        else {
            return nil
        }
        return timeSamples
    }

    private func flattenMatrixArray(
        _ matrices: USDAFieldValue?,
        _ numMatrices: Int,
    ) -> [CGFloat]? {
        guard let matrices, matrices.isDefined else { return nil }

        guard case .array(let items) = matrices, !items.isEmpty else { return nil }

        if case .number = items[0] {
            var result: [CGFloat] = []
            for item in items {
                flattenNumbers(item, into: &result)
            }
            return result
        }

        if case .string(let string) = items[0], Double(string) != nil {
            var result: [CGFloat] = []
            for item in items {
                flattenNumbers(item, into: &result)
            }
            return result
        }

        if case .array(let firstMatrix) = items[0], firstMatrix.count == 16,
            items.count == numMatrices
        {
            var result: [CGFloat] = []
            for item in items {
                flattenNumbers(item, into: &result)
            }
            return result
        }

        var flatArray: [CGFloat] = []
        flatArray.reserveCapacity(numMatrices * 16)
        for matrixIndex in 0..<numMatrices {
            for row in 0..<4 {
                let index = matrixIndex * 4 + row
                if index < items.count, case .array(let rowData) = items[index],
                    rowData.count == 4
                {
                    for item in rowData {
                        flattenNumbers(item, into: &flatArray)
                    }
                } else {
                    flatArray.append(row == 0 ? 1 : 0)
                    flatArray.append(row == 1 ? 1 : 0)
                    flatArray.append(row == 2 ? 1 : 0)
                    flatArray.append(row == 3 ? 1 : 0)
                }
            }
        }
        return flatArray
    }
}
