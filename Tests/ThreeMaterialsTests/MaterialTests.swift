import CoreGraphics
import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath

@MainActor
@Suite("Material")
struct MaterialTests {
    @Test("Extending")
    func extending() {
        let object = Material()
        let base: EventDispatcher = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Material()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Material()
        #expect(object.type == "Material")
    }

    @Test("isMaterial")
    func isMaterial() {
        let object = Material()
        #expect(object.isMaterial)
    }

    @Test("dispose")
    func dispose() {
        let object = Material()
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let material = Material()
        expectBaseMaterialDefaults(material)
        #expect(material.type == "Material")
        #expect(material.defines.isEmpty)
    }

    @Test("dispose event")
    func disposeEvent() {
        let material = Material()
        var count = 0
        material.addEventListener("dispose") { _ in count += 1 }
        material.dispose()
        #expect(count == 1)
    }

    @Test("needsUpdate version")
    func needsUpdateVersion() {
        let material = Material()
        #expect(material.version == 0)
        material.needsUpdate = false
        #expect(material.version == 0)
        material.needsUpdate = true
        #expect(material.version == 1)
        material.needsUpdate = true
        #expect(material.version == 2)
    }

    @Test("alphaTest version")
    func alphaTestVersion() {
        let material = Material()
        material.alphaTest = 0.5
        #expect(material.version == 1)
        material.alphaTest = 0.75
        #expect(material.version == 1)
        material.alphaTest = 0
        #expect(material.version == 2)
    }

    @Test("customProgramCacheKey")
    func customProgramCacheKey() {
        let material = Material()
        let defaultKey = material.customProgramCacheKey()
        #expect(defaultKey == material.customProgramCacheKey())

        material.onBeforeCompile = { shader in
            shader.vertexShader = "// custom"
        }
        let customKey = material.customProgramCacheKey()
        #expect(customKey != defaultKey)
        #expect(customKey == material.customProgramCacheKey())

        material.onBeforeCompile = nil
        #expect(material.customProgramCacheKey() == defaultKey)
    }

    @Test("onBeforeCompile shader source")
    func onBeforeCompileShaderSource() {
        let material = Material()
        material.onBeforeCompile = { shader in
            shader.vertexShader = "// vertex\n" + shader.vertexShader
            shader.fragmentShader = "// fragment\n" + shader.fragmentShader
            shader.defines["CUSTOM"] = "1"
        }
        var source = ShaderSource(vertexShader: "void main() {}", fragmentShader: "void main() {}", defines: [:])
        material.onBeforeCompile?(&source)
        #expect(source.vertexShader == "// vertex\nvoid main() {}")
        #expect(source.fragmentShader == "// fragment\nvoid main() {}")
        #expect(source.defines["CUSTOM"] == "1")
    }

    @Test("onBuild callback")
    func onBuildCallback() {
        let material = Material()
        var built = false
        material.onBuild = { built = true }
        material.onBuild?()
        #expect(built)
    }

