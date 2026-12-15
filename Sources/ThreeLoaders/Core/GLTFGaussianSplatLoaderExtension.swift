import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects

/// A glTF loader plugin for `KHR_gaussian_splatting` primitives.
///
/// ```js
/// const loader = new GLTFLoader();
/// loader.register( ( parser ) => new GLTFGaussianSplatLoaderExtension( parser ) );
/// ```
///
/// ```swift
/// let loader = GLTFLoader()
/// loader.register { parser in GLTFGaussianSplatLoaderExtension(parser: parser) }
/// ```
@MainActor
public final class GLTFGaussianSplatLoaderExtension: GLTFLoaderExtension {
    /// The extension name.
    public let name = "KHR_gaussian_splatting"
    /// The glTF parser.
    public let parser: GLTFParser

    /// Creates the extension for a parser.
    public init(parser: GLTFParser) {
        self.parser = parser
    }

    /// Loads a mesh when its primitives use `KHR_gaussian_splatting`.
    public func loadMesh(_ meshIndex: Int) throws -> Object3D? {
        let meshDefs = parser.json["meshes"] as? [[String: Any]] ?? []
        guard meshIndex >= 0, meshIndex < meshDefs.count else {
            throw GLTFError.invalidData("Mesh \(meshIndex) is out of range.")
        }
        let meshDef = meshDefs[meshIndex]
        let primitives = meshDef["primitives"] as? [[String: Any]] ?? []
        let gaussianFlags = primitives.map { isGaussianSplatPrimitive($0) }
        guard gaussianFlags.contains(true) else { return nil }
        guard gaussianFlags.allSatisfy({ $0 }) else {
            throw GLTFError.invalidData(
                "GLTFGaussianSplatLoaderExtension: Mixed gaussian and non-gaussian mesh primitives are not supported."
            )
        }
        var meshes: [Object3D] = []
        for primitive in primitives {
            guard JSONSupport.int(primitive["mode"]) == 0 else {
                throw GLTFError.invalidData(
                    "GLTFGaussianSplatLoaderExtension: Gaussian splat primitives must use POINTS mode."
                )
            }
            let geometry = try parser.loadGeometry(for: primitive)
            let mesh = try createGaussianSplat(geometry: geometry, primitiveDef: primitive)
            let rawName = JSONSupport.string(meshDef["name"])
            let baseName = (rawName?.isEmpty == false ? rawName : nil) ?? "mesh_\(meshIndex)"
            mesh.name = parser.createUniqueName(baseName)
            parser.assignExtras(to: &mesh.userData, from: meshDef)
            meshes.append(mesh)
        }
        if meshes.count == 1 { return meshes[0] }
        let group = Group()
        parser.assignExtras(to: &group.userData, from: meshDef)
        for mesh in meshes { group.add(mesh) }
        return group
    }

    private func isGaussianSplatPrimitive(_ primitive: [String: Any]) -> Bool {
        let extensions = primitive["extensions"] as? [String: Any]
        return extensions?[name] != nil
    }

