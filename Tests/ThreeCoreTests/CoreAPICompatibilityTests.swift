import CoreGraphics
import Foundation
import Synchronization
import Testing
import ThreeMath

@testable import ThreeCore

@MainActor
@Suite("Core API compatibility")
struct CoreAPICompatibilityTests {
    @Test("WebGL render target aliases and array target")
    func webGLRenderTargets() {
        let target: WebGLRenderTarget = RenderTarget(64, 32)
        #expect(target.width == 64)
        #expect(target.height == 32)

        let target3D: WebGL3DRenderTarget = RenderTarget3D(16, 16, 8)
        #expect(target3D.depth == 8)
        #expect(target3D.texture.isData3DTexture)

        let optionsTarget = WebGL3DRenderTarget(1, 1, 1, .init(magFilter: NearestFilter))
        #expect(optionsTarget.width == 1)
        #expect(optionsTarget.height == 1)
        #expect(optionsTarget.depth == 1)
        #expect(optionsTarget.texture.magFilter == NearestFilter)
        #expect(optionsTarget.texture.isData3DTexture)

        let arrayTarget = WebGLArrayRenderTarget(32, 16, 4)
        #expect(arrayTarget.isWebGLArrayRenderTarget)
        #expect(arrayTarget.depth == 4)
        #expect(arrayTarget.texture.isArrayTexture)
        #expect(arrayTarget.texture.image.depth == 4)
        let cloned = arrayTarget.clone()
        #expect(cloned.depth == 4)
        #expect(cloned.texture.isArrayTexture)
        let arrayOptionsTarget = WebGLArrayRenderTarget(1, 1, 1, .init(magFilter: NearestFilter))
        #expect(arrayOptionsTarget.width == 1 && arrayOptionsTarget.height == 1 && arrayOptionsTarget.depth == 1)
        #expect(arrayOptionsTarget.texture.magFilter == NearestFilter)
        #expect((arrayOptionsTarget as Any) is WebGLRenderTarget)
    }

    @Test("UniformsUtils clones and merges uniforms")
    func uniformsUtils() {
        let color = Color(0x112233)
        let vector = Vector2(1, 2)
        let source: [String: Uniform] = [
            "color": Uniform(color),
            "vector": Uniform(vector),
            "list": Uniform([Color(1, 0, 0), Color(0, 1, 0)]),
            "number": Uniform(CGFloat(2.5)),
        ]
        let cloned = UniformsUtils.cloneUniforms(source)
        #expect(cloned["color"] !== source["color"])
        #expect(cloned["vector"] !== source["vector"])
        #expect(cloned["list"] !== source["list"])
        if var clonedColor = cloned["color"]?.value as? Color {
            #expect(clonedColor.r == color.r)
            clonedColor.r = 0.5
            #expect(color.r != 0.5)
        } else {
            Issue.record("missing cloned color")
        }
        if let clonedList = cloned["list"]?.value as? [Any] {
            #expect(clonedList.count == 2)
            #expect((clonedList[0] as? Color) != nil)
        } else {
            Issue.record("missing cloned array")
        }

        let merged = UniformsUtils.mergeUniforms([
            ["a": Uniform(CGFloat(1))],
            ["b": Uniform(CGFloat(2)), "a": Uniform(CGFloat(3))],
        ])
        #expect(merged["a"]?.value as? CGFloat == 3)
        #expect(merged["b"]?.value as? CGFloat == 2)

        let group = UniformsGroup()
        group.add(Uniform(CGFloat(1)))
        let groups = UniformsUtils.cloneUniformsGroups([group])
        #expect(groups.count == 1)
        #expect(groups[0] !== group)
        #expect(groups[0].uniforms.count == 1)
    }

    @Test("UniformsLib exposes shared uniform groups")
    func uniformsLib() {
        #expect(UniformsLib.common["diffuse"] != nil)
        #expect(UniformsLib.common["opacity"] != nil)
        #expect(UniformsLib.envmap["ior"]?.value as? CGFloat == 1.5)
        #expect(UniformsLib.lights["pointLights"] != nil)
        #expect(UniformsLib.fog["fogFar"]?.value as? CGFloat == 2000)
    }

    @Test("Console utilities route messages and warnOnce deduplicates")
    func consoleUtilities() {
        let received = Mutex<[(String, String)]>([])
        setConsoleFunction { method, message in
            received.withLock { $0.append((method, message)) }
        }
        defer { setConsoleFunction(nil) }

        #expect(getConsoleFunction() != nil)
        log("hello", "world")
        warn("careful")
        error("bad")
        warnOnce("duplicate")
        warnOnce("duplicate")
        warnOnce("different")

        let snapshot = received.withLock { $0 }
        #expect(snapshot.count == 5)
        #expect(snapshot[0].0 == "log")
        #expect(snapshot[0].1 == "hello world")
        #expect(snapshot[1].0 == "warn")
        #expect(snapshot[2].0 == "error")
        #expect(snapshot[3].1 == "duplicate")
        #expect(snapshot[4].1 == "different")
    }
}
