import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

extension GLTFParser {
    func assignExtras(to userData: inout [String: Any], from def: [String: Any]) {
        guard let extras = def["extras"] as? [String: Any] else { return }
        for (key, value) in extras {
            userData[key] = value
        }
    }

    func addUnknownExtensions(to userData: inout [String: Any], from def: [String: Any]) {
        guard let extensions = def["extensions"] as? [String: Any], !extensions.isEmpty else { return }
        for (name, value) in extensions where !isSupportedExtension(name) {
            var unknown = userData["gltfExtensions"] as? [String: Any] ?? [:]
            unknown[name] = value
            userData["gltfExtensions"] = unknown
        }
    }

    func loadGeometry(for primitive: [String: Any]) throws -> BufferGeometry {
        if let extensions = primitive["extensions"] as? [String: Any],
            let dracoExtension = extensions["KHR_draco_mesh_compression"] as? [String: Any]
        {
            guard let dracoLoader else {
                throw GLTFError.unsupportedExtension("KHR_draco_mesh_compression")
            }
            guard let viewIndex = JSONSupport.int(dracoExtension["bufferView"]) else {
                throw GLTFError.invalidData("KHR_draco_mesh_compression is missing a bufferView.")
            }
            let view = try bufferView(viewIndex)
            let geometry: BufferGeometry
            do {
                geometry = try dracoLoader.decodeDracoFile(Data(view.bytes))
            } catch {
                throw GLTFError.invalidData("KHR_draco_mesh_compression: \(error.localizedDescription)")
            }
            if let attributeMap = dracoExtension["attributes"] as? [String: Any] {
                for (semantic, rawID) in attributeMap {
                    guard let id = JSONSupport.int(rawID) else { continue }
                    let expected = Self.attributeName(semantic)
                    if geometry.attributes[expected] == nil,
                        let generic = geometry.attributes["generic_\(id)"]
                    {
                        geometry.attributes.removeValue(forKey: "generic_\(id)")
                        geometry.setAttribute(expected, generic)
                    }
                }
            }
            try addMorphTargets(to: geometry, primitive: primitive)
            assignBounds(to: geometry, positionAccessor: nil)
            assignExtras(to: &geometry.userData, from: primitive)
            return geometry
        }

        let key = primitiveCacheKey(primitive)
        if let cached = geometryCache[key] {
            return cached
        }

        guard let attributesDef = primitive["attributes"] as? [String: Any] else {
            throw GLTFError.invalidData("Primitive is missing an attributes object.")
        }

        let geometry = BufferGeometry()
        var positionAccessor: GLTFAccessor?

        for name in attributesDef.keys.sorted() {
            guard let accessorIndex = JSONSupport.int(attributesDef[name]) else {
                throw GLTFError.invalidData("Primitive attribute \(name) has an invalid accessor reference.")
            }
            let parsed = try accessor(accessorIndex)
            let attributeName = Self.attributeName(name)
            if name == "POSITION" {
                positionAccessor = parsed
            }
            if geometry.attributes[attributeName] == nil {
                geometry.setAttribute(attributeName, parsed.attribute)
            }
        }

        if let indexValue = primitive["indices"] {
            guard let indexAccessorIndex = JSONSupport.int(indexValue) else {
                throw GLTFError.invalidData("Primitive indices reference is invalid.")
            }
            let parsed = try accessor(indexAccessorIndex)
            guard parsed.typeName == "SCALAR", parsed.itemSize == 1 else {
                throw GLTFError.invalidData("Index accessor must have type SCALAR.")
            }
            guard [5121, 5123, 5125].contains(parsed.componentType) else {
                throw GLTFError.invalidData("Index accessor must use an unsigned integer component type.")
            }
            let indexAttribute = parsed.attribute as? BufferAttribute ?? parsed.attribute.clone()
            geometry.setIndex(indexAttribute)
        }

        try addMorphTargets(to: geometry, primitive: primitive)
        assignBounds(to: geometry, positionAccessor: positionAccessor)
        assignExtras(to: &geometry.userData, from: primitive)

        geometryCache[key] = geometry
        return geometry
    }

    private func primitiveCacheKey(_ primitive: [String: Any]) -> String {
        var parts: [String] = []
        parts.append(String(JSONSupport.int(primitive["indices"]) ?? -1))
        parts.append(String(JSONSupport.int(primitive["mode"]) ?? 4))
        if let attributes = primitive["attributes"] as? [String: Any] {
            for key in attributes.keys.sorted() {
                parts.append("\(key):\(JSONSupport.int(attributes[key]) ?? -1)")
            }
        }
        if let targets = primitive["targets"] as? [[String: Any]] {
            for target in targets {
                for key in target.keys.sorted() {
                    parts.append("target:\(key):\(JSONSupport.int(target[key]) ?? -1)")
                }
            }
        }
        return parts.joined(separator: "|")
    }

