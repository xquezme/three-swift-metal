import Testing
import ThreeMaterials

@MainActor
@Suite("Materials")
struct MaterialsTests {
    @Test("registry creates every built-in material")
    func registry() {
        for typeName in Materials.typeNames {
            let material = Materials.create(typeName)
            #expect(material != nil)
            #expect(material?.type == typeName)
        }
        #expect(Materials.create("UnknownMaterial") == nil)
    }

    @Test("declared material types")
    func declaredTypes() {
        #expect(MeshBasicMaterial().isMeshBasicMaterial)
        #expect(MeshDepthMaterial().isMeshDepthMaterial)
        #expect(MeshDistanceMaterial().isMeshDistanceMaterial)
        #expect(MeshLambertMaterial().isMeshLambertMaterial)
        #expect(MeshMatcapMaterial().isMeshMatcapMaterial)
        #expect(MeshNormalMaterial().isMeshNormalMaterial)
        #expect(MeshPhongMaterial().isMeshPhongMaterial)
        #expect(MeshPhysicalMaterial().isMeshPhysicalMaterial)
        #expect(MeshStandardMaterial().isMeshStandardMaterial)
        #expect(MeshToonMaterial().isMeshToonMaterial)
        #expect(PointsMaterial().isPointsMaterial)
        #expect(LineBasicMaterial().isLineBasicMaterial)
        #expect(LineDashedMaterial().isLineDashedMaterial)
        #expect(LineDashedMaterial().isLineBasicMaterial)
        #expect(SpriteMaterial().isSpriteMaterial)
        #expect(ShadowMaterial().isShadowMaterial)
        #expect(ShaderMaterial().isShaderMaterial)
        #expect(RawShaderMaterial().isRawShaderMaterial)
        #expect(RawShaderMaterial().isShaderMaterial)
    }

    @Test("enum raw values match Three.js constants")
    func enumRawValues() {
        #expect(FrontSide.rawValue == 0)
        #expect(BackSide.rawValue == 1)
        #expect(DoubleSide.rawValue == 2)
        #expect(NoBlending.rawValue == 0)
        #expect(NormalBlending.rawValue == 1)
        #expect(AdditiveBlending.rawValue == 2)
        #expect(SubtractiveBlending.rawValue == 3)
        #expect(MultiplyBlending.rawValue == 4)
        #expect(CustomBlending.rawValue == 5)
        #expect(MaterialBlending.rawValue == 6)
        #expect(AddEquation.rawValue == 100)
        #expect(SrcAlphaFactor.rawValue == 204)
        #expect(OneMinusSrcAlphaFactor.rawValue == 205)
        #expect(LessEqualDepth.rawValue == 3)
        #expect(MultiplyOperation.rawValue == 0)
        #expect(BasicDepthPacking.rawValue == 3200)
        #expect(RGBADepthPacking.rawValue == 3201)
        #expect(TangentSpaceNormalMap.rawValue == 0)
        #expect(KeepStencilOp.rawValue == 7680)
        #expect(AlwaysStencilFunc.rawValue == 519)
        #expect(GLSL1.rawValue == "100")
        #expect(GLSL3.rawValue == "300 es")
    }
}
