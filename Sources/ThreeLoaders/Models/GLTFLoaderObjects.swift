import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects

extension GLTFParser {
    func prepareNodeMetadata() {
        boneNodeIndices.removeAll()
        skinnedMeshIndices.removeAll()
        cameraRefCounts.removeAll()
        lightRefCounts.removeAll()
        cameraUseCounts.removeAll()
        lightUseCounts.removeAll()

        let nodeDefs = json["nodes"] as? [[String: Any]] ?? []
        let skinDefs = json["skins"] as? [[String: Any]] ?? []
        for skin in skinDefs {
            for joint in JSONSupport.ints(skin["joints"]) ?? [] where joint >= 0 && joint < nodeDefs.count {
                boneNodeIndices.insert(joint)
            }
        }

        for nodeDef in nodeDefs {
            if let meshIndex = JSONSupport.int(nodeDef["mesh"]), nodeDef["skin"] != nil {
                skinnedMeshIndices.insert(meshIndex)
            }
            if let cameraIndex = JSONSupport.int(nodeDef["camera"]) {
                cameraRefCounts[cameraIndex, default: 0] += 1
            }
            if let lightIndex = lightIndex(for: nodeDef) {
                lightRefCounts[lightIndex, default: 0] += 1
            }
        }
    }

    func nodeDefinition(_ index: Int) throws -> [String: Any] {
        let defs = json["nodes"] as? [[String: Any]] ?? []
        guard index >= 0, index < defs.count else {
            throw GLTFError.invalidData("Node \(index) is out of range.")
        }
        return defs[index]
    }

    private func lightIndex(for nodeDef: [String: Any]) -> Int? {
        guard let extensions = nodeDef["extensions"] as? [String: Any],
            let lights = extensions["KHR_lights_punctual"] as? [String: Any]
        else {
            return nil
        }
        return JSONSupport.int(lights["light"])
    }

    func loadScene(_ def: [String: Any]) throws -> Group {
        let scene = Group()
        if let name = JSONSupport.string(def["name"]), !name.isEmpty {
            scene.name = createUniqueName(name)
        }
        assignExtras(to: &scene.userData, from: def)
        addUnknownExtensions(to: &scene.userData, from: def)

        for nodeIndex in JSONSupport.ints(def["nodes"]) ?? [] {
            let node = try loadNode(nodeIndex)
            if node.parent != nil {
                scene.add(node.clone())
            } else {
                scene.add(node)
            }
        }
        return scene
    }

    func loadNode(_ index: Int) throws -> Object3D {
        let node = try loadNodeShallow(index)
        if expandedNodes.contains(index) {
            return node
        }
        expandedNodes.insert(index)
        let def = try nodeDefinition(index)

        if let skinIndex = JSONSupport.int(def["skin"]) {
            let skeleton = try loadSkin(skinIndex)
            let identity = Matrix4()
            node.traverse { object in
                if let skinned = object as? SkinnedMesh {
                    skinned.bind(skeleton, identity)
                }
            }
        }

        for childIndex in JSONSupport.ints(def["children"]) ?? [] {
            let child = try loadNode(childIndex)
            if child !== node, !node.children.contains(where: { $0 === child }) {
                node.add(child)
            }
        }
        return node
    }

    func loadNodeShallow(_ index: Int) throws -> Object3D {
        if let cached = nodeCache[index] {
            return cached
        }
        let def = try nodeDefinition(index)

        let reservedName: String?
        let originalName: String?
        if let name = JSONSupport.string(def["name"]), !name.isEmpty {
            originalName = name
            reservedName = createUniqueName(name)
        } else {
            originalName = nil
            reservedName = nil
        }

        var attachments: [Object3D] = []
        if let meshIndex = JSONSupport.int(def["mesh"]) {
            attachments.append(try loadMesh(meshIndex, skinned: skinnedMeshIndices.contains(meshIndex)))
        }
        if let cameraIndex = JSONSupport.int(def["camera"]) {
            attachments.append(try cameraForNode(cameraIndex))
        }
        if let lightIndex = lightIndex(for: def) {
            attachments.append(try lightForNode(lightIndex))
        }

        let node: Object3D
        if boneNodeIndices.contains(index) {
            let bone = Bone()
            for attachment in attachments {
                bone.add(attachment)
            }
            node = bone
        } else if attachments.count > 1 {
            let group = Group()
            for attachment in attachments {
                group.add(attachment)
            }
            node = group
        } else if let attachment = attachments.first {
            node = attachment
        } else {
            node = Object3D()
        }

        if let reservedName {
            node.name = reservedName
            if let originalName {
                node.userData["name"] = originalName
            }
        }
        assignExtras(to: &node.userData, from: def)
        addUnknownExtensions(to: &node.userData, from: def)

        if let matrixValue = def["matrix"] {
            guard let values = JSONSupport.floats(matrixValue), values.count >= 16 else {
                throw GLTFError.invalidData("Node \(index) matrix must have 16 values.")
            }
            var matrix = Matrix4()
            matrix.fromArray(values)
            node.applyMatrix4(matrix)
        } else {
            if let translationValue = def["translation"] {
                guard let values = JSONSupport.floats(translationValue), values.count >= 3 else {
                    throw GLTFError.invalidData("Node \(index) translation must have 3 values.")
                }
                var position = node.position
                position.fromArray(values)
                node.position = position
            }
            if let rotationValue = def["rotation"] {
                guard let values = JSONSupport.floats(rotationValue), values.count >= 4 else {
                    throw GLTFError.invalidData("Node \(index) rotation must have 4 values.")
                }
                var quaternion = node.quaternion
                quaternion.fromArray(values)
                node.quaternion = quaternion
            }
            if let scaleValue = def["scale"] {
                guard let values = JSONSupport.floats(scaleValue), values.count >= 3 else {
                    throw GLTFError.invalidData("Node \(index) scale must have 3 values.")
                }
                var scale = node.scale
                scale.fromArray(values)
                node.scale = scale
            }
        }

        nodeCache[index] = node
        return node
    }

