#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import ThreeTextures
    import CoreGraphics
    @testable import ThreeRenderMetal

    @MainActor
    private func makeEquirectTexture(
        width: Int = 64,
        height: Int = 32,
        top: SIMD3<Double> = SIMD3(0.1, 0.3, 1.0),
        bottom: SIMD3<Double> = SIMD3(0.8, 0.2, 0.05),
        sun: SIMD3<Double> = SIMD3(4, 3.5, 2.5),
        sunCenter: SIMD2<Double> = SIMD2(0.25, 0.5),
    ) -> DataTexture {
        var values = [CGFloat](repeating: 0, count: width * height * 4)
        for y in 0..<height {
            let v = (CGFloat(y) + 0.5) / CGFloat(height)
            let base = SIMD3<Double>(
                bottom.x + (top.x - bottom.x) * v,
                bottom.y + (top.y - bottom.y) * v,
                bottom.z + (top.z - bottom.z) * v,
            )
            for x in 0..<width {
                let u = (CGFloat(x) + 0.5) / CGFloat(width)
                var color = base
                var du = abs(u - sunCenter.x)
                du = min(du, 1 - du)
                let dv = abs(v - sunCenter.y)
                let distance = (du * du + dv * dv).squareRoot()
                if distance < 0.08 {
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

    @MainActor
    @Suite("PMREMGeneratorTests")
    struct PMREMTests {
        @Test("PMREMGenerator converts an equirectangular texture and disposes")
        func equirectangularConversion() throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(offscreenWidth: 8, offscreenHeight: 8)
            let generator = PMREMGenerator(renderer: renderer)
            generator.compileEquirectangularShader()
            generator.compileCubemapShader()
            let texture = makeEquirectTexture()
            let target = try generator.fromEquirectangular(texture)
            #expect(target.width == 256)
            #expect(target.mipLevelCount == 6)
            #expect(target.texture.isPMREMTexture)
            #expect(target.texture.isRenderTargetTexture)
            #expect(target.texture.isCubeTexture)
            #expect(target.texture.mipmaps.count == 6)
            #expect(target.texture.colorSpace == LinearSRGBColorSpace)
            #expect(renderer.sceneRenderer.textureUploader.cubeResource(for: target.texture) != nil)
            let resource = renderer.sceneRenderer.textureUploader.cubeResource(for: target.texture)
            #expect(resource?.mipLevelCount == 6)
            #expect(resource?.isCube == true)
            #expect(PMREMGenerator.lodToRoughness(lod: 0, maxLod: 5) == 0)
            #expect(abs(PMREMGenerator.lodToRoughness(lod: 5, maxLod: 5) - 1) < 0.0001)
            #expect(PMREMGenerator.lodToRoughness(lod: 1, maxLod: 0) == 0)

            target.dispose()
            #expect(target.isDisposed)
            #expect(renderer.sceneRenderer.textureUploader.cubeResource(for: target.texture) == nil)
            generator.dispose()
        }
    }
#endif