    private func createGaussianSplat(geometry: BufferGeometry, primitiveDef: [String: Any]) throws -> GaussianSplat {
        guard let extensions = primitiveDef["extensions"] as? [String: Any],
            let extensionDef = extensions[name] as? [String: Any]
        else {
            throw GLTFError.invalidData("GLTFGaussianSplatLoaderExtension: Missing KHR_gaussian_splatting extension.")
        }
        guard JSONSupport.string(extensionDef["kernel"]) == "ellipse" else {
            throw GLTFError.invalidData("GLTFGaussianSplatLoaderExtension: Unsupported KHR_gaussian_splatting kernel.")
        }
        guard extensionDef["colorSpace"] != nil else {
            throw GLTFError.invalidData(
                "GLTFGaussianSplatLoaderExtension: KHR_gaussian_splatting colorSpace is required."
            )
        }
        let position = try gaussianAttribute(geometry, primitiveDef, "POSITION")
        let scale = try gaussianAttribute(geometry, primitiveDef, "KHR_gaussian_splatting:SCALE")
        let rotation = try gaussianAttribute(geometry, primitiveDef, "KHR_gaussian_splatting:ROTATION")
        let opacity = try gaussianAttribute(geometry, primitiveDef, "KHR_gaussian_splatting:OPACITY")
        let sh0 = try gaussianAttribute(geometry, primitiveDef, "KHR_gaussian_splatting:SH_DEGREE_0_COEF_0")
        let count = position.count
        if scale.count != count || rotation.count != count || opacity.count != count || sh0.count != count {
            throw GLTFError.invalidData(
                "GLTFGaussianSplatLoaderExtension: KHR_gaussian_splatting attribute counts must match POSITION."
            )
        }
        var centers = [CGFloat](repeating: 0, count: count * 3)
        var covariances = [CGFloat](repeating: 0, count: count * 6)
        var colors = [CGFloat](repeating: 0, count: count * 4)
        for i in 0..<count {
            centers[i * 3] = position.getX(i)
            centers[i * 3 + 1] = position.getY(i)
            centers[i * 3 + 2] = position.getZ(i)
            GaussianSplatUtils.writeCovariance(
                &covariances,
                i * 6,
                scale.getX(i),
                scale.getY(i),
                scale.getZ(i),
                rotation.getX(i),
                rotation.getY(i),
                rotation.getZ(i),
                rotation.getW(i),
            )
            GaussianSplatUtils.writeColorBytesFromSH0(
                &colors,
                i * 4,
                sh0.getX(i),
                sh0.getY(i),
                sh0.getZ(i),
                opacity.getX(i),
            )
        }
        var sphericalHarmonics: [String: [UInt32]] = [:]
        for degree in 1...3 {
            let coefficientCount = degree * 2 + 1
            var attributes: [(any GeometryAttribute)?] = []
            var anyPresent = false
            for coefficient in 0..<coefficientCount {
                if let attribute = optionalGaussianAttribute(
                    geometry,
                    primitiveDef,
                    "KHR_gaussian_splatting:SH_DEGREE_\(degree)_COEF_\(coefficient)",
                ) {
                    if attribute.count != count || attribute.itemSize != 3 {
                        throw GLTFError.invalidData(
                            "GLTFGaussianSplatLoaderExtension: Invalid KHR_gaussian_splatting SH attribute."
                        )
                    }
                    anyPresent = true
                }
                attributes.append(
                    optionalGaussianAttribute(
                        geometry,
                        primitiveDef,
                        "KHR_gaussian_splatting:SH_DEGREE_\(degree)_COEF_\(coefficient)",
                    )
                )
            }
            if !anyPresent { break }
            guard attributes.allSatisfy({ $0 != nil }) else {
                throw GLTFError.invalidData(
                    "GLTFGaussianSplatLoaderExtension: Incomplete KHR_gaussian_splatting SH degree \(degree) coefficients."
                )
            }
            var band = GaussianSplatUtils.createPackedSphericalHarmonicsBand(count, degree)
            let words = GaussianSplatUtils.SH_BAND_WORDS[degree]
            let byteStride = words * 4
            for i in 0..<count {
                for coefficient in 0..<coefficientCount {
                    guard let attribute = attributes[coefficient] else { continue }
                    let targetOffset = i * byteStride + coefficient * 3
                    band.bytes[targetOffset] = UInt8(clamping: Int(attribute.getX(i) * 128 + 128))
                    band.bytes[targetOffset + 1] = UInt8(clamping: Int(attribute.getY(i) * 128 + 128))
                    band.bytes[targetOffset + 2] = UInt8(clamping: Int(attribute.getZ(i) * 128 + 128))
                }
            }
            var packed = [UInt32](repeating: 0, count: count * words)
            for index in 0..<packed.count {
                let base = index * 4
                packed[index] =
                    UInt32(band.bytes[base])
                    | (UInt32(band.bytes[base + 1]) << 8)
                    | (UInt32(band.bytes[base + 2]) << 16)
                    | (UInt32(band.bytes[base + 3]) << 24)
            }
            sphericalHarmonics["sh\(degree)"] = packed
        }
        let splatGeometry = try GaussianSplatUtils.createGaussianSplatGeometry(
            centers,
            covariances,
            colors,
            sphericalHarmonics,
        )
        let mesh = GaussianSplat(splatGeometry, options: GaussianSplat.Options())
        mesh.userData["gltfExtensions"] = [name: extensionDef]
        return mesh
    }

    private func gaussianAttribute(
        _ geometry: BufferGeometry,
        _ primitiveDef: [String: Any],
        _ semantic: String,
    ) throws -> any GeometryAttribute {
        guard let attribute = optionalGaussianAttribute(geometry, primitiveDef, semantic) else {
            throw GLTFError.invalidData(
                "GLTFGaussianSplatLoaderExtension: KHR_gaussian_splatting requires \(semantic)."
            )
        }
        return attribute
    }

    private func optionalGaussianAttribute(
        _ geometry: BufferGeometry,
        _ primitiveDef: [String: Any],
        _ semantic: String,
    ) -> (any GeometryAttribute)? {
        let attributes = primitiveDef["attributes"] as? [String: Any]
        guard attributes?[semantic] != nil else { return nil }
        let attributeName = semantic == "POSITION" ? "position" : semantic.lowercased()
        return geometry.attributes[attributeName]
    }
}
