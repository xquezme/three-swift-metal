import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

extension GLTFParser {
    func materialForPrimitive(_ primitive: [String: Any]) throws -> Material {
        if let materialIndex = JSONSupport.int(primitive["material"]) {
            return try loadMaterial(materialIndex)
        }
        return defaultMaterial()
    }

    func defaultMaterial() -> Material {
        if let defaultMaterialValue {
            return defaultMaterialValue
        }
        let material = MeshStandardMaterial()
        material.color = Color(0xFFFFFF)
        material.emissive = Color(0x000000)
        material.metalness = 1
        material.roughness = 1
        material.transparent = false
        material.depthTest = true
        material.side = FrontSide
        defaultMaterialValue = material
        return material
    }

    func loadMaterial(_ materialIndex: Int) throws -> Material {
        if let cached = materialCache[materialIndex] {
            return cached
        }
        let defs = json["materials"] as? [[String: Any]] ?? []
        guard materialIndex >= 0, materialIndex < defs.count else {
            throw GLTFError.invalidData("Material \(materialIndex) is out of range.")
        }
        let def = defs[materialIndex]
        let pbr = def["pbrMetallicRoughness"] as? [String: Any] ?? [:]
        let extensions = def["extensions"] as? [String: Any] ?? [:]

        let material: Material

        if extensions["KHR_materials_unlit"] != nil {
            let basic = MeshBasicMaterial()
            var color = Color()
            color.setRGB(1, 1, 1, LinearSRGBColorSpace)
            var opacity: CGFloat = 1
            if let factor = JSONSupport.floats(pbr["baseColorFactor"]), factor.count >= 3 {
                color.setRGB(factor[0], factor[1], factor[2], LinearSRGBColorSpace)
                if factor.count > 3 {
                    opacity = factor[3]
                }
            }
            basic.color = color
            basic.opacity = opacity
            if let mapDef = pbr["baseColorTexture"] as? [String: Any] {
                basic.map = try texture(from: mapDef, colorSpace: SRGBColorSpace)
            }
            applyCommonMaterialProperties(to: basic, from: def)
            material = basic
        } else {
            let standard = MeshStandardMaterial()
            var color = Color()
            color.setRGB(1, 1, 1, LinearSRGBColorSpace)
            var opacity: CGFloat = 1
            if let factor = JSONSupport.floats(pbr["baseColorFactor"]), factor.count >= 3 {
                color.setRGB(factor[0], factor[1], factor[2], LinearSRGBColorSpace)
                if factor.count > 3 {
                    opacity = factor[3]
                }
            }
            standard.color = color
            standard.opacity = opacity

            if let mapDef = pbr["baseColorTexture"] as? [String: Any] {
                standard.map = try texture(from: mapDef, colorSpace: SRGBColorSpace)
            }

            standard.metalness = JSONSupport.float(pbr["metallicFactor"]) ?? 1
            standard.roughness = JSONSupport.float(pbr["roughnessFactor"]) ?? 1

            if let metalRoughDef = pbr["metallicRoughnessTexture"] as? [String: Any] {
                let texture = try texture(from: metalRoughDef, colorSpace: nil)
                standard.metalnessMap = texture
                standard.roughnessMap = texture
            }

            if let normalDef = def["normalTexture"] as? [String: Any] {
                standard.normalMap = try texture(from: normalDef, colorSpace: nil)
                let scale = JSONSupport.float(normalDef["scale"]) ?? 1
                standard.normalScale = Vector2(scale, scale)
            }

            if let occlusionDef = def["occlusionTexture"] as? [String: Any] {
                standard.aoMap = try texture(from: occlusionDef, colorSpace: nil)
                if let strength = JSONSupport.float(occlusionDef["strength"]) {
                    standard.aoMapIntensity = strength
                }
            }

            if let emissiveFactor = JSONSupport.floats(def["emissiveFactor"]), emissiveFactor.count >= 3 {
                var emissive = Color()
                emissive.setRGB(emissiveFactor[0], emissiveFactor[1], emissiveFactor[2], LinearSRGBColorSpace)
                standard.emissive = emissive
            }

            if let emissiveDef = def["emissiveTexture"] as? [String: Any] {
                standard.emissiveMap = try texture(from: emissiveDef, colorSpace: SRGBColorSpace)
            }

            if let emissiveStrength = extensions["KHR_materials_emissive_strength"] as? [String: Any],
                let strength = JSONSupport.float(emissiveStrength["emissiveStrength"])
            {
                standard.emissiveIntensity = strength
            }

            applyCommonMaterialProperties(to: standard, from: def)
            material = standard
        }

        if let name = JSONSupport.string(def["name"]) {
            material.name = name
        }
        assignExtras(to: &material.userData, from: def)
        addUnknownExtensions(to: &material.userData, from: def)
        materialCache[materialIndex] = material
        return material
    }

