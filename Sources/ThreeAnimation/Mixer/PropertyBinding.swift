import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A reference list of property bindings owned by an `AnimationObjectGroup`.
///
/// The list stays live while subscribed: entries added or moved by the group
/// are reflected through the same list instance.
@MainActor
public final class PropertyBindingList {
    var items: [PropertyBinding?]

    init(items: [PropertyBinding?]) {
        self.items = items
    }

    /// The number of object slots in the list, including cached objects.
    public var count: Int {
        items.count
    }

    /// Whether the list contains no object slots.
    public var isEmpty: Bool {
        items.isEmpty
    }

    /// Returns the binding for the object slot at the given index.
    public subscript(index: Int) -> PropertyBinding? {
        items[index]
    }
}

/// A target that can read and write animated values for a property path.
@MainActor
public protocol PropertyBindingTarget: AnyObject {
    /// The property path.
    var path: String { get }

    /// The parsed property path.
    var parsedPath: PropertyBinding.ParsedPath { get }

    /// The root node for this binding.
    var rootNode: any AnimationRoot { get }

    /// Reads the current values into the buffer at the given offset.
    func getValue(_ buffer: inout [CGFloat], _ offset: Int)

    /// Writes the values from the buffer at the given offset.
    func setValue(_ buffer: [CGFloat], _ offset: Int)

    /// Resolves the target property.
    func bind()

    /// Releases the target property.
    func unbind()
}

/// Holds a reference to a real property in the scene graph, used internally by
/// the animation mixer.
///
/// Swift has no dynamic property lookup, so bindings resolve a typed set of
/// known `Object3D`, `Material`, skeleton, and morph-target properties from
/// Three.js path strings. Arbitrary JavaScript property names are not supported.
///
/// ```js
/// const binding = new THREE.PropertyBinding( mesh, '.material.opacity' );
/// binding.bind();
/// binding.setValue( [ 0.5 ], 0 );
/// ```
///
/// ```swift
/// let binding = PropertyBinding(mesh, ".material.opacity")
/// binding.bind()
/// binding.setValue([0.5], 0)
/// ```
@MainActor
public final class PropertyBinding: PropertyBindingTarget {
    /// How a binding reads and writes a value.
    public enum BindingType: Int, Sendable, Hashable {
        case direct = 0
        case entireArray = 1
        case arrayElement = 2
        case hasFromToArray = 3
    }

    /// Which invalidation flag is raised after writing a value.
    public enum Versioning: Int, Sendable, Hashable {
        case none = 0
        case needsUpdate = 1
        case matrixWorldNeedsUpdate = 2
    }

    /// A parsed track name.
    @ThreeMemberwiseInit
    public struct ParsedPath: Sendable, Equatable, Hashable {
        /// The node name, or `nil` for the root node.
        @ThreeInit(default: nil)
        public var nodeName: String?

        /// The intermediate object name, such as `material`, `materials`, or `bones`.
        @ThreeInit(default: nil)
        public var objectName: String?

        /// The object index or name.
        @ThreeInit(default: nil)
        public var objectIndex: String?

        /// The property name.
        public var propertyName: String

        /// The property index or component name.
        @ThreeInit(default: nil)
        public var propertyIndex: String?
    }

    /// The property path.
    public let path: String

    /// The parsed property path.
    public let parsedPath: ParsedPath

    /// The object that owns the animated property.
    public var node: Object3D?

    /// The root node.
    public let rootNode: any AnimationRoot

    /// The resolved object owning the property, when a binding is active.
    public internal(set) var targetObject: AnyObject?

    /// How the bound property is accessed.
    public internal(set) var bindingType: BindingType = .direct

    /// Which invalidation flag is raised after writing a value.
    public internal(set) var versioning: Versioning = .none

    /// The resolved property name, when the property is bound directly.
    public internal(set) var propertyName: String?

    private var toArrayGetter: ((inout [CGFloat], Int) -> Void)?
    private var arrayGetter: ((inout [CGFloat], Int) -> Void)?
    private var directGetter: ((inout [CGFloat], Int) -> Void)?
    private var arraySetter: (([CGFloat], Int) -> Void)?
    private var directSetter: (([CGFloat], Int) -> Void)?

