// Verifies every public export of the Three.js core entry point exists in ThreeSwift.
// Usage: swift Scripts/check-api-parity.swift

import Foundation

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()

let coreExports = [
    "AmbientLight", "AnimationAction", "AnimationClip", "AnimationLoader", "AnimationMixer", "AnimationObjectGroup",
    "AnimationUtils", "ArcCurve", "ArrayCamera", "ArrowHelper", "Audio", "AudioAnalyser",
    "AudioContext", "AudioListener", "AudioLoader", "AxesHelper", "BatchedMesh", "BezierInterpolant",
    "Bone", "BooleanKeyframeTrack", "Box2", "Box3", "Box3Helper", "BoxGeometry",
    "BoxHelper", "BufferAttribute", "BufferGeometry", "BufferGeometryLoader", "Cache", "Camera",
    "CameraHelper", "CanvasTexture", "CapsuleGeometry", "CatmullRomCurve3", "CircleGeometry", "Clock",
    "Color", "ColorKeyframeTrack", "ColorManagement", "CompressedArrayTexture", "CompressedCubeTexture",
    "CompressedTexture",
    "CompressedTextureLoader", "ConeGeometry", "Controls", "CubeCamera", "CubeDepthTexture", "CubeTexture",
    "CubeTextureLoader", "CubicBezierCurve", "CubicBezierCurve3", "CubicInterpolant", "Curve", "CurvePath",
    "CylinderGeometry", "Cylindrical", "Data3DTexture", "DataArrayTexture", "DataTexture", "DataTextureLoader",
    "DataUtils", "DefaultLoadingManager", "DepthTexture", "DirectionalLight", "DirectionalLightHelper",
    "DiscreteInterpolant",
    "DodecahedronGeometry", "EdgesGeometry", "EllipseCurve", "Euler", "EventDispatcher", "ExternalTexture",
    "ExtrudeGeometry", "FileLoader", "Float16BufferAttribute", "Float32BufferAttribute", "Fog", "FogExp2",
    "FramebufferTexture", "Frustum", "FrustumArray", "GLBufferAttribute", "GridHelper", "Group",
    "HTMLTexture", "HemisphereLight", "HemisphereLightHelper", "IcosahedronGeometry", "ImageBitmapLoader",
    "ImageLoader",
    "ImageUtils", "InstancedBufferAttribute", "InstancedBufferGeometry", "InstancedInterleavedBuffer", "InstancedMesh",
    "Int16BufferAttribute",
    "Int32BufferAttribute", "Int8BufferAttribute", "InterleavedBuffer", "InterleavedBufferAttribute", "Interpolant",
    "KeyframeTrack",
    "LOD", "LatheGeometry", "Layers", "Light", "LightProbe", "LightShadow",
    "Line", "Line3", "LineBasicMaterial", "LineCurve", "LineCurve3", "LineDashedMaterial",
    "LineLoop", "LineSegments", "LinearInterpolant", "Loader", "LoaderUtils", "LoadingManager",
    "Material", "MaterialLoader", "MathUtils", "Matrix2", "Matrix3", "Matrix4",
    "Mesh", "MeshBasicMaterial", "MeshDepthMaterial", "MeshDistanceMaterial", "MeshLambertMaterial",
    "MeshMatcapMaterial",
    "MeshNormalMaterial", "MeshPhongMaterial", "MeshPhysicalMaterial", "MeshStandardMaterial", "MeshToonMaterial",
    "NumberKeyframeTrack",
    "Object3D", "ObjectLoader", "OctahedronGeometry", "OrthographicCamera", "PMREMGenerator", "Path",
    "PerspectiveCamera", "Plane", "PlaneGeometry", "PlaneHelper", "PointLight", "PointLightHelper",
    "Points", "PointsMaterial", "PolarGridHelper", "PolyhedronGeometry", "PositionalAudio", "PropertyBinding",
    "PropertyMixer", "QuadraticBezierCurve", "QuadraticBezierCurve3", "Quaternion", "QuaternionKeyframeTrack",
    "QuaternionLinearInterpolant",
    "RawShaderMaterial", "Ray", "Raycaster", "RectAreaLight", "RenderTarget", "RenderTarget3D",
    "RingGeometry", "Scene", "ShaderChunk", "ShaderLib", "ShaderMaterial", "ShadowMaterial",
    "Shape", "ShapeGeometry", "ShapePath", "ShapeUtils", "Skeleton", "SkeletonHelper",
    "SkinnedMesh", "Source", "Sphere", "SphereGeometry", "Spherical", "SphericalHarmonics3",
    "SplineCurve", "SpotLight", "SpotLightHelper", "Sprite", "SpriteMaterial", "StereoCamera",
    "StringKeyframeTrack", "TetrahedronGeometry", "Texture", "TextureLoader", "TextureSource", "TextureUtils",
    "Timer", "TorusGeometry", "TorusKnotGeometry", "Triangle", "TubeGeometry", "Uint16BufferAttribute",
    "Uint32BufferAttribute", "Uint8BufferAttribute", "Uint8ClampedBufferAttribute", "Uniform", "UniformsGroup",
    "UniformsLib",
    "UniformsUtils", "Vector2", "Vector3", "Vector4", "VectorKeyframeTrack", "VideoFrameTexture",
    "VideoTexture", "WebGL3DRenderTarget", "WebGLArrayRenderTarget", "WebGLCubeRenderTarget", "WebGLRenderTarget",
    "WebGLRenderer",
    "WebGLUtils", "WebXRController", "WireframeGeometry", "createCanvasElement", "error", "getConsoleFunction",
    "log", "setConsoleFunction", "warn", "warnOnce",
]

