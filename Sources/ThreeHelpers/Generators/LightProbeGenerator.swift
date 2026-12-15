import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

public enum LightProbeGeneratorError: Error, Equatable, Sendable {
    case invalidCubeTexture
}

/// Generates spherical-harmonic light probes from cube environments.
///
/// ```js
/// const probe = LightProbeGenerator.fromCubeTexture( cubeTexture );
/// ```
///
/// ```swift
/// let probe = try LightProbeGenerator.fromCubeTexture(cubeTexture)
/// ```
@MainActor
public enum LightProbeGenerator {
    public static func fromCubeTexture(_ cubeTexture: CubeTexture) throws -> LightProbe {
        let images = cubeTexture.images
        guard images.count >= 6 else {
            throw LightProbeGeneratorError.invalidCubeTexture
        }
        var faces: [[CGFloat]] = []
        var imageWidth = 0
        for index in 0..<6 {
            let size = images[index].size
            guard size.width > 0, size.height > 0 else {
                throw LightProbeGeneratorError.invalidCubeTexture
            }
            imageWidth = size.width
            faces.append(try rgbaFloats(from: images[index]))
        }
        return try accumulate(
            faces: faces,
            imageWidth: imageWidth,
            colorSpace: cubeTexture.colorSpace,
            flip: 1,
        )
    }

    public static func fromCubeRenderTarget(
        _ renderer: MetalRenderer,
        _ cubeRenderTarget: MetalCubeRenderTarget,
    ) async throws -> LightProbe {
        var faces: [[CGFloat]] = []
        for face in 0..<6 {
            faces.append(try cubeRenderTarget.readFaceRGBA(face: face).map { CGFloat($0) })
        }
        return try accumulate(
            faces: faces,
            imageWidth: cubeRenderTarget.width,
            colorSpace: cubeRenderTarget.texture.colorSpace,
            flip: 1,
        )
    }

    private static func accumulate(
        faces: [[CGFloat]],
        imageWidth: Int,
        colorSpace: ColorSpace,
        flip: CGFloat,
    ) throws -> LightProbe {
        guard imageWidth > 0 else {
            throw LightProbeGeneratorError.invalidCubeTexture
        }
        let pixelSize = CGFloat(2) / CGFloat(imageWidth)
        var totalWeight: CGFloat = 0
        var coefficients = [Vector3](repeating: Vector3(), count: 9)
        var coord = Vector3()
        var dir = Vector3()
        var shBasis = [CGFloat](repeating: 0, count: 9)
        for faceIndex in 0..<6 {
            let data = faces[faceIndex]
            let pixelCount = imageWidth * imageWidth
            for pixelIndex in 0..<pixelCount {
                let offset = pixelIndex * 4
                guard offset + 2 < data.count else { continue }
                var color = Color(data[offset], data[offset + 1], data[offset + 2])
                if colorSpace == SRGBColorSpace {
                    color.convertSRGBToLinear()
                }
                let col = (-1 + (CGFloat(pixelIndex % imageWidth) + 0.5) * pixelSize) * flip
                let row = 1 - (CGFloat(pixelIndex / imageWidth) + 0.5) * pixelSize
                switch faceIndex {
                case 0: coord.set(-1, row, -col)
                case 1: coord.set(1, row, col)
                case 2: coord.set(-col, 1, -row)
                case 3: coord.set(-col, -1, row)
                case 4: coord.set(-col, row, 1)
                default: coord.set(col, row, -1)
                }
                let lengthSq = coord.lengthSq()
                let weight = 4 / (sqrt(lengthSq) * lengthSq)
                totalWeight += weight
                dir.copy(coord)
                dir.normalize()
                SphericalHarmonics3.getBasisAt(dir, &shBasis)
                for index in 0..<9 {
                    var value = coefficients[index]
                    value.x += shBasis[index] * color.r * weight
                    value.y += shBasis[index] * color.g * weight
                    value.z += shBasis[index] * color.b * weight
                    coefficients[index] = value
                }
            }
        }
        let norm = (4 * CGFloat.pi) / totalWeight
        for index in 0..<9 {
            coefficients[index].multiplyScalar(norm)
        }
        var sh = SphericalHarmonics3()
        sh.set(coefficients)
        return LightProbe(sh)
    }

    private static func rgbaFloats(from source: ImageSource) throws -> [CGFloat] {
        guard case .cgImage(let image) = source else {
            throw LightProbeGeneratorError.invalidCubeTexture
        }
        let width = image.width
        let height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        guard
            let context = CGContext(
                data: &bytes,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue,
            )
        else {
            throw LightProbeGeneratorError.invalidCubeTexture
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        var floats = [CGFloat](repeating: 0, count: bytes.count)
        for index in 0..<bytes.count {
            floats[index] = CGFloat(bytes[index]) / 255
        }
        return floats
    }
}