    /// Creates a new property binding.
    public init(
        _ rootNode: any AnimationRoot,
        _ path: String,
        _ parsedPath: ParsedPath? = nil,
    ) {
        self.path = path
        if let parsedPath {
            self.parsedPath = parsedPath
        } else {
            do {
                self.parsedPath = try PropertyBinding.parseTrackName(path)
            } catch let error as AnimationError {
                fatalError(error.message)
            } catch {
                fatalError("THREE.PropertyBinding: Cannot parse trackName: \(path)")
            }
        }
        self.rootNode = rootNode
        if let object = rootNode as? Object3D {
            self.node = PropertyBinding.findNode(object, self.parsedPath.nodeName)
        } else {
            self.node = nil
        }
    }

    /// Creates a property binding or composite binding for the given root.
    public static func create(
        _ root: any AnimationRoot,
        _ path: String,
        _ parsedPath: ParsedPath? = nil,
    ) -> any PropertyBindingTarget {
        if let group = root as? AnimationObjectGroup {
            return Composite(group, path, parsedPath)
        }
        return PropertyBinding(root, path, parsedPath)
    }

    /// Replaces whitespace with underscores and strips reserved characters.
    public static func sanitizeNodeName(_ name: String) -> String {
        name
            .replacingOccurrences(of: "\\s", with: "_", options: .regularExpression)
            .replacingOccurrences(of: "[\\[\\]\\.:\\/]", with: "", options: .regularExpression)
    }