    func loadSkin(_ skinIndex: Int) throws -> Skeleton {
        if let cached = skinCache[skinIndex] {
            return cached
        }
        let defs = json["skins"] as? [[String: Any]] ?? []
        guard skinIndex >= 0, skinIndex < defs.count else {
            throw GLTFError.invalidData("Skin \(skinIndex) is out of range.")
        }
        let def = defs[skinIndex]
        guard let jointIndices = JSONSupport.ints(def["joints"]) else {
            throw GLTFError.invalidData("Skin \(skinIndex) is missing joints.")
        }

        var bones: [Bone] = []
        bones.reserveCapacity(jointIndices.count)
        for jointIndex in jointIndices {
            let object = try loadNodeShallow(jointIndex)
            guard let bone = object as? Bone else {
                throw GLTFError.invalidData("Skin \(skinIndex) joint \(jointIndex) is not a bone node.")
            }
            bones.append(bone)
        }

        var boneInverses: [Matrix4] = []
        if let inverseBindIndex = JSONSupport.int(def["inverseBindMatrices"]) {
            let inverseAccessor = try accessor(inverseBindIndex)
            guard inverseAccessor.typeName == "MAT4", inverseAccessor.itemSize == 16 else {
                throw GLTFError.invalidData("Skin inverse bind matrices accessor must have type MAT4.")
            }
            guard inverseAccessor.count >= bones.count else {
                throw GLTFError.invalidData("Skin inverse bind matrices accessor has too few matrices.")
            }
            guard inverseAccessor.values.count >= bones.count * 16 else {
                throw GLTFError.invalidData("Skin inverse bind matrices accessor has too few values.")
            }
            boneInverses.reserveCapacity(bones.count)
            for joint in 0..<bones.count {
                var matrix = Matrix4()
                matrix.fromArray(inverseAccessor.values, joint * 16)
                boneInverses.append(matrix)
            }
        }

        let skeleton = Skeleton(bones, boneInverses)
        skinCache[skinIndex] = skeleton
        return skeleton
    }

    func loadAllCameras() throws -> [Camera] {
        let defs = json["cameras"] as? [[String: Any]] ?? []
        var cameras: [Camera] = []
        cameras.reserveCapacity(defs.count)
        for index in 0..<defs.count {
            cameras.append(try loadCamera(index))
        }
        return cameras
    }

    func loadCamera(_ cameraIndex: Int) throws -> Camera {
        if let cached = cameraCache[cameraIndex] {
            return cached
        }
        let defs = json["cameras"] as? [[String: Any]] ?? []
        guard cameraIndex >= 0, cameraIndex < defs.count else {
            throw GLTFError.invalidData("Camera \(cameraIndex) is out of range.")
        }
        let def = defs[cameraIndex]
        guard let type = JSONSupport.string(def["type"]) else {
            throw GLTFError.invalidData("Camera \(cameraIndex) is missing a type.")
        }

        let camera: Camera
        switch type {
        case "perspective":
            guard let params = def["perspective"] as? [String: Any],
                let yfov = JSONSupport.float(params["yfov"])
            else {
                throw GLTFError.invalidData("Perspective camera \(cameraIndex) is missing yfov.")
            }
            let aspect = JSONSupport.float(params["aspectRatio"]) ?? 1
            let near = JSONSupport.float(params["znear"]) ?? 1
            let far = JSONSupport.float(params["zfar"]) ?? 2e6
            camera = PerspectiveCamera(
                yfov * 180 / CGFloat.pi,
                aspect > 0 ? aspect : 1,
                near > 0 ? near : 1,
                far > 0 ? far : 2e6,
            )
        case "orthographic":
            guard let params = def["orthographic"] as? [String: Any],
                let xmag = JSONSupport.float(params["xmag"]),
                let ymag = JSONSupport.float(params["ymag"]),
                let near = JSONSupport.float(params["znear"]),
                let far = JSONSupport.float(params["zfar"])
            else {
                throw GLTFError.invalidData("Orthographic camera \(cameraIndex) is missing required parameters.")
            }
            camera = OrthographicCamera(-xmag, xmag, ymag, -ymag, near, far)
        default:
            throw GLTFError.unsupportedFeature("Camera type \"\(type)\" is not supported.")
        }

        if let name = JSONSupport.string(def["name"]), !name.isEmpty {
            camera.name = createUniqueName(name)
        }
        assignExtras(to: &camera.userData, from: def)
        addUnknownExtensions(to: &camera.userData, from: def)
        cameraCache[cameraIndex] = camera
        return camera
    }

