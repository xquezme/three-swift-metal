import Foundation
import ThreeSwift

@objc(TSWGPUComputationVariable)
@MainActor
public final class TSWGPUComputationVariable: NSObject {
    let value: GPUComputationRenderer.Variable
    init(value: GPUComputationRenderer.Variable) {
        self.value = value
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var computeFragmentShader: String { value.computeFragmentShader }
    @objc public var dependencyCount: Int { value.dependencies.count }
    @objc public var needsUpdate: Bool {
        get { value.needsUpdate }
        set { value.needsUpdate = newValue }
    }
}

@objc(TSWGPUComputationRenderer)
@MainActor
public final class TSWGPUComputationRenderer: NSObject {
    private let value: GPUComputationRenderer
    @objc(initWithSizeX:sizeY:renderer:) public init(sizeX: Int, sizeY: Int, renderer: TSWOffscreenRenderer) {
        value = GPUComputationRenderer(sizeX: sizeX, sizeY: sizeY, renderer: renderer.renderer!)
        super.init()
    }
    @objc public var sizeX: Int { value.sizeX }
    @objc public var sizeY: Int { value.sizeY }
    @objc public var variableCount: Int { value.variables.count }
    @objc public var currentTextureIndex: Int { value.currentTextureIndex }
    @objc public var error: String? { value.error }
    @objc(addVariableName:fragmentShader:texture:) public func addVariable(
        _ name: String,
        _ fragmentShader: String,
        _ texture: TSWDataTexture?,
    ) -> TSWGPUComputationVariable {
        TSWGPUComputationVariable(value: value.addVariable(name, fragmentShader, texture?.texture as? DataTexture))
    }
    @objc public func initialize() -> String? { value.initialize() }
    @objc public func compute() { value.compute() }
    @objc public func createTexture() -> TSWDataTexture { TSWDataTexture(texture: value.createTexture()) }
    @objc(addResolutionDefine:) public func addResolutionDefine(_ shader: String) -> String {
        value.addResolutionDefine(shader)
    }
    @objc public func dispose() { value.dispose() }
}
