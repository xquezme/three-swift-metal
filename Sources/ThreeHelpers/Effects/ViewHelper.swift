import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// A small orientation gizmo showing the X, Y, and Z axes.
///
/// ```js
/// const viewHelper = new ViewHelper( camera, renderer.domElement );
/// viewHelper.render( renderer );
/// ```
///
/// ```swift
/// let viewHelper = ViewHelper(camera: camera)
/// viewHelper.render(renderer: renderer)
/// ```
@MainActor
public final class ViewHelper: Scene {
    /// Viewport placement for the helper.
    @ThreeMemberwiseInit
    public struct Location: Sendable {
        @ThreeInit(default: nil)
        public var top: CGFloat?
        @ThreeInit(default: 0)
        public var right: CGFloat = 0
        @ThreeInit(default: 0)
        public var bottom: CGFloat = 0
        @ThreeInit(default: nil)
        public var left: CGFloat?
    }

    /// Whether this object is a view helper.
    public let isViewHelper: Bool = true
    /// The camera controlled by the helper.
    public var camera: Camera
    /// Whether the camera is animating toward a chosen axis.
    public var animating: Bool = false
    /// The orbit center.
    public var center = Vector3()
    /// The helper viewport location.
    public var location = Location()
    /// The label font name.
    public var labelFont: String = "Arial"
    /// The label color.
    public var labelColor = Color(0xffffff)
    /// The label radius.
    public var labelRadius: CGFloat = 14

    private let orthoCamera = OrthographicCamera(-2, 2, 2, -2, 0, 4)
    private var axisGeometry: BufferGeometry?
    private var axisMaterials: [Material] = []
    private var labelMaterials: [SpriteMaterial] = []
    private var labelTextures: [Texture] = []
    private var labelSprites: [Sprite] = []
    private var labelNames = ["X", "Y", "Z", "-X", "-Y", "-Z"]
    private var targetQuaternion = Quaternion()
    private var turnRate = CGFloat.pi * 2

    public required init() {
        camera = PerspectiveCamera()
        super.init()
        setupHelper()
    }

    /// Creates a view helper for the given camera.
    public init(camera: Camera) {
        self.camera = camera
        super.init()
        setupHelper()
    }

    private func setupHelper() {
        type = "ViewHelper"
        orthoCamera.position.set(0, 0, 2)
        let cylinder = CylinderGeometry(0.04, 0.04, 0.8, 5)
        cylinder.rotateZ(-CGFloat.pi / 2)
        cylinder.translate(0.4, 0, 0)
        axisGeometry = cylinder
        let axisColors = [Color(0xff4466), Color(0x88ff44), Color(0x4488ff)]
        for (index, color) in axisColors.enumerated() {
            let material = MeshBasicMaterial()
            material.color.copy(color)
            material.depthTest = false
            material.depthWrite = false
            axisMaterials.append(material)
            let axis = Mesh(cylinder, material)
            if index == 1 { axis.rotation.z = CGFloat.pi / 2 }
            if index == 2 { axis.rotation.y = -CGFloat.pi / 2 }
            add(axis)
        }
        let positions: [(CGFloat, CGFloat, CGFloat)] = [
            (1, 0, 0), (0, 1, 0), (0, 0, 1),
            (-1, 0, 0), (0, -1, 0), (0, 0, -1),
        ]
        let colors = [
            Color(0xff4466), Color(0x88ff44), Color(0x4488ff),
            Color(0x000000), Color(0x000000), Color(0x000000),
        ]
        let opacities: [CGFloat] = [1, 1, 1, 0.2, 0.2, 0.2]
        for index in 0..<6 {
            let material = SpriteMaterial()
            material.color.copy(colors[index])
            material.opacity = opacities[index]
            material.depthTest = false
            material.depthWrite = false
            material.transparent = true
            let texture = makeLabelTexture(labelNames[index])
            material.map = texture
            labelTextures.append(texture)
            labelMaterials.append(material)
            let sprite = Sprite(material)
            sprite.position.set(positions[index].0, positions[index].1, positions[index].2)
            sprite.scale.set(0.5, 0.5, 1)
            add(sprite)
            labelSprites.append(sprite)
        }
    }

    /// Renders the helper using the orthographic helper camera.
    public func render(renderer: MetalRenderer) {
        quaternion.copy(camera.quaternion)
        quaternion.invert()
        updateMatrixWorld(true)
        renderer.render(self, orthoCamera)
    }