    private func applyCommonMaterialProperties(to material: Material, from def: [String: Any]) {
        if JSONSupport.bool(def["doubleSided"]) == true {
            material.side = DoubleSide
        }
        let alphaMode = JSONSupport.string(def["alphaMode"]) ?? "OPAQUE"
        switch alphaMode {
        case "BLEND":
            material.transparent = true
            material.depthWrite = false
        case "MASK":
            material.transparent = false
            material.alphaTest = JSONSupport.float(def["alphaCutoff"]) ?? 0.5
        default:
            material.transparent = false
        }
    }

    private func texture(from mapDef: [String: Any], colorSpace: ColorSpace?) throws -> Texture {
        guard let textureIndex = JSONSupport.int(mapDef["index"]) else {
            throw GLTFError.invalidData("Texture reference is missing an index.")
        }
        var result = try loadTexture(textureIndex)

        if let texCoord = JSONSupport.int(mapDef["texCoord"]), texCoord > 0 {
            result = result.clone()
            result.channel = texCoord
        }

        if let extensions = mapDef["extensions"] as? [String: Any],
            let transform = extensions["KHR_texture_transform"] as? [String: Any]
        {
            result = applyTextureTransform(result, transform)
        }

        if let colorSpace {
            result.colorSpace = colorSpace
        }
        return result
    }

    func loadTexture(_ textureIndex: Int) throws -> Texture {
        let textureDefs = json["textures"] as? [[String: Any]] ?? []
        guard textureIndex >= 0, textureIndex < textureDefs.count else {
            throw GLTFError.invalidData("Texture \(textureIndex) is out of range.")
        }
        let textureDef = textureDefs[textureIndex]
        let textureExtensions = textureDef["extensions"] as? [String: Any] ?? [:]
        let basisuDef = textureExtensions["KHR_texture_basisu"] as? [String: Any]
        let samplerIndex = JSONSupport.int(textureDef["sampler"])
        let sampler =
            samplerIndex.flatMap { index -> [String: Any]? in
                guard let samplers = json["samplers"] as? [[String: Any]],
                    index >= 0,
                    index < samplers.count
                else {
                    return nil
                }
                return samplers[index]
            } ?? [:]

        if textureExtensions["KHR_texture_basisu"] != nil {
            if let ktx2Loader {
                let sourceIndex =
                    (basisuDef.flatMap { JSONSupport.int($0["source"]) })
                    ?? JSONSupport.int(textureDef["source"])
                guard let sourceIndex, sourceIndex >= 0, sourceIndex < imageData.count else {
                    throw GLTFError.invalidData(
                        "Texture \(textureIndex) has an invalid KHR_texture_basisu source."
                    )
                }
                guard let data = imageData[sourceIndex] else {
                    throw GLTFError.missingResource(
                        "Texture \(textureIndex) KTX2 image \(sourceIndex) is unavailable."
                    )
                }
                let cacheKey = "ktx2:\(sourceIndex):\(samplerIndex.map(String.init) ?? "default")"
                if let cached = textureCache[cacheKey] {
                    return cached
                }
                let texture = try ktx2Loader.parse(data)
                applySampler(sampler, to: texture)
                texture.name = JSONSupport.string(textureDef["name"]) ?? ""
                texture.userData["mimeType"] = "image/ktx2"
                if let sourceDef = sourceDef(at: sourceIndex) {
                    assignExtras(to: &texture.userData, from: sourceDef)
                    addUnknownExtensions(to: &texture.userData, from: textureDef)
                    addUnknownExtensions(to: &texture.userData, from: sourceDef)
                }
                texture.needsUpdate = true
                textureCache[cacheKey] = texture
                return texture
            }
            if textureDef["source"] == nil {
                throw GLTFError.unsupportedExtension("KHR_texture_basisu")
            }
        }

        guard let sourceIndex = JSONSupport.int(textureDef["source"]) else {
            throw GLTFError.invalidData("Texture \(textureIndex) is missing a source.")
        }
        let imageDefs = json["images"] as? [[String: Any]] ?? []
        guard sourceIndex >= 0, sourceIndex < imageDefs.count, sourceIndex < imageResults.count else {
            throw GLTFError.invalidData("Texture \(textureIndex) references missing image \(sourceIndex).")
        }
        let sourceDef = imageDefs[sourceIndex]
        let cacheKey = "\(sourceIndex):\(samplerIndex.map(String.init) ?? "default")"
        if let cached = textureCache[cacheKey] {
            return cached
        }

        let image = try imageResults[sourceIndex].get()
        let texture = Texture(image)
        texture.flipY = false
        let textureDefName = JSONSupport.string(textureDef["name"]).flatMap { $0.isEmpty ? nil : $0 }
        let sourceDefName = JSONSupport.string(sourceDef["name"]).flatMap { $0.isEmpty ? nil : $0 }
        texture.name = textureDefName ?? sourceDefName ?? ""
        if texture.name.isEmpty,
            let uri = JSONSupport.string(sourceDef["uri"]),
            !uri.hasPrefix("data:image/")
        {
            texture.name = uri
        }

        applySampler(sampler, to: texture)
        texture.generateMipmaps = texture.minFilter != NearestFilter && texture.minFilter != LinearFilter

        assignExtras(to: &texture.userData, from: sourceDef)
        if let mimeType = JSONSupport.string(sourceDef["mimeType"]) {
            texture.userData["mimeType"] = mimeType
        } else if let uri = JSONSupport.string(sourceDef["uri"]) {
            texture.userData["mimeType"] = Self.imageMimeType(from: uri)
        } else {
            texture.userData["mimeType"] = "image/png"
        }
        addUnknownExtensions(to: &texture.userData, from: textureDef)
        addUnknownExtensions(to: &texture.userData, from: sourceDef)
        texture.needsUpdate = true

        textureCache[cacheKey] = texture
        return texture
    }

