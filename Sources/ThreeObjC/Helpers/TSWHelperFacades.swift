import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWSceneUtils)
@MainActor
public final class TSWSceneUtils: NSObject {
    @objc(createMultiMaterialObject:materials:) public static func createMultiMaterialObject(
        _ geometry: TSWGeometry,
        materials: [TSWMaterial],
    ) -> TSWObject3D {
        TSWObject3D(object: SceneUtils.createMultiMaterialObject(geometry.geometry, materials.map(\.material)))
    }
    @objc(createMeshesFromInstancedMesh:) public static func createMeshesFromInstancedMesh(
        _ mesh: TSWInstancedMesh
    ) -> TSWGroup {
        TSWGroup(group: SceneUtils.createMeshesFromInstancedMesh(mesh.object as! InstancedMesh))
    }
    @objc(createMeshesFromMultiMaterialMesh:) public static func createMeshesFromMultiMaterialMesh(
        _ mesh: TSWMesh
    ) -> TSWObject3D {
        guard let built = SceneUtils.createMeshesFromMultiMaterialMesh(mesh.mesh) as? Mesh else {
            return TSWObject3D(object: Object3D())
        }
        return TSWObject3D(object: built)
    }
    @objc(traverse:) public static func traverse(_ object: TSWObject3D) -> [TSWObject3D] {
        SceneUtils.traverseGenerator(object.object).map(TSWObject3D.init(object:))
    }
    @objc(traverseVisible:) public static func traverseVisible(_ object: TSWObject3D) -> [TSWObject3D] {
        SceneUtils.traverseVisibleGenerator(object.object).map(TSWObject3D.init(object:))
    }
}

@objc(TSWLDrawUtils)
@MainActor
public final class TSWLDrawUtils: NSObject {
    @objc(mergeObject:) public static func mergeObject(_ object: TSWObject3D) -> TSWGroup {
        let group = LDrawUtils.mergeObject(object.object)
        return TSWGroup(group: group)
    }
}

@objc(TSWTextureHelper)
@MainActor
public final class TSWTextureHelper: TSWObject3D {
    public override init() {
        super.init(object: TextureHelper(Texture()))
    }
    @objc(initWithTexture:width:height:depth:) public init(
        texture: TSWTexture,
        width: CGFloat,
        height: CGFloat,
        depth: CGFloat,
    ) {
        super.init(object: TextureHelper(texture.texture, width: width, height: height, depth: depth))
    }
}

@objc(TSWUVsDebug)
@MainActor
public final class TSWUVsDebug: NSObject {
    @objc(createImageForGeometry:size:) public static func createImage(
        for geometry: TSWGeometry,
        size: Int,
    ) -> CGImage? {
        UVsDebug.createImage(for: geometry.geometry, size: size)
    }
}

@objc(TSWLightProbeGenerator)
@MainActor
public final class TSWLightProbeGenerator: NSObject {
    @objc(fromCubeTexture:error:) public static func fromCubeTexture(_ texture: TSWCubeTexture) throws -> TSWObject3D {
        TSWObject3D(object: try LightProbeGenerator.fromCubeTexture(texture.texture as! CubeTexture))
    }
}

@objc(TSWCSMFrustum)
@MainActor
public final class TSWCSMFrustum: NSObject {
    var value: CSMFrustum
    public override init() {
        value = CSMFrustum()
        super.init()
    }
    init(value: CSMFrustum) {
        self.value = value
        super.init()
    }
    @objc public var zNear: CGFloat {
        get { value.zNear }
        set { value.zNear = newValue }
    }
    @objc public var zFar: CGFloat {
        get { value.zFar }
        set { value.zFar = newValue }
    }
    @objc public var nearVertices: [TSWVector3] { value.vertices.near.map { TSWVector3(value: $0) } }
    @objc public var farVertices: [TSWVector3] { value.vertices.far.map { TSWVector3(value: $0) } }
    @objc(setFromProjectionMatrix:maxFar:) @discardableResult
    public func setFromProjectionMatrix(_ projectionMatrix: TSWMatrix4, maxFar: CGFloat) -> [TSWVector3] {
        value.setFromProjectionMatrix(projectionMatrix.value, maxFar: maxFar).near.map { TSWVector3(value: $0) }
    }
    @objc(splitBreaks:) public func split(_ breaks: [CGFloat]) -> [TSWCSMFrustum] {
        var target: [CSMFrustum] = []
        value.split(breaks, target: &target)
        return target.map(TSWCSMFrustum.init(value:))
    }
}

@objc(TSWGroundedSkybox)
@MainActor
public final class TSWGroundedSkybox: TSWObject3D {
    public override init() {
        let mesh = try! GroundedSkybox(map: Texture(), height: 1, radius: 1)
        super.init(object: mesh)
    }
    @objc(initWithMap:height:radius:resolution:) public init?(
        map: TSWTexture,
        height: CGFloat,
        radius: CGFloat,
        resolution: Int,
    ) {
        guard let mesh = try? GroundedSkybox(map: map.texture, height: height, radius: radius, resolution: resolution)
        else {
            return nil
        }
        super.init(object: mesh)
    }
}

@objc(TSWCameraUtils)
@MainActor
public final class TSWCameraUtils: NSObject {
    @objc(frameCorners:bottomLeft:bottomRight:topLeft:) public static func frameCorners(
        _ camera: TSWPerspectiveCamera,
        bottomLeft: TSWVector3,
        bottomRight: TSWVector3,
        topLeft: TSWVector3,
    ) {
        CameraUtils.frameCorners(
            camera.camera,
            bottomLeftCorner: bottomLeft.value,
            bottomRightCorner: bottomRight.value,
            topLeftCorner: topLeft.value,
        )
    }
}

@objc(TSWReflectorShader)
@MainActor
public final class TSWReflectorShader: NSObject {
    var value: ReflectorShader
    public override init() {
        value = ReflectorShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWRefractorShader)
@MainActor
public final class TSWRefractorShader: NSObject {
    var value: RefractorShader
    public override init() {
        value = RefractorShader()
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWRoomEnvironment)
@MainActor
public final class TSWRoomEnvironment: TSWObject3D {
    public override init() { super.init(object: RoomEnvironment()) }
}

@objc(TSWSkyShader)
@MainActor
public final class TSWSkyShader: NSObject {
    @objc public static var name: String { Sky.SkyShader.name }
    @objc public static var vertexShader: String { Sky.SkyShader.vertexShader }
    @objc public static var fragmentShader: String { Sky.SkyShader.fragmentShader }
    @objc public static var uniformNames: [String] { Sky.SkyShader.uniforms.keys.sorted() }
}