    func cameraForNode(_ cameraIndex: Int) throws -> Camera {
        let camera = try loadCamera(cameraIndex)
        let refs = cameraRefCounts[cameraIndex] ?? 1
        if refs <= 1 {
            return camera
        }
        let useIndex = cameraUseCounts[cameraIndex] ?? 0
        cameraUseCounts[cameraIndex] = useIndex + 1
        let clone = camera.clone()
        clone.name += "_instance_\(useIndex)"
        return clone
    }

    func loadLight(_ lightIndex: Int) throws -> Light {
        if let cached = lightCache[lightIndex] {
            return cached
        }
        let rootExtensions = json["extensions"] as? [String: Any] ?? [:]
        let lightsExtension = rootExtensions["KHR_lights_punctual"] as? [String: Any] ?? [:]
        let lightDefs = lightsExtension["lights"] as? [[String: Any]] ?? []
        guard lightIndex >= 0, lightIndex < lightDefs.count else {
            throw GLTFError.invalidData("Light \(lightIndex) is out of range.")
        }
        let def = lightDefs[lightIndex]
        guard let type = JSONSupport.string(def["type"]) else {
            throw GLTFError.invalidData("Light \(lightIndex) is missing a type.")
        }

        var color = Color(0xFFFFFF)
        if let colorValues = JSONSupport.floats(def["color"]), colorValues.count >= 3 {
            color.setRGB(colorValues[0], colorValues[1], colorValues[2], LinearSRGBColorSpace)
        }
        let range = JSONSupport.float(def["range"]) ?? 0
        let intensity = JSONSupport.float(def["intensity"]) ?? 1

        let light: Light
        switch type {
        case "directional":
            let directional = DirectionalLight()
            var targetPosition = Vector3()
            targetPosition.set(0, 0, -1)
            directional.target.position = targetPosition
            directional.add(directional.target)
            light = directional
        case "point":
            let point = PointLight()
            point.distance = range
            light = point
        case "spot":
            let spot = SpotLight()
            spot.distance = range
            let spotDef = def["spot"] as? [String: Any] ?? [:]
            let innerConeAngle = JSONSupport.float(spotDef["innerConeAngle"]) ?? 0
            let outerConeAngle = JSONSupport.float(spotDef["outerConeAngle"]) ?? CGFloat.pi / 4
            let resolvedOuter = outerConeAngle > 0 ? outerConeAngle : CGFloat.pi / 4
            spot.angle = resolvedOuter
            spot.penumbra = 1.0 - innerConeAngle / resolvedOuter
            var targetPosition = Vector3()
            targetPosition.set(0, 0, -1)
            spot.target.position = targetPosition
            spot.add(spot.target)
            light = spot
        default:
            throw GLTFError.unsupportedFeature("Unexpected light type: \(type).")
        }

        light.color = color
        light.intensity = intensity
        light.position = Vector3(0, 0, 0)
        if let name = JSONSupport.string(def["name"]), !name.isEmpty {
            light.name = createUniqueName(name)
        } else {
            light.name = createUniqueName("light_\(lightIndex)")
        }
        assignExtras(to: &light.userData, from: def)
        addUnknownExtensions(to: &light.userData, from: def)
        lightCache[lightIndex] = light
        return light
    }

    func lightForNode(_ lightIndex: Int) throws -> Light {
        let light = try loadLight(lightIndex)
        let refs = lightRefCounts[lightIndex] ?? 1
        if refs <= 1 {
            return light
        }
        let useIndex = lightUseCounts[lightIndex] ?? 0
        lightUseCounts[lightIndex] = useIndex + 1
        let clone: Light = light.clone()
        clone.name += "_instance_\(useIndex)"
        return clone
    }
}