    private func sourceDef(at index: Int) -> [String: Any]? {
        let imageDefs = json["images"] as? [[String: Any]] ?? []
        guard index >= 0, index < imageDefs.count else { return nil }
        return imageDefs[index]
    }

    private func applySampler(_ sampler: [String: Any], to texture: Texture) {
        texture.magFilter = Self.textureFilter(JSONSupport.int(sampler["magFilter"])) ?? LinearFilter
        texture.minFilter = Self.textureFilter(JSONSupport.int(sampler["minFilter"])) ?? LinearMipmapLinearFilter
        texture.wrapS = Self.textureWrapping(JSONSupport.int(sampler["wrapS"])) ?? RepeatWrapping
        texture.wrapT = Self.textureWrapping(JSONSupport.int(sampler["wrapT"])) ?? RepeatWrapping
    }

    private func applyTextureTransform(_ texture: Texture, _ transform: [String: Any]) -> Texture {
        let texCoord = JSONSupport.int(transform["texCoord"])
        let offsetValues = JSONSupport.floats(transform["offset"])
        let rotation = JSONSupport.float(transform["rotation"])
        let scaleValues = JSONSupport.floats(transform["scale"])

        let unchanged =
            (texCoord == nil || texCoord == texture.channel)
            && offsetValues == nil
            && rotation == nil
            && scaleValues == nil
        if unchanged {
            return texture
        }

        let copy = texture.clone()
        if let texCoord {
            copy.channel = texCoord
        }
        if let offsetValues, offsetValues.count >= 2 {
            var offset = copy.offset
            offset.fromArray(offsetValues)
            copy.offset = offset
        }
        if let rotation {
            copy.rotation = rotation
        }
        if let scaleValues, scaleValues.count >= 2 {
            var repeated = copy.`repeat`
            repeated.fromArray(scaleValues)
            copy.`repeat` = repeated
        }
        if rotation != nil {
            let c = Foundation.cos(copy.rotation)
            let s = Foundation.sin(copy.rotation)
            let repeatX = copy.`repeat`.x
            let repeatY = copy.`repeat`.y
            let offsetX = copy.offset.x
            let offsetY = copy.offset.y
            var matrix = copy.matrix
            matrix.set(
                repeatX * c,
                repeatY * s,
                offsetX,
                -repeatX * s,
                repeatY * c,
                offsetY,
                0,
                0,
                1,
            )
            copy.matrix = matrix
            copy.matrixAutoUpdate = false
        }
        copy.needsUpdate = true
        return copy
    }