    /// Parses a Three.js track name into its path components.
    public static func parseTrackName(_ trackName: String) throws -> ParsedPath {
        let reserved = #"\[\]\.:\/"#
        let wordChar = "[^" + reserved + "]"
        let wordCharOrDot = "[^" + reserved.replacingOccurrences(of: #"\."#, with: "") + "]"
        let directory = "((?:" + wordChar + "+[\\/:])*)"
        let node = "(" + wordCharOrDot + "+)?"
        let object = "(?:\\.(" + wordChar + "+)(?:\\[(.+)\\])?)?"
        let property = "\\.(" + wordChar + "+)(?:\\[(.+)\\])?"
        let pattern = "^" + directory + node + object + property + "$"

        guard let regex = try? NSRegularExpression(pattern: pattern),
            let match = regex.firstMatch(in: trackName, range: NSRange(trackName.startIndex..., in: trackName))
        else {
            throw AnimationError("THREE.PropertyBinding: Cannot parse trackName: \(trackName)")
        }

        func group(_ index: Int) -> String? {
            let range = match.range(at: index)
            guard range.location != NSNotFound, let swiftRange = Range(range, in: trackName) else {
                return nil
            }
            return String(trackName[swiftRange])
        }

        var nodeName = group(2)
        var objectName = group(3)
        let objectIndex = group(4)
        guard let propertyName = group(5), !propertyName.isEmpty else {
            throw AnimationError("THREE.PropertyBinding: can not parse propertyName from trackName: \(trackName)")
        }
        let propertyIndex = group(6)

        if let node = nodeName, let lastDot = node.lastIndex(of: ".") {
            let candidate = String(node[node.index(after: lastDot)...])
            if supportedObjectNames.contains(candidate) {
                nodeName = String(node[..<lastDot])
                objectName = candidate
            }
        }

        return ParsedPath(
            nodeName: nodeName,
            objectName: objectName,
            objectIndex: objectIndex,
            propertyName: propertyName,
            propertyIndex: propertyIndex,
        )
    }

    private static let supportedObjectNames: Set<String> = ["material", "materials", "bones", "map"]

    /// Searches for a node in the hierarchy of the given root object.
    public static func findNode(_ root: Object3D, _ nodeName: String?) -> Object3D? {
        guard let nodeName else { return root }
        if nodeName.isEmpty || nodeName == "." || nodeName == "-1" || nodeName == root.name || nodeName == root.uuid {
            return root
        }

        if let skinned = root as? SkinnedMesh, let bone = skinned.skeleton.getBoneByName(nodeName) {
            return bone
        }

        func search(_ children: [Object3D]) -> Object3D? {
            for child in children {
                if child.name == nodeName || child.uuid == nodeName {
                    return child
                }
                if let found = search(child.children) {
                    return found
                }
            }
            return nil
        }

        return search(root.children)
    }

    /// Reads the current value into the buffer.
    public func getValue(_ buffer: inout [CGFloat], _ offset: Int) {
        if !isBound {
            bind()
        }
        switch bindingType {
        case .direct:
            directGetter?(&buffer, offset)
        case .entireArray:
            arrayGetter?(&buffer, offset)
        case .arrayElement:
            arrayGetter?(&buffer, offset)
        case .hasFromToArray:
            toArrayGetter?(&buffer, offset)
        }
    }

    /// Writes the value from the buffer.
    public func setValue(_ buffer: [CGFloat], _ offset: Int) {
        if !isBound {
            bind()
        }
        switch bindingType {
        case .direct:
            directSetter?(buffer, offset)
        case .entireArray:
            arraySetter?(buffer, offset)
        case .arrayElement:
            arraySetter?(buffer, offset)
        case .hasFromToArray:
            arraySetter?(buffer, offset)
        }
        switch versioning {
        case .none:
            break
        case .needsUpdate:
            if let material = targetObject as? Material {
                material.needsUpdate = true
            }
        case .matrixWorldNeedsUpdate:
            if let object = targetObject as? Object3D {
                object.matrixWorldNeedsUpdate = true
            }
        }
    }

    private var isBound = false

    /// Resolves the target property and prepares its accessors.
    public func bind() {
        isBound = true
        targetObject = nil
        bindingType = .direct
        versioning = .none
        propertyName = nil
        toArrayGetter = nil
        arrayGetter = nil
        directGetter = nil
        arraySetter = nil
        directSetter = nil

        guard let rootObject = rootNode as? Object3D else { return }
        var targetNode = node
        if targetNode == nil {
            targetNode = PropertyBinding.findNode(rootObject, parsedPath.nodeName)
            node = targetNode
        }
        guard let targetNode else { return }

        let objectName = parsedPath.objectName
        let property = parsedPath.propertyName
        let propertyIndex = parsedPath.propertyIndex

        if let objectName {
            switch objectName {
            case "materials":
                guard let array = PropertyBinding.materialArray(for: targetNode),
                    let indexString = parsedPath.objectIndex,
                    let material = PropertyBinding.resolveMaterial(array, indexString),
                    bindMaterial(material, property, component: propertyIndex)
                else { return }
                targetObject = material
                versioning = .needsUpdate
                return
            case "bones":
                guard let skinned = targetNode as? SkinnedMesh,
                    let indexString = parsedPath.objectIndex,
                    let bone = PropertyBinding.resolveBone(skinned.skeleton.bones, indexString)
                else { return }
                _ = bindObjectProperty(node: bone, propertyName: property, propertyIndex: propertyIndex)
                targetObject = bone
                versioning = .matrixWorldNeedsUpdate
                return
            case "map":
                return
            case "material":
                let material: Material?
                if let indexString = parsedPath.objectIndex {
                    guard let array = PropertyBinding.materialArray(for: targetNode),
                        let resolved = PropertyBinding.resolveMaterial(array, indexString)
                    else { return }
                    material = resolved
                } else {
                    guard let resolved = PropertyBinding.material(for: targetNode) else { return }
                    material = resolved
                }
                guard let material, bindMaterial(material, property, component: propertyIndex) else {
                    return
                }
                targetObject = material
                versioning = .needsUpdate
                return
            default:
                return
            }
        }

        if let propertyIndex, property == "material" {
            guard let material = PropertyBinding.material(for: targetNode),
                bindMaterial(material, propertyIndex, component: nil)
            else { return }
            targetObject = targetNode
            versioning = .matrixWorldNeedsUpdate
            return
        }

        if let propertyIndex, property == "morphTargetInfluences" {
            if bindMorphTargetInfluence(node: targetNode, indexString: propertyIndex) {
                targetObject = targetNode
                versioning = .matrixWorldNeedsUpdate
            }
            return
        }

        if bindObjectProperty(node: targetNode, propertyName: property, propertyIndex: propertyIndex) {
            targetObject = targetNode
            versioning = .matrixWorldNeedsUpdate
            return
        }

        if let material = PropertyBinding.material(for: targetNode),
            bindMaterial(material, property, component: propertyIndex)
        {
            targetObject = material
            versioning = .needsUpdate
        }
    }

    /// Releases the bound property.
    public func unbind() {
        node = nil
        isBound = false
        targetObject = nil
        bindingType = .direct
        versioning = .none
        toArrayGetter = nil
        arrayGetter = nil
        directGetter = nil
        arraySetter = nil
        directSetter = nil
    }

    private func bindObjectProperty(node: Object3D, propertyName: String, propertyIndex: String?) -> Bool {
        switch propertyName {
        case "position", "scale", "up":
            if let propertyIndex {
                guard let component = componentIndex(propertyIndex, names: ["x", "y", "z"]) else { return false }
                bindingType = .arrayElement
                arrayGetter = { buffer, offset in
                    let vector = PropertyBinding.readVector(node, propertyName)
                    buffer.ensureSize(offset + 1)
                    buffer[offset] = PropertyBinding.component(vector, component)
                }
                arraySetter = { buffer, offset in
                    var vector = PropertyBinding.readVector(node, propertyName)
                    PropertyBinding.setComponent(&vector, component, buffer[offset])
                    PropertyBinding.writeVector(node, propertyName, vector)
                }
            } else {
                bindingType = .hasFromToArray
                toArrayGetter = { buffer, offset in
                    let array = PropertyBinding.readVector(node, propertyName).toArray()
                    buffer.ensureSize(offset + array.count)
                    for component in array.indices {
                        buffer[offset + component] = array[component]
                    }
                }
                arraySetter = { buffer, offset in
                    var vector = PropertyBinding.readVector(node, propertyName)
                    vector.fromArray(buffer, offset)
                    PropertyBinding.writeVector(node, propertyName, vector)
                }
            }
            return true

        case "rotation":
            if let propertyIndex {
                guard let component = componentIndex(propertyIndex, names: ["x", "y", "z"]) else { return false }
                bindingType = .arrayElement
                arrayGetter = { buffer, offset in
                    let euler = node.rotation
                    buffer.ensureSize(offset + 1)
                    buffer[offset] = PropertyBinding.component(euler, component)
                }
                arraySetter = { buffer, offset in
                    var euler = node.rotation
                    PropertyBinding.setEulerComponent(&euler, component, buffer[offset])
                    node.rotation = euler
                }
            } else {
                bindingType = .hasFromToArray
                toArrayGetter = { buffer, offset in
                    let euler = node.rotation
                    buffer.ensureSize(offset + 3)
                    buffer[offset] = euler.x
                    buffer[offset + 1] = euler.y
                    buffer[offset + 2] = euler.z
                }
                arraySetter = { buffer, offset in
                    let order = node.rotation.order
                    node.rotation = Euler(buffer[offset], buffer[offset + 1], buffer[offset + 2], order)
                }
            }
            return true

        case "quaternion":
            if let propertyIndex {
                guard let component = componentIndex(propertyIndex, names: ["x", "y", "z", "w"]) else { return false }
                bindingType = .arrayElement
                arrayGetter = { buffer, offset in
                    let quaternion = node.quaternion
                    buffer.ensureSize(offset + 1)
                    buffer[offset] = PropertyBinding.quaternionComponent(quaternion, component)
                }
                arraySetter = { buffer, offset in
                    var quaternion = node.quaternion
                    self.setQuaternionComponent(&quaternion, component, buffer[offset])
                    node.quaternion = quaternion
                }
            } else {
                bindingType = .hasFromToArray
                toArrayGetter = { buffer, offset in
                    let array = node.quaternion.toArray()
                    buffer.ensureSize(offset + 4)
                    for component in array.indices {
                        buffer[offset + component] = array[component]
                    }
                }
                arraySetter = { buffer, offset in
                    var quaternion = node.quaternion
                    quaternion.fromArray(buffer, offset)
                    node.quaternion = quaternion
                }
            }
            return true

        case "visible", "castShadow", "receiveShadow", "frustumCulled",
            "matrixAutoUpdate", "matrixWorldAutoUpdate", "matrixWorldNeedsUpdate":
            bindingType = .direct
            self.propertyName = propertyName
            directGetter = { buffer, offset in
                buffer.ensureSize(offset + 1)
                buffer[offset] = PropertyBinding.readBool(node, propertyName) ? 1 : 0
            }
            directSetter = { buffer, offset in
                PropertyBinding.writeBool(node, propertyName, buffer[offset] != 0)
            }
            return true

        case "renderOrder":
            bindingType = .direct
            self.propertyName = propertyName
            directGetter = { buffer, offset in
                buffer.ensureSize(offset + 1)
                buffer[offset] = CGFloat(node.renderOrder)
            }
            directSetter = { buffer, offset in
                node.renderOrder = Int(buffer[offset])
            }
            return true

        default:
            return false
        }
    }

    private func bindMorphTargetInfluence(node: Object3D, indexString: String) -> Bool {
        if let mesh = node as? Mesh {
            return bindMorphTargetInfluence(
                dictionary: mesh.morphTargetDictionary,
                influences: { mesh.morphTargetInfluences },
                setInfluences: { mesh.morphTargetInfluences = $0 },
                indexString: indexString,
            )
        }
        if let points = node as? Points {
            return bindMorphTargetInfluence(
                dictionary: points.morphTargetDictionary,
                influences: { points.morphTargetInfluences },
                setInfluences: { points.morphTargetInfluences = $0 },
                indexString: indexString,
            )
        }
        if let line = node as? Line {
            return bindMorphTargetInfluence(
                dictionary: line.morphTargetDictionary,
                influences: { line.morphTargetInfluences },
                setInfluences: { line.morphTargetInfluences = $0 },
                indexString: indexString,
            )
        }
        return false
    }

    private func bindMorphTargetInfluence(
        dictionary: [String: Int]?,
        influences: @escaping () -> [CGFloat]?,
        setInfluences: @escaping ([CGFloat]?) -> Void,
        indexString: String,
    ) -> Bool {
        let resolvedIndex: Int
        if let named = dictionary?[indexString] {
            resolvedIndex = named
        } else if let numeric = Int(indexString) {
            resolvedIndex = numeric
        } else {
            return false
        }
        bindingType = .arrayElement
        propertyName = "morphTargetInfluences"
        arrayGetter = { buffer, offset in
            buffer.ensureSize(offset + 1)
            if let influences = influences(), resolvedIndex < influences.count {
                buffer[offset] = influences[resolvedIndex]
            } else {
                buffer[offset] = 0
            }
        }
        arraySetter = { buffer, offset in
            var current = influences() ?? []
            if resolvedIndex >= current.count {
                current.append(contentsOf: repeatElement(0, count: resolvedIndex - current.count + 1))
            }
            current[resolvedIndex] = buffer[offset]
            setInfluences(current)
        }
        return true
    }

    private func bindMaterial(_ material: Material?, _ propertyName: String, component: String?) -> Bool {
        guard let material else { return false }

        switch propertyName {
        case "opacity":
            return bindFloat(material, \.opacity)
        case "alphaTest":
            return bindFloat(material, \.alphaTest)
        case "blendAlpha":
            return bindFloat(material, \.blendAlpha)
        case "polygonOffsetFactor":
            return bindFloat(material, \.polygonOffsetFactor)
        case "polygonOffsetUnits":
            return bindFloat(material, \.polygonOffsetUnits)
        case "transparent":
            return bindBool(material, \.transparent)
        case "alphaHash":
            return bindBool(material, \.alphaHash)
        case "depthTest":
            return bindBool(material, \.depthTest)
        case "depthWrite":
            return bindBool(material, \.depthWrite)
        case "clipIntersection":
            return bindBool(material, \.clipIntersection)
        case "clipShadows":
            return bindBool(material, \.clipShadows)
        case "colorWrite":
            return bindBool(material, \.colorWrite)
        case "polygonOffset":
            return bindBool(material, \.polygonOffset)
        case "dithering":
            return bindBool(material, \.dithering)
        case "alphaToCoverage":
            return bindBool(material, \.alphaToCoverage)
        case "premultipliedAlpha":
            return bindBool(material, \.premultipliedAlpha)
        case "forceSinglePass":
            return bindBool(material, \.forceSinglePass)
        case "visible":
            return bindBool(material, \.visible)
        case "toneMapped":
            return bindBool(material, \.toneMapped)
        case "vertexColors":
            return bindBool(material, \.vertexColors)
        case "color":
            if let m = material as? MeshPhysicalMaterial { return bindColor(m, \.color, component: component) }
            if let m = material as? MeshStandardMaterial { return bindColor(m, \.color, component: component) }
            if let m = material as? MeshBasicMaterial { return bindColor(m, \.color, component: component) }
            if let m = material as? MeshLambertMaterial { return bindColor(m, \.color, component: component) }
            if let m = material as? MeshPhongMaterial { return bindColor(m, \.color, component: component) }
            if let m = material as? MeshToonMaterial { return bindColor(m, \.color, component: component) }
            if let m = material as? PointsMaterial { return bindColor(m, \.color, component: component) }
            if let m = material as? LineBasicMaterial { return bindColor(m, \.color, component: component) }
            if let m = material as? SpriteMaterial { return bindColor(m, \.color, component: component) }
            return false
        case "emissive":
            if let m = material as? MeshStandardMaterial { return bindColor(m, \.emissive, component: component) }
            if let m = material as? MeshLambertMaterial { return bindColor(m, \.emissive, component: component) }
            if let m = material as? MeshPhongMaterial { return bindColor(m, \.emissive, component: component) }
            if let m = material as? MeshToonMaterial { return bindColor(m, \.emissive, component: component) }
            return false
        case "emissiveIntensity":
            if let m = material as? MeshStandardMaterial { return bindFloat(m, \.emissiveIntensity) }
            if let m = material as? MeshLambertMaterial { return bindFloat(m, \.emissiveIntensity) }
            if let m = material as? MeshPhongMaterial { return bindFloat(m, \.emissiveIntensity) }
            if let m = material as? MeshToonMaterial { return bindFloat(m, \.emissiveIntensity) }
            return false
        case "roughness":
            if let m = material as? MeshStandardMaterial { return bindFloat(m, \.roughness) }
            return false
        case "metalness":
            if let m = material as? MeshStandardMaterial { return bindFloat(m, \.metalness) }
            return false
        case "shininess":
            if let m = material as? MeshPhongMaterial { return bindFloat(m, \.shininess) }
            return false
        case "reflectivity":
            if let m = material as? MeshPhongMaterial { return bindFloat(m, \.reflectivity) }
            return false
        case "specular":
            if let m = material as? MeshPhongMaterial { return bindColor(m, \.specular, component: component) }
            return false
        case "clearcoat":
            if let m = material as? MeshPhysicalMaterial { return bindFloat(m, \.clearcoat) }
            return false
        case "clearcoatRoughness":
            if let m = material as? MeshPhysicalMaterial { return bindFloat(m, \.clearcoatRoughness) }
            return false
        case "ior":
            if let m = material as? MeshPhysicalMaterial { return bindFloat(m, \.ior) }
            return false
        case "sheen":
            if let m = material as? MeshPhysicalMaterial { return bindFloat(m, \.sheen) }
            return false
        case "transmission":
            if let m = material as? MeshPhysicalMaterial { return bindFloat(m, \.transmission) }
            return false
        default:
            return false
        }
    }

    private func bindFloat<T: Material>(
        _ material: T,
        _ keyPath: ReferenceWritableKeyPath<T, CGFloat>,
    ) -> Bool {
        bindingType = .direct
        self.propertyName = parsedPath.propertyName
        directGetter = { buffer, offset in
            buffer.ensureSize(offset + 1)
            buffer[offset] = material[keyPath: keyPath]
        }
        directSetter = { buffer, offset in
            material[keyPath: keyPath] = buffer[offset]
        }
        return true
    }

    private func bindBool<T: Material>(
        _ material: T,
        _ keyPath: ReferenceWritableKeyPath<T, Bool>,
    ) -> Bool {
        bindingType = .direct
        directGetter = { buffer, offset in
            buffer.ensureSize(offset + 1)
            buffer[offset] = material[keyPath: keyPath] ? 1 : 0
        }
        directSetter = { buffer, offset in
            material[keyPath: keyPath] = buffer[offset] != 0
        }
        return true
    }

    private func bindColor<T: Material>(
        _ material: T,
        _ keyPath: ReferenceWritableKeyPath<T, Color>,
        component: String?,
    ) -> Bool {
        if let component {
            guard let index = componentIndex(component, names: ["r", "g", "b"]) else { return false }
            bindingType = .arrayElement
            arrayGetter = { buffer, offset in
                let color = material[keyPath: keyPath]
                buffer.ensureSize(offset + 1)
                buffer[offset] = PropertyBinding.colorComponent(color, index)
            }
            arraySetter = { buffer, offset in
                var color = material[keyPath: keyPath]
                PropertyBinding.setColorComponent(&color, index, buffer[offset])
                material[keyPath: keyPath] = color
            }
        } else {
            bindingType = .hasFromToArray
            toArrayGetter = { buffer, offset in
                let array = material[keyPath: keyPath].toArray()
                buffer.ensureSize(offset + 3)
                for index in 0..<3 {
                    buffer[offset + index] = array[index]
                }
            }
            arraySetter = { buffer, offset in
                var color = material[keyPath: keyPath]
                color.fromArray(buffer, offset)
                material[keyPath: keyPath] = color
            }
        }
        return true
    }

    private func componentIndex(_ string: String, names: [String]) -> Int? {
        if let value = Int(string) {
            return value >= 0 && value < names.count ? value : nil
        }
        return names.firstIndex(of: string)
    }

    private static func readVector(_ node: Object3D, _ propertyName: String) -> Vector3 {
        switch propertyName {
        case "position":
            return node.position
        case "scale":
            return node.scale
        default:
            return node.up
        }
    }

    private static func writeVector(_ node: Object3D, _ propertyName: String, _ vector: Vector3) {
        switch propertyName {
        case "position":
            node.position = vector
        case "scale":
            node.scale = vector
        default:
            node.up = vector
        }
    }

    private static func component(_ vector: Vector3, _ index: Int) -> CGFloat {
        switch index {
        case 0: return vector.x
        case 1: return vector.y
        default: return vector.z
        }
    }

    private static func setComponent(_ vector: inout Vector3, _ index: Int, _ value: CGFloat) {
        switch index {
        case 0: vector.x = value
        case 1: vector.y = value
        default: vector.z = value
        }
    }

    private static func component(_ euler: Euler, _ index: Int) -> CGFloat {
        switch index {
        case 0: return euler.x
        case 1: return euler.y
        default: return euler.z
        }
    }

    private static func setEulerComponent(_ euler: inout Euler, _ index: Int, _ value: CGFloat) {
        switch index {
        case 0: euler.x = value
        case 1: euler.y = value
        default: euler.z = value
        }
    }

    private static func quaternionComponent(_ quaternion: Quaternion, _ index: Int) -> CGFloat {
        switch index {
        case 0: return quaternion.x
        case 1: return quaternion.y
        case 2: return quaternion.z
        default: return quaternion.w
        }
    }

    private func setQuaternionComponent(_ quaternion: inout Quaternion, _ index: Int, _ value: CGFloat) {
        switch index {
        case 0: quaternion.x = value
        case 1: quaternion.y = value
        case 2: quaternion.z = value
        default: quaternion.w = value
        }
    }

    private static func colorComponent(_ color: Color, _ index: Int) -> CGFloat {
        switch index {
        case 0: return color.r
        case 1: return color.g
        default: return color.b
        }
    }

    private static func setColorComponent(_ color: inout Color, _ index: Int, _ value: CGFloat) {
        switch index {
        case 0: color.r = value
        case 1: color.g = value
        default: color.b = value
        }
    }

    private static func readBool(_ node: Object3D, _ propertyName: String) -> Bool {
        switch propertyName {
        case "visible": return node.visible
        case "castShadow": return node.castShadow
        case "receiveShadow": return node.receiveShadow
        case "frustumCulled": return node.frustumCulled
        case "matrixAutoUpdate": return node.matrixAutoUpdate
        case "matrixWorldAutoUpdate": return node.matrixWorldAutoUpdate
        default: return node.matrixWorldNeedsUpdate
        }
    }

    private static func writeBool(_ node: Object3D, _ propertyName: String, _ value: Bool) {
        switch propertyName {
        case "visible": node.visible = value
        case "castShadow": node.castShadow = value
        case "receiveShadow": node.receiveShadow = value
        case "frustumCulled": node.frustumCulled = value
        case "matrixAutoUpdate": node.matrixAutoUpdate = value
        case "matrixWorldAutoUpdate": node.matrixWorldAutoUpdate = value
        default: node.matrixWorldNeedsUpdate = value
        }
    }

    private static func material(for node: Object3D) -> Material? {
        if let mesh = node as? Mesh { return mesh.material }
        if let points = node as? Points { return points.material }
        if let line = node as? Line { return line.material }
        if let sprite = node as? Sprite { return sprite.material }
        return nil
    }

    private static func materialArray(for node: Object3D) -> [Material]? {
        if let mesh = node as? Mesh { return mesh.materialArray }
        if let points = node as? Points { return points.materialArray }
        if let line = node as? Line { return line.materialArray }
        return nil
    }

    private static func resolveMaterial(_ array: [Material], _ indexString: String) -> Material? {
        if let index = Int(indexString) {
            return index >= 0 && index < array.count ? array[index] : nil
        }
        return array.first { $0.name == indexString }
    }

    private static func resolveBone(_ bones: [Bone], _ indexString: String) -> Bone? {
        if let index = Int(indexString) {
            return index >= 0 && index < bones.count ? bones[index] : nil
        }
        return bones.first { $0.name == indexString }
    }

    /// A binding over all objects in an `AnimationObjectGroup`.
    @MainActor
    public final class Composite: PropertyBindingTarget {
        /// The property path.
        public let path: String

        /// The parsed property path.
        public let parsedPath: ParsedPath

        /// The root group for this binding.
        public var rootNode: any AnimationRoot {
            targetGroup
        }

        private let targetGroup: AnimationObjectGroup
        private let bindings: PropertyBindingList

        public init(
            _ targetGroup: AnimationObjectGroup,
            _ path: String,
            _ parsedPath: ParsedPath? = nil,
        ) {
            self.path = path
            if let parsedPath {
                self.parsedPath = parsedPath
            } else {
                do {
                    self.parsedPath = try PropertyBinding.parseTrackName(path)
                } catch let error as AnimationError {
                    fatalError(error.message)
                } catch {
                    fatalError("THREE.PropertyBinding: Cannot parse trackName: \(path)")
                }
            }
            self.targetGroup = targetGroup
            self.bindings = targetGroup.subscribe_(path, self.parsedPath)
        }

        public func getValue(_ buffer: inout [CGFloat], _ offset: Int) {
            bind()
            let firstValidIndex = targetGroup.nCachedObjects_
            if firstValidIndex < bindings.count, let binding = bindings[firstValidIndex] {
                binding.getValue(&buffer, offset)
            }
        }

        public func setValue(_ buffer: [CGFloat], _ offset: Int) {
            for index in targetGroup.nCachedObjects_..<bindings.count {
                bindings[index]?.setValue(buffer, offset)
            }
        }

        public func bind() {
            for index in targetGroup.nCachedObjects_..<bindings.count {
                bindings[index]?.bind()
            }
        }

        public func unbind() {
            for index in targetGroup.nCachedObjects_..<bindings.count {
                bindings[index]?.unbind()
            }
        }
    }
}
