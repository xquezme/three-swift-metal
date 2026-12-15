import CoreGraphics
import Foundation
import ThreeCore
import ThreeDSL
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeSnapshotTesting
import ThreeTextures

@MainActor
final class ShowcaseRig {
    let scene: Scene
    let camera: PerspectiveCamera
    let heroKnot: Object3D
    let halo: Object3D
    let coralOrb: Object3D
    let goldSolid: Object3D
    let pearl: Object3D

    init(
        scene: Scene,
        camera: PerspectiveCamera,
        heroKnot: Object3D,
        halo: Object3D,
        coralOrb: Object3D,
        goldSolid: Object3D,
        pearl: Object3D,
    ) {
        self.scene = scene
        self.camera = camera
        self.heroKnot = heroKnot
        self.halo = halo
        self.coralOrb = coralOrb
        self.goldSolid = goldSolid
        self.pearl = pearl
    }

    func configureRenderer(_ renderer: MetalRenderer) {
        renderer.shadowMap.enabled = true
        renderer.shadowMap.type = .pcfSoft
        renderer.toneMapping = ACESFilmicToneMapping
        renderer.toneMappingExposure = 1.08
    }

    func animate(_ time: Double) {
        let t = CGFloat(time)
        heroKnot.rotation.y = 0.62 + t * 0.28
        heroKnot.rotation.x = 0.32 + sin(t * 0.45) * 0.06
        halo.rotation.z = t * 0.06
        coralOrb.position.y = -0.32 + sin(t * 0.9) * 0.035
        goldSolid.rotation.y = 0.55 + t * 0.35
        goldSolid.rotation.x = 0.28 + sin(t * 0.6) * 0.08
        pearl.position.y = 1.02 + sin(t * 1.2 + 0.8) * 0.05
    }
}

@MainActor
enum ShowcaseScene {
    static let width = 1600
    static let height = 1000
    static let aspect = CGFloat(width) / CGFloat(height)

    static func build() -> ShowcaseRig {
        let backdrop = makeBackdrop(width: 640, height: 400)

        let floor = Mesh(
            geometry: .plane(width: 30, height: 30)
        ) {
            .standard(color: 0x131f35, roughness: 0.62, metalness: 0.2)
        }
        .rotation(x: -CGFloat.pi / 2, y: 0, z: 0)
        .position(x: 0, y: -1.2, z: 0)
        .receiveShadow()

        let dais = Mesh(
            geometry: .cylinder(
                radiusTop: 3.05,
                radiusBottom: 3.2,
                height: 0.18,
                radialSegments: 128,
                heightSegments: 1,
                openEnded: false,
            )
        ) {
            .standard(color: 0x2b3d5e, roughness: 0.42, metalness: 0.4)
        }
        .position(x: 0, y: -1.11, z: 0)
        .receiveShadow()
        .castShadow()

        let outerRing = Mesh(
            geometry: .ring(innerRadius: 3.15, outerRadius: 3.185, thetaSegments: 180)
        ) {
            .basic(color: Color(0.1, 0.58, 0.85))
        }
        .rotation(x: -CGFloat.pi / 2, y: 0, z: 0)
        .position(x: 0, y: -1.195, z: 0)

        let halo = Mesh(
            geometry: .torus(radius: 2.34, tube: 0.018, radialSegments: 12, tubularSegments: 220)
        ) {
            .basic(color: Color(0.14, 0.46, 0.78))
        }
        .position(x: 0, y: 0.32, z: -1.75)
        .rotation(x: 0.12, y: -0.1, z: 0.18)

        let heroKnot = Mesh(
            geometry: .torusKnot(radius: 1.02, tube: 0.31, tubularSegments: 220, radialSegments: 32, p: 2, q: 3)
        ) {
            .physical(
                parameters: .init(
                    color: 0x0f8fb8,
                    roughness: 0.2,
                    metalness: 0.55,
                    emissive: Color(0.008, 0.06, 0.09),
                    emissiveIntensity: 1.0,
                    clearcoat: 1.0,
                    clearcoatRoughness: 0.07,
                    iridescence: 1.0,
                    iridescenceIOR: 1.45,
                    iridescenceThicknessMinimum: 140,
                    iridescenceThicknessMaximum: 480,
                )
            )
        }
        .position(x: 0, y: 0.36, z: 0.0)
        .rotation(x: 0.32, y: 0.62, z: 0.08)
        .castShadow()
        .receiveShadow(false)

        let coralOrb = Mesh(
            geometry: .sphere(radius: 0.68, widthSegments: 64, heightSegments: 40)
        ) {
            .physical(
                parameters: .init(
                    color: 0xff5a3a,
                    roughness: 0.24,
                    metalness: 0.05,
                    emissive: Color(0.05, 0.006, 0.003),
                    emissiveIntensity: 1.0,
                    clearcoat: 0.9,
                    clearcoatRoughness: 0.1,
                    sheen: 0.4,
                    sheenColor: Color(1.0, 0.45, 0.25),
                    sheenRoughness: 0.45,
                )
            )
        }
        .position(x: -1.68, y: -0.32, z: 0.78)
        .castShadow()
        .receiveShadow()

        let goldSolid = Mesh(
            geometry: .icosahedron(radius: 0.64, detail: 0)
        ) {
            .physical(
                parameters: .init(
                    color: 0xffc24f,
                    roughness: 0.3,
                    metalness: 0.2,
                    clearcoat: 0.5,
                    clearcoatRoughness: 0.2,
                )
            )
        }
        .position(x: 1.72, y: -0.38, z: 0.62)
        .rotation(x: 0.28, y: 0.55, z: 0.12)
        .castShadow()
        .receiveShadow()

        let pearl = Mesh(
            geometry: .sphere(radius: 0.27, widthSegments: 48, heightSegments: 32)
        ) {
            .standard(color: 0xf0f6ff, roughness: 0.1, metalness: 0.35)
        }
        .position(x: 1.44, y: 1.08, z: 0.96)
        .castShadow()

        let cyanAccent = Mesh(
            geometry: .sphere(radius: 0.13, widthSegments: 32, heightSegments: 20)
        ) {
            .standard(
                parameters: .init(
                    color: 0x55d9ff,
                    roughness: 0.2,
                    metalness: 0.4,
                    emissive: Color(0.05, 0.35, 0.55),
                    emissiveIntensity: 1.0,
                )
            )
        }
        .position(x: -2.28, y: 0.62, z: 0.82)
        .castShadow()

        let amberAccent = Mesh(
            geometry: .sphere(radius: 0.09, widthSegments: 24, heightSegments: 16)
        ) {
            .basic(color: Color(1.0, 0.62, 0.24))
        }
        .position(x: 2.02, y: 0.82, z: 0.2)

        let ambient = Object3D.ambientLight(color: 0xffffff, intensity: 0.2)
        let hemisphere = Object3D.hemisphereLight(
            skyColor: 0x7fb2ff,
            groundColor: 0x1a0d1f,
            intensity: 0.48,
        )

        let key = Object3D.directionalLight(color: 0xfff1df, intensity: 3.6)
            .position(x: 4.6, y: 7.2, z: 5.4)
            .castShadow()
        key.shadow.mapSize.set(2048, 2048)

        let rim = Object3D.directionalLight(color: 0x5eb4ff, intensity: 2.8)
            .position(x: -5.2, y: 3.6, z: -2.6)

        let rose = Object3D.pointLight(color: 0xff4d8d, intensity: 55, distance: 16, decay: 2)
            .position(x: -2.9, y: 1.55, z: 2.2)

        let warm = Object3D.pointLight(color: 0xffa64d, intensity: 45, distance: 16, decay: 2)
            .position(x: 2.8, y: 1.05, z: 2.4)

        let camera = Object3D.perspectiveCamera(fov: 36, aspect: aspect, near: 0.1, far: 100)
            .position(x: 0, y: 1.52, z: 8.55)
        camera.lookAt(0, 0.2, 0)

        let scene = Scene {
            floor
            dais
            outerRing
            halo
            heroKnot
            coralOrb
            goldSolid
            pearl
            cyanAccent
            amberAccent
            ambient
            hemisphere
            key
            rim
            rose
            warm
        }
        .background(backdrop)

        return ShowcaseRig(
            scene: scene,
            camera: camera,
            heroKnot: heroKnot,
            halo: halo,
            coralOrb: coralOrb,
            goldSolid: goldSolid,
            pearl: pearl,
        )
    }

