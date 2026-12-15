import CoreGraphics
import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeTextures

func expectClose(_ actual: CGFloat, _ expected: CGFloat, tolerance: CGFloat = 1e-5) {
    let limit = tolerance * max(1, abs(expected))
    #expect(abs(actual - expected) <= limit, "expected \(expected), got \(actual)")
}

func expectClose(_ actual: Vector2, _ expected: Vector2, tolerance: CGFloat = 1e-5) {
    expectClose(actual.x, expected.x, tolerance: tolerance)
    expectClose(actual.y, expected.y, tolerance: tolerance)
}

@MainActor
func expectBaseMaterialDefaults(_ material: Material, transparent: Bool = false, forceSinglePass: Bool = false) {
    #expect(material.id >= 0)
    #expect(!material.uuid.isEmpty)
    #expect(material.name == "")
    #expect(material.blending == NormalBlending)
    #expect(material.side == FrontSide)
    #expect(material.vertexColors == false)
    #expect(material.opacity == 1)
    #expect(material.transparent == transparent)
    #expect(material.alphaHash == false)
    #expect(material.alphaTest == 0)
    #expect(material.blendSrc == SrcAlphaFactor)
    #expect(material.blendDst == OneMinusSrcAlphaFactor)
    #expect(material.blendEquation == AddEquation)
    #expect(material.blendSrcAlpha == nil)
    #expect(material.blendDstAlpha == nil)
    #expect(material.blendEquationAlpha == nil)
    #expect(material.blendColor == Color(0, 0, 0))
    #expect(material.blendAlpha == 0)
    #expect(material.depthFunc == LessEqualDepth)
    #expect(material.depthTest)
    #expect(material.depthWrite)
    #expect(material.stencilWriteMask == 0xff)
    #expect(material.stencilFunc == AlwaysStencilFunc)
    #expect(material.stencilRef == 0)
    #expect(material.stencilFuncMask == 0xff)
    #expect(material.stencilFail == KeepStencilOp)
    #expect(material.stencilZFail == KeepStencilOp)
    #expect(material.stencilZPass == KeepStencilOp)
    #expect(material.stencilWrite == false)
    #expect(material.clippingPlanes == nil)
    #expect(material.clipIntersection == false)
    #expect(material.clipShadows == false)
    #expect(material.shadowSide == nil)
    #expect(material.colorWrite)
    #expect(material.precision == nil)
    #expect(material.polygonOffset == false)
    #expect(material.polygonOffsetFactor == 0)
    #expect(material.polygonOffsetUnits == 0)
    #expect(material.dithering == false)
    #expect(material.alphaToCoverage == false)
    #expect(material.premultipliedAlpha == false)
    #expect(material.forceSinglePass == forceSinglePass)
    #expect(material.allowOverride)
    #expect(material.visible)
    #expect(material.toneMapped)
    #expect(material.userData.isEmpty)
    #expect(material.version == 0)
    #expect(material.needsUpdate == false)
    #expect(material.isMaterial)
    #expect(material.onBeforeCompile == nil)
    #expect(material.onBeforeRender == nil)
    #expect(material.onBuild == nil)
}

func expectClose(_ actual: Float, _ expected: Float, tolerance: Float = 1e-5) {
    expectClose(CGFloat(actual), CGFloat(expected), tolerance: CGFloat(tolerance))
}