    private static func textureFilter(_ rawValue: Int?) -> TextureFilter? {
        switch rawValue {
        case 9728: return NearestFilter
        case 9729: return LinearFilter
        case 9984: return NearestMipmapNearestFilter
        case 9985: return LinearMipmapNearestFilter
        case 9986: return NearestMipmapLinearFilter
        case 9987: return LinearMipmapLinearFilter
        default: return nil
        }
    }

    private static func textureWrapping(_ rawValue: Int?) -> TextureWrapping? {
        switch rawValue {
        case 33071: return ClampToEdgeWrapping
        case 33648: return MirroredRepeatWrapping
        case 10497: return RepeatWrapping
        default: return nil
        }
    }

    private static func imageMimeType(from uri: String) -> String {
        let lower = uri.lowercased()
        if lower.hasPrefix("data:image/jpeg") || lower.contains(".jpg") || lower.contains(".jpeg") {
            return "image/jpeg"
        }
        if lower.hasPrefix("data:image/webp") || lower.contains(".webp") {
            return "image/webp"
        }
        if lower.hasPrefix("data:image/ktx2") || lower.contains(".ktx2") {
            return "image/ktx2"
        }
        return "image/png"
    }

    func assignFinalMaterial(to object: Object3D, base: Material, geometry: BufferGeometry) {
        var material = base

        if let points = object as? Points {
            material = convertedPointsMaterial(from: base)
            points.material = derivedMaterialIfNeeded(from: material, geometry: geometry)
            return
        }
        if let line = object as? Line {
            material = convertedLineMaterial(from: base)
            line.material = derivedMaterialIfNeeded(from: material, geometry: geometry)
            return
        }
        if let mesh = object as? Mesh {
            mesh.material = derivedMaterialIfNeeded(from: material, geometry: geometry)
        }
    }

    private func convertedPointsMaterial(from base: Material) -> Material {
        let cacheKey = "PointsMaterial:\(base.uuid)"
        if let cached = finalMaterialCache[cacheKey] {
            return cached
        }
        let pointsMaterial = PointsMaterial()
        pointsMaterial.copy(base)
        if let source = base as? MeshStandardMaterial {
            var color = pointsMaterial.color
            color.copy(source.color)
            pointsMaterial.color = color
            pointsMaterial.map = source.map
        } else if let source = base as? MeshBasicMaterial {
            var color = pointsMaterial.color
            color.copy(source.color)
            pointsMaterial.color = color
            pointsMaterial.map = source.map
        }
        pointsMaterial.sizeAttenuation = false
        finalMaterialCache[cacheKey] = pointsMaterial
        return pointsMaterial
    }

    private func convertedLineMaterial(from base: Material) -> Material {
        let cacheKey = "LineBasicMaterial:\(base.uuid)"
        if let cached = finalMaterialCache[cacheKey] {
            return cached
        }
        let lineMaterial = LineBasicMaterial()
        lineMaterial.copy(base)
        if let source = base as? MeshStandardMaterial {
            var color = lineMaterial.color
            color.copy(source.color)
            lineMaterial.color = color
            lineMaterial.map = source.map
        } else if let source = base as? MeshBasicMaterial {
            var color = lineMaterial.color
            color.copy(source.color)
            lineMaterial.color = color
            lineMaterial.map = source.map
        }
        finalMaterialCache[cacheKey] = lineMaterial
        return lineMaterial
    }

    private func derivedMaterialIfNeeded(from base: Material, geometry: BufferGeometry) -> Material {
        let needsVertexColors = geometry.attributes["color"] != nil
        let needsFlatShading = geometry.attributes["normal"] == nil
        let needsDerivativeTangents = geometry.attributes["tangent"] == nil
        guard needsVertexColors || needsFlatShading || needsDerivativeTangents else {
            return base
        }

        var cacheKey = "ClonedMaterial:\(base.uuid):"
        if needsDerivativeTangents { cacheKey += "derivative-tangents:" }
        if needsVertexColors { cacheKey += "vertex-colors:" }
        if needsFlatShading { cacheKey += "flat-shading:" }
        if let cached = finalMaterialCache[cacheKey] {
            return cached
        }

        let cloned: Material = base.clone()
        if needsVertexColors {
            cloned.vertexColors = true
        }
        if let standard = cloned as? MeshStandardMaterial {
            if needsFlatShading {
                standard.flatShading = true
            }
            if needsDerivativeTangents {
                var scale = standard.normalScale
                scale.y *= -1
                standard.normalScale = scale
            }
        }
        finalMaterialCache[cacheKey] = cloned
        return cloned
    }
}