func strippedSource(_ text: String) -> String {
    var result = ""
    var index = text.startIndex
    var inLineComment = false
    var blockDepth = 0
    var inString = false
    var inMultilineString = false
    var escaped = false
    while index < text.endIndex {
        let character = text[index]
        let next = text.index(after: index)
        if inLineComment {
            if character == "\n" {
                inLineComment = false
                result.append(character)
            }
            index = next
            continue
        }
        if blockDepth > 0 {
            if character == "/" && next < text.endIndex && text[next] == "*" {
                blockDepth += 1
                index = text.index(after: next)
                continue
            }
            if character == "*" && next < text.endIndex && text[next] == "/" {
                blockDepth -= 1
                index = text.index(after: next)
                continue
            }
            index = next
            continue
        }
        if inString {
            if escaped {
                escaped = false
                index = next
                continue
            }
            if character == "\\" && !inMultilineString {
                escaped = true
                index = next
                continue
            }
            if inMultilineString {
                if character == "#" && next < text.endIndex && text[next] == "\"" {
                    let third = text.index(after: next)
                    if third < text.endIndex && text[third] == "\"" {
                        let fourth = text.index(after: third)
                        if fourth < text.endIndex && text[fourth] == "#" {
                            inString = false
                            inMultilineString = false
                            index = text.index(after: fourth)
                            continue
                        }
                    }
                }
            } else if character == "\"" {
                inString = false
                index = next
                continue
            }
            index = next
            continue
        }
        if character == "/" && next < text.endIndex && text[next] == "/" {
            inLineComment = true
            index = text.index(after: next)
            continue
        }
        if character == "/" && next < text.endIndex && text[next] == "*" {
            blockDepth = 1
            index = text.index(after: next)
            continue
        }
        if character == "#" {
            let second = next
            if second < text.endIndex && text[second] == "\"" {
                let third = text.index(after: second)
                if third < text.endIndex && text[third] == "\"" {
                    let fourth = text.index(after: third)
                    if fourth < text.endIndex && text[fourth] == "\"" {
                        inString = true
                        inMultilineString = true
                        index = text.index(after: fourth)
                        continue
                    }
                }
            }
        }
        if character == "\"" {
            let third = next < text.endIndex ? text.index(after: next) : next
            if next < text.endIndex && text[next] == "\"" && third < text.endIndex && text[third] == "\"" {
                inString = true
                inMultilineString = true
                index = text.index(after: third)
                continue
            }
            inString = true
            inMultilineString = false
            index = next
            continue
        }
        result.append(character)
        index = next
    }
    return result
}

let sourceRoot = root.appendingPathComponent("Sources")
let enumerator = FileManager.default.enumerator(at: sourceRoot, includingPropertiesForKeys: nil)
var publicSource = ""
while let url = enumerator?.nextObject() as? URL {
    guard url.pathExtension == "swift" else { continue }
    if let text = try? String(contentsOf: url, encoding: .utf8) {
        publicSource += strippedSource(text) + "\n"
    }
}
let nsSource = publicSource as NSString
var missing: [String] = []
for name in coreExports {
    let pattern =
        "\\b(?:public|open)\\s+(?:final\\s+|open\\s+|nonisolated\\s+|static\\s+|class\\s+|override\\s+|convenience\\s+|required\\s+|mutating\\s+|weak\\s+|unowned\\s+)*(?:class|struct|enum|protocol|actor|typealias|func|let|var)\\s+"
        + NSRegularExpression.escapedPattern(for: name) + "\\b"
    guard let regex = try? NSRegularExpression(pattern: pattern) else {
        missing.append(name)
        continue
    }
    let range = NSRange(location: 0, length: nsSource.length)
    if regex.firstMatch(in: publicSource, range: range) == nil {
        missing.append(name)
    }
}
if missing.isEmpty {
    print("API parity ok: \(coreExports.count)/\(coreExports.count) core Three.js public exports present")
} else {
    for name in missing.sorted() {
        print("ERROR: missing Three.js core public API: \(name)")
    }
    exit(1)
}