    private func addMorphTargets(to geometry: BufferGeometry, primitive: [String: Any]) throws {
        guard let targets = primitive["targets"] as? [[String: Any]], !targets.isEmpty else {
            return
        }

        var hasPosition = false
        var hasNormal = false
        var hasColor = false
        for target in targets {
            if target["POSITION"] != nil { hasPosition = true }
            if target["NORMAL"] != nil { hasNormal = true }
            if target["COLOR_0"] != nil { hasColor = true }
        }
        guard hasPosition || hasNormal || hasColor else { return }

        var positions: [any GeometryAttribute] = []
        var normals: [any GeometryAttribute] = []
        var colors: [any GeometryAttribute] = []

        for target in targets {
            if hasPosition {
                if let index = JSONSupport.int(target["POSITION"]) {
                    positions.append(try accessor(index).attribute)
                } else if let base = geometry.attributes["position"] {
                    positions.append(base)
                } else {
                    throw GLTFError.invalidData("Morph target is missing a POSITION attribute.")
                }
            }
            if hasNormal {
                if let index = JSONSupport.int(target["NORMAL"]) {
                    normals.append(try accessor(index).attribute)
                } else if let base = geometry.attributes["normal"] {
                    normals.append(base)
                } else {
                    throw GLTFError.invalidData("Morph target is missing a NORMAL attribute.")
                }
            }
            if hasColor {
                if let index = JSONSupport.int(target["COLOR_0"]) {
                    colors.append(try accessor(index).attribute)
                } else if let base = geometry.attributes["color"] {
                    colors.append(base)
                } else {
                    throw GLTFError.invalidData("Morph target is missing a COLOR_0 attribute.")
                }
            }
        }

        if hasPosition { geometry.morphAttributes["position"] = positions }
        if hasNormal { geometry.morphAttributes["normal"] = normals }
        if hasColor { geometry.morphAttributes["color"] = colors }
        geometry.morphTargetsRelative = true
    }

    private func assignBounds(to geometry: BufferGeometry, positionAccessor: GLTFAccessor?) {
        if let positionAccessor,
            let min = positionAccessor.min,
            let max = positionAccessor.max,
            min.count >= 3,
            max.count >= 3
        {
            var minVector = Vector3(min[0], min[1], min[2])
            var maxVector = Vector3(max[0], max[1], max[2])
            if positionAccessor.normalized,
                let scale = Self.normalizationScale(positionAccessor.componentType)
            {
                minVector.multiplyScalar(scale)
                maxVector.multiplyScalar(scale)
            }
            var box = Box3()
            box.set(minVector, maxVector)
            geometry.boundingBox = box

            var center = Vector3()
            box.getCenter(&center)
            var sphere = Sphere()
            sphere.set(center, minVector.distanceTo(maxVector) / 2)
            geometry.boundingSphere = sphere
            return
        }

        if geometry.attributes["position"] != nil {
            geometry.computeBoundingBox()
            geometry.computeBoundingSphere()
        }
    }

    func loadMesh(_ meshIndex: Int, skinned: Bool) throws -> Object3D {
        let defs = json["meshes"] as? [[String: Any]] ?? []
        guard meshIndex >= 0, meshIndex < defs.count else {
            throw GLTFError.invalidData("Mesh \(meshIndex) is out of range.")
        }
        let meshDef = defs[meshIndex]
        guard let primitives = meshDef["primitives"] as? [[String: Any]], !primitives.isEmpty else {
            throw GLTFError.invalidData("Mesh \(meshIndex) has no primitives.")
        }

        for extensionPlugin in loaderExtensions {
            if let object = try extensionPlugin.loadMesh(meshIndex) {
                return object
            }
        }

        var meshes: [Object3D] = []
        meshes.reserveCapacity(primitives.count)

        for primitive in primitives {
            let geometry = try loadGeometry(for: primitive)
            let mode = JSONSupport.int(primitive["mode"]) ?? 4
            let baseMaterial = try materialForPrimitive(primitive)
            let object: Object3D

            switch mode {
            case 4:
                object = try makeTriangleObject(geometry: geometry, material: baseMaterial, skinned: skinned)
            case 0:
                object = Points(geometry, baseMaterial)
            case 1:
                object = LineSegments(geometry, baseMaterial)
            case 2:
                object = LineLoop(geometry, baseMaterial)
            case 3:
                object = Line(geometry, baseMaterial)
            case 5, 6:
                let converted = try convertToTriangles(geometry: geometry, mode: mode)
                object = try makeTriangleObject(geometry: converted, material: baseMaterial, skinned: skinned)
            default:
                throw GLTFError.unsupportedFeature("Primitive mode \(mode) is not supported.")
            }

            if !geometry.morphAttributes.isEmpty {
                applyMorphTargetData(on: object, meshDef: meshDef)
            }

            let rawName = JSONSupport.string(meshDef["name"])
            let baseName = (rawName?.isEmpty == false ? rawName : nil) ?? "mesh_\(meshIndex)"
            object.name = createUniqueName(baseName)
            assignExtras(to: &object.userData, from: meshDef)
            addUnknownExtensions(to: &object.userData, from: primitive)

            let materialGeometry = (object as? Mesh)?.geometry ?? geometry
            assignFinalMaterial(to: object, base: baseMaterial, geometry: materialGeometry)
            meshes.append(object)
        }

        if meshes.count == 1 {
            addUnknownExtensions(to: &meshes[0].userData, from: meshDef)
            return meshes[0]
        }

        let group = Group()
        addUnknownExtensions(to: &group.userData, from: meshDef)
        for mesh in meshes {
            group.add(mesh)
        }
        return group
    }

