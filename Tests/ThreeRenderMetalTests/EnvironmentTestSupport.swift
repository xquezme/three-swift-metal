#if canImport(Metal)
    import Metal
    import ThreeCore
    import ThreeMath
    import ThreeTextures
    import CoreGraphics

    @MainActor
    enum EnvironmentFixture {
        static func equirectTexture(
            width: Int = 64,
            height: Int = 32,
            top: SIMD3<Double> = SIMD3(0.08, 0.25, 0.9),
            bottom: SIMD3<Double> = SIMD3(0.7, 0.15, 0.04),
            sun: SIMD3<Double> = SIMD3(5, 4.5, 3),
            sunCenter: SIMD2<Double> = SIMD2(0.75, 0.5),
        ) -> DataTexture {
            var values = [CGFloat](repeating: 0, count: width * height * 4)
            for y in 0..<height {
                let vSample = 1 - (CGFloat(y) + 0.5) / CGFloat(height)
                let base = SIMD3<Double>(
                    bottom.x + (top.x - bottom.x) * vSample,
                    bottom.y + (top.y - bottom.y) * vSample,
                    bottom.z + (top.z - bottom.z) * vSample,
                )
                for x in 0..<width {
                    let u = (CGFloat(x) + 0.5) / CGFloat(width)
                    var color = base
                    var du = abs(u - sunCenter.x)
                    du = min(du, 1 - du)
                    let dv = abs(vSample - sunCenter.y)
                    let distance = (du * du + dv * dv).squareRoot()
                    if distance < 0.09 {
                        color = sun
                    }
                    let index = (y * width + x) * 4
                    values[index] = color.x
                    values[index + 1] = color.y
                    values[index + 2] = color.z
                    values[index + 3] = 1
                }
            }
            let texture = DataTexture(
                TypedArray(values, kind: .float32),
                width,
                height,
                RGBAFormat,
                FloatType,
                EquirectangularReflectionMapping,
                RepeatWrapping,
                ClampToEdgeWrapping,
                LinearFilter,
                LinearFilter,
                1,
                LinearSRGBColorSpace,
            )
            texture.flipY = true
            return texture
        }

        static func solidCubeFaces(
            colors: [SIMD3<Double>]
        ) -> CubeTexture {
            let faces: [ImageSource] = colors.map { color in
                var bytes = [UInt8](repeating: 255, count: 4 * 4 * 4)
                for index in 0..<16 {
                    bytes[index * 4] = UInt8(min(max(color.x, 0), 1) * 255)
                    bytes[index * 4 + 1] = UInt8(min(max(color.y, 0), 1) * 255)
                    bytes[index * 4 + 2] = UInt8(min(max(color.z, 0), 1) * 255)
                }
                return ImageSource.data(Data(bytes), width: 4, height: 4)
            }
            let texture = CubeTexture(
                faces,
                CubeReflectionMapping,
                .clampToEdge,
                .clampToEdge,
                .linear,
                .linear,
                .rgba,
                UnsignedByteType,
                1,
                SRGBColorSpace,
            )
            texture.generateMipmaps = false
            return texture
        }
    }
#endif