    /// Handles a click in normalized helper coordinates and selects an axis.
    @discardableResult
    public func handleClick(_ x: CGFloat, _ y: CGFloat) -> Bool {
        if animating { return false }
        let ax = abs(x)
        let ay = abs(y)
        let axis: Vector3
        let selected: String
        if ax >= ay {
            axis = Vector3(x >= 0 ? 1 : -1, 0, 0)
            selected = x >= 0 ? "X" : "-X"
        } else {
            axis = Vector3(0, y >= 0 ? 1 : -1, 0)
            selected = y >= 0 ? "Y" : "-Y"
        }
        _ = selected
        var forward = axis.clone()
        forward.normalize()
        let up = abs(forward.y) > 0.9 ? Vector3(0, 0, 1) : Vector3(0, 1, 0)
        var right = Vector3()
        right.crossVectors(up, forward)
        right.normalize()
        var correctedUp = Vector3()
        correctedUp.crossVectors(forward, right)
        var matrix = Matrix4()
        matrix.makeBasis(right, correctedUp, forward)
        targetQuaternion.setFromRotationMatrix(matrix)
        animating = true
        return true
    }

    /// Advances the camera animation.
    public func update(delta: CGFloat) {
        guard animating else { return }
        let step = delta * turnRate
        camera.quaternion.rotateTowards(targetQuaternion, step)
        let radius = camera.position.distanceTo(center)
        var position = Vector3(0, 0, 1)
        position.applyQuaternion(camera.quaternion)
        position.multiplyScalar(radius)
        position.add(center)
        camera.position.copy(position)
        if camera.quaternion.angleTo(targetQuaternion) < 1e-4 {
            animating = false
        }
    }

    /// Updates the axis label strings.
    public func setLabels(_ labelX: String, _ labelY: String, _ labelZ: String) {
        labelNames = [labelX, labelY, labelZ, "-\(labelX)", "-\(labelY)", "-\(labelZ)"]
        for (index, sprite) in labelSprites.enumerated() {
            let texture = makeLabelTexture(labelNames[index])
            labelTextures[index].dispose()
            labelTextures[index] = texture
            sprite.material.map = texture
            sprite.material.needsUpdate = true
        }
    }

    /// Updates the label style.
    public func setLabelStyle(font: String, color: Color, radius: CGFloat) {
        labelFont = font
        labelColor.copy(color)
        labelRadius = radius
        for material in labelMaterials {
            material.needsUpdate = true
        }
    }

    /// Releases helper geometry, materials, and label textures.
    public override func dispose() {
        super.dispose()
        axisGeometry?.dispose()
        for material in axisMaterials { material.dispose() }
        for texture in labelTextures { texture.dispose() }
        for material in labelMaterials { material.dispose() }
    }

    private func makeLabelTexture(_ text: String) -> Texture {
        let canvas = CGContextCanvas(width: 64, height: 64)
        canvas.withContext { context in
            context.clear(CGRect(x: 0, y: 0, width: 64, height: 64))
            context.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
            context.setLineWidth(8)
            context.setLineCap(.round)
            let letter = text.replacingOccurrences(of: "-", with: "")
            let hasMinus = text.hasPrefix("-")
            let originX: CGFloat = hasMinus ? 22 : 18
            let top: CGFloat = 48
            let bottom: CGFloat = 16
            switch letter {
            case "X":
                context.move(to: CGPoint(x: originX, y: bottom))
                context.addLine(to: CGPoint(x: originX + 24, y: top))
                context.move(to: CGPoint(x: originX, y: top))
                context.addLine(to: CGPoint(x: originX + 24, y: bottom))
                context.strokePath()
            case "Y":
                context.move(to: CGPoint(x: originX, y: top))
                context.addLine(to: CGPoint(x: originX + 12, y: 32))
                context.addLine(to: CGPoint(x: originX + 24, y: top))
                context.move(to: CGPoint(x: originX + 12, y: 32))
                context.addLine(to: CGPoint(x: originX + 12, y: bottom))
                context.strokePath()
            case "Z":
                context.move(to: CGPoint(x: originX, y: top))
                context.addLine(to: CGPoint(x: originX + 24, y: top))
                context.addLine(to: CGPoint(x: originX, y: bottom))
                context.addLine(to: CGPoint(x: originX + 24, y: bottom))
                context.strokePath()
            default:
                context.move(to: CGPoint(x: originX, y: 32))
                context.addLine(to: CGPoint(x: originX + 24, y: 32))
                context.strokePath()
            }
            if hasMinus {
                context.move(to: CGPoint(x: 4, y: 32))
                context.addLine(to: CGPoint(x: 14, y: 32))
                context.strokePath()
            }
        }
        let texture = CanvasTexture(canvas)
        texture.minFilter = LinearFilter
        texture.magFilter = LinearFilter
        return texture
    }
}