    private func makeTriangleObject(
        geometry: BufferGeometry,
        material: Material,
        skinned: Bool,
    ) throws -> Object3D {
        let hasSkinning = geometry.attributes["skinIndex"] != nil && geometry.attributes["skinWeight"] != nil
        if skinned && hasSkinning {
            let mesh = SkinnedMesh(geometry, material)
            mesh.normalizeSkinWeights()
            return mesh
        }
        return Mesh(geometry, material)
    }

    private func convertToTriangles(geometry: BufferGeometry, mode: Int) throws -> BufferGeometry {
        guard geometry.index != nil || geometry.attributes["position"] != nil else {
            throw GLTFError.invalidData("Triangle strip or fan primitive is missing a position attribute.")
        }
        if geometry.index == nil,
            let position = geometry.attributes["position"]
        {
            geometry.setIndex(Array(0..<position.count))
        }
        guard let index = geometry.index else {
            throw GLTFError.invalidData("Triangle strip or fan primitive is missing indices.")
        }
        let count = index.count
        let triangleCount = count - 2
        guard triangleCount > 0 else {
            geometry.setIndex([])
            return geometry
        }

        var newIndices: [Int] = []
        newIndices.reserveCapacity(triangleCount * 3)
        if mode == 6 {
            let first = Int(index.getX(0))
            for i in 1...triangleCount {
                newIndices.append(first)
                newIndices.append(Int(index.getX(i)))
                newIndices.append(Int(index.getX(i + 1)))
            }
        } else {
            for i in 0..<triangleCount {
                if i % 2 == 0 {
                    newIndices.append(Int(index.getX(i)))
                    newIndices.append(Int(index.getX(i + 1)))
                    newIndices.append(Int(index.getX(i + 2)))
                } else {
                    newIndices.append(Int(index.getX(i + 2)))
                    newIndices.append(Int(index.getX(i + 1)))
                    newIndices.append(Int(index.getX(i)))
                }
            }
        }
        geometry.setIndex(newIndices)
        geometry.clearGroups()
        return geometry
    }

    private func applyMorphTargetData(on object: Object3D, meshDef: [String: Any]) {
        let weights = JSONSupport.floats(meshDef["weights"])
        let targetNames = (meshDef["extras"] as? [String: Any])?["targetNames"] as? [String]

        if let mesh = object as? Mesh {
            mesh.updateMorphTargets()
            if let weights, var influences = mesh.morphTargetInfluences {
                for index in 0..<min(weights.count, influences.count) {
                    influences[index] = weights[index]
                }
                mesh.morphTargetInfluences = influences
            }
            if let targetNames, let influences = mesh.morphTargetInfluences, targetNames.count == influences.count {
                var dictionary: [String: Int] = [:]
                for (index, name) in targetNames.enumerated() {
                    dictionary[name] = index
                }
                mesh.morphTargetDictionary = dictionary
            }
        } else if let line = object as? Line {
            line.updateMorphTargets()
            if let weights, var influences = line.morphTargetInfluences {
                for index in 0..<min(weights.count, influences.count) {
                    influences[index] = weights[index]
                }
                line.morphTargetInfluences = influences
            }
            if let targetNames, let influences = line.morphTargetInfluences, targetNames.count == influences.count {
                var dictionary: [String: Int] = [:]
                for (index, name) in targetNames.enumerated() {
                    dictionary[name] = index
                }
                line.morphTargetDictionary = dictionary
            }
        } else if let points = object as? Points {
            points.updateMorphTargets()
            if let weights, var influences = points.morphTargetInfluences {
                for index in 0..<min(weights.count, influences.count) {
                    influences[index] = weights[index]
                }
                points.morphTargetInfluences = influences
            }
            if let targetNames, let influences = points.morphTargetInfluences, targetNames.count == influences.count {
                var dictionary: [String: Int] = [:]
                for (index, name) in targetNames.enumerated() {
                    dictionary[name] = index
                }
                points.morphTargetDictionary = dictionary
            }
        }
    }
}
