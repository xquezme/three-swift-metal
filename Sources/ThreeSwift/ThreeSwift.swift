@_exported import ThreeAnimation
@_exported import ThreeAudio
@_exported import ThreeControls
@_exported import ThreeCore
@_exported import ThreeCurves
@_exported import ThreeDSL
@_exported import ThreeExporters
@_exported import ThreeGeometries
@_exported import ThreeHelpers
@_exported import ThreeLoaders
@_exported import ThreeMacros
@_exported import ThreeMaterials
@_exported import ThreeMath
@_exported import ThreeNodes
@_exported import ThreeObjects
@_exported import ThreePostprocessing
@_exported import ThreeRenderMetal
@_exported import ThreeTextures

/// Migration alias for the Three.js `WebGLRenderer` type.
///
/// ThreeSwift renders only with Metal, so `WebGLRenderer` maps to `MetalRenderer`.
/// Use this alias when translating code that names the Three.js renderer directly.
public typealias WebGLRenderer = ThreeRenderMetal.MetalRenderer