    static func render(to url: URL) async throws {
        let renderer = try MetalRenderer(
            offscreenWidth: width,
            offscreenHeight: height,
            parameters: .init(antialias: true),
        )
        let rig = build()
        rig.configureRenderer(renderer)
        renderer.render(rig.scene, rig.camera)
        let readback = try await renderer.readPixels()
        let bitmap = SnapshotBitmap(
            width: readback.width,
            height: readback.height,
            pixels: readback.pixels,
        )
        let data = try SnapshotPNG.encode(bitmap)
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true,
        )
        try data.write(to: url, options: .atomic)
    }

    private static func makeBackdrop(width: Int, height: Int) -> Texture {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(width * height * 4)
        for y in 0..<height {
            let v = CGFloat(y) / CGFloat(max(1, height - 1))
            for x in 0..<width {
                let u = CGFloat(x) / CGFloat(max(1, width - 1))

                let dx = (u - 0.28) * 1.2
                let dy = (v - 0.7) * 1.0
                let cyanGlow = exp(-(dx * dx + dy * dy) * 5.5)

                let mx = (u - 0.8) * 1.15
                let my = (v - 0.28) * 1.0
                let violetGlow = exp(-(mx * mx + my * my) * 6.5)

                let hx = (u - 0.55) * 1.4
                let hy = (v - 0.47) * 1.2
                let horizonGlow = exp(-(hx * hx + hy * hy) * 9.0)

                let edgeX = (u - 0.5) * 2
                let edgeY = (v - 0.5) * 2
                let vignette = max(0.25, 1 - (edgeX * edgeX + edgeY * edgeY) * 0.32)

                var r = 0.016 + cyanGlow * 0.015 + violetGlow * 0.11 + horizonGlow * 0.10
                var g = 0.021 + cyanGlow * 0.16 + violetGlow * 0.022 + horizonGlow * 0.055
                var b = 0.052 + cyanGlow * 0.29 + violetGlow * 0.22 + horizonGlow * 0.035
                r *= vignette
                g *= vignette
                b *= vignette

                let grain = (sin(CGFloat(x) * 12.9898 + CGFloat(y) * 78.233) * 43758.5453)
                let noise = (grain - floor(grain) - 0.5) * 0.004
                bytes.append(UInt8(max(0, min(1, r + noise)) * 255))
                bytes.append(UInt8(max(0, min(1, g + noise)) * 255))
                bytes.append(UInt8(max(0, min(1, b + noise)) * 255))
                bytes.append(255)
            }
        }
        let texture = Texture(.data(Data(bytes), width: width, height: height))
        texture.colorSpace = SRGBColorSpace
        texture.minFilter = .linear
        texture.magFilter = .linear
        return texture
    }
}

enum ShowcaseError: Error {
    case noMetalDevice
}