    @Test("copy")
    func copy() {
        let source = Material()
        source.name = "copied"
        source.type = "Custom"
        source.blending = AdditiveBlending
        source.side = DoubleSide
        source.vertexColors = true
        source.opacity = 0.5
        source.transparent = true
        source.alphaHash = true
        source.alphaTest = 0.25
        source.blendSrc = OneFactor
        source.blendDst = ZeroFactor
        source.blendEquation = SubtractEquation
        source.blendSrcAlpha = SrcColorFactor
        source.blendDstAlpha = DstColorFactor
        source.blendEquationAlpha = MaxEquation
        source.blendColor.setHex(0x112233)
        source.blendAlpha = 0.5
        source.depthFunc = GreaterDepth
        source.depthTest = false
        source.depthWrite = false
        source.stencilWriteMask = 0x0f
        source.stencilFunc = LessStencilFunc
        source.stencilRef = 3
        source.stencilFuncMask = 0x3f
        source.stencilFail = IncrementStencilOp
        source.stencilZFail = DecrementStencilOp
        source.stencilZPass = ReplaceStencilOp
        source.stencilWrite = true
        source.clippingPlanes = [Plane(Vector3(1, 0, 0), 2)]
        source.clipIntersection = true
        source.clipShadows = true
        source.shadowSide = BackSide
        source.colorWrite = false
        source.precision = .mediump
        source.polygonOffset = true
        source.polygonOffsetFactor = 2
        source.polygonOffsetUnits = 4
        source.dithering = true
        source.alphaToCoverage = true
        source.premultipliedAlpha = true
        source.forceSinglePass = true
        source.allowOverride = false
        source.visible = false
        source.toneMapped = false
        source.userData = ["phase": 1, "nested": ["value": 2]]

        let material = Material()
        material.copy(source)

        #expect(material.id != source.id)
        #expect(material.uuid != source.uuid)
        #expect(material.type == "Material")
        #expect(material.name == "copied")
        #expect(material.blending == AdditiveBlending)
        #expect(material.side == DoubleSide)
        #expect(material.vertexColors)
        #expect(material.opacity == 0.5)
        #expect(material.transparent)
        #expect(material.alphaHash)
        #expect(material.alphaTest == 0.25)
        #expect(material.blendSrc == OneFactor)
        #expect(material.blendDst == ZeroFactor)
        #expect(material.blendEquation == SubtractEquation)
        #expect(material.blendSrcAlpha == SrcColorFactor)
        #expect(material.blendDstAlpha == DstColorFactor)
        #expect(material.blendEquationAlpha == MaxEquation)
        #expect(material.blendColor == Color(0x112233))
        #expect(material.blendAlpha == 0.5)
        #expect(material.depthFunc == GreaterDepth)
        #expect(material.depthTest == false)
        #expect(material.depthWrite == false)
        #expect(material.stencilWriteMask == 0x0f)
        #expect(material.stencilFunc == LessStencilFunc)
        #expect(material.stencilRef == 3)
        #expect(material.stencilFuncMask == 0x3f)
        #expect(material.stencilFail == IncrementStencilOp)
        #expect(material.stencilZFail == DecrementStencilOp)
        #expect(material.stencilZPass == ReplaceStencilOp)
        #expect(material.stencilWrite)
        #expect(material.clippingPlanes == [Plane(Vector3(1, 0, 0), 2)])
        #expect(material.clipIntersection)
        #expect(material.clipShadows)
        #expect(material.shadowSide == BackSide)
        #expect(material.colorWrite == false)
        #expect(material.precision == .mediump)
        #expect(material.polygonOffset)
        #expect(material.polygonOffsetFactor == 2)
        #expect(material.polygonOffsetUnits == 4)
        #expect(material.dithering)
        #expect(material.alphaToCoverage)
        #expect(material.premultipliedAlpha)
        #expect(material.forceSinglePass)
        #expect(material.allowOverride == false)
        #expect(material.visible == false)
        #expect(material.toneMapped == false)
        #expect(material.userData["phase"] as? Int == 1)
        material.userData["phase"] = 2
        #expect(source.userData["phase"] as? Int == 1)
    }

    @Test("clone")
    func clone() {
        let source = Material()
        source.name = "source"
        source.opacity = 0.25

        let clone = source.clone()
        #expect(clone !== source)
        #expect(clone.id != source.id)
        #expect(clone.uuid != source.uuid)
        #expect(clone.type == "Material")
        #expect(clone.name == "source")
        #expect(clone.opacity == 0.25)
    }

    @Test("toJSON and fromJSON")
    func toJSONAndFromJSON() {
        let source = Material()
        source.name = "serialized"
        source.side = DoubleSide
        source.opacity = 0.4
        source.transparent = true
        source.shadowSide = BackSide
        source.precision = .highp
        source.clippingPlanes = [Plane(Vector3(0, 1, 0), -1)]
        source.userData = ["phase": 1]

        let json = source.toJSON()
        #expect(json["type"] as? String == "Material")
        #expect(json["name"] as? String == "serialized")
        #expect(json["side"] as? Int == Side.double.rawValue)
        #expect((json["opacity"] as? CGFloat) == 0.4)

        let material = Material()
        material.fromJSON(json)
        #expect(material.name == "serialized")
        #expect(material.side == DoubleSide)
        #expect(material.opacity == 0.4)
        #expect(material.transparent)
        #expect(material.shadowSide == BackSide)
        #expect(material.clippingPlanes == [Plane(Vector3(0, 1, 0), -1)])
        #expect(material.userData["phase"] as? Int == 1)
    }
}
