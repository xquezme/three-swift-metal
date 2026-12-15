import CoreGraphics
import Foundation
import ThreeCore
import ThreeCurves
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// Moves a cloned object along one or more spline curves.
///
/// ```js
/// const flow = new Flow( mesh, 2 );
/// flow.updateCurve( 0, curve );
/// flow.moveAlongCurve( 0.5 );
/// ```
///
/// ```swift
/// let flow = Flow(mesh: mesh, numberOfCurves: 2)
/// flow.updateCurve(0, curve: curve)
/// flow.moveAlongCurve(0.5)
/// ```
@MainActor
open class Flow {
    public var object3D: Object3D
    public var curveArray: [Curve<Vector3>?]
    public var curveLengthArray: [CGFloat]
    public var splineTexture: DataTexture?
    public var uniforms: [String: Uniform]
    public var numberOfCurves: Int

    public init(mesh: Object3D, numberOfCurves: Int = 1) {
        self.numberOfCurves = max(1, numberOfCurves)
        object3D = mesh.clone()
        curveArray = [Curve<Vector3>?](repeating: nil, count: self.numberOfCurves)
        curveLengthArray = [CGFloat](repeating: 0, count: self.numberOfCurves)
        splineTexture = DataTexture(
            TypedArray(kind: .float32, length: self.numberOfCurves * 4),
            max(1, self.numberOfCurves),
            1,
            RGBAFormat,
            FloatType,
        )
        splineTexture?.needsUpdate = true
        uniforms = [
            "spineLength": Uniform(CGFloat(0)),
            "pathOffset": Uniform(CGFloat(0)),
        ]
    }

    /// Stores a curve at the given index and updates its length.
    public func updateCurve(_ index: Int, curve: Curve<Vector3>) {
        precondition(index >= 0 && index < curveArray.count, "Flow: Index out of range.")
        let length = curve.getLength()
        uniforms["spineLength"] = Uniform(length)
        curveLengthArray[index] = length
        curveArray[index] = curve
    }

    /// Advances the path offset for all flows.
    public func moveAlongCurve(_ amount: CGFloat) {
        let current = uniforms["pathOffset"]?.value as? CGFloat ?? 0
        uniforms["pathOffset"] = Uniform(current + amount)
    }
}

/// Instanced flow moving many instances along curves.
///
/// ```js
/// const flow = new InstancedFlow( 10, 2, geometry, material );
/// ```
///
/// ```swift
/// let flow = InstancedFlow(count: 10, curveCount: 2, geometry: geometry, material: material)
/// ```
@MainActor
public final class InstancedFlow: Flow {
    public var offsets: [CGFloat]
    public var whichCurve: [Int]
    public var count: Int

    public init(count: Int, curveCount: Int, geometry: BufferGeometry, material: Material) {
        self.count = max(1, count)
        offsets = [CGFloat](repeating: 0, count: self.count)
        whichCurve = [Int](repeating: 0, count: self.count)
        let mesh = InstancedMesh(geometry, material, self.count)
        mesh.instanceMatrix.usage = DynamicDrawUsage
        mesh.frustumCulled = false
        super.init(mesh: mesh, numberOfCurves: curveCount)
        object3D = mesh
    }

    /// Writes the instance transform for a flow index.
    public func writeChanges(_ index: Int) {
        guard index >= 0 && index < count, let mesh = object3D as? InstancedMesh else { return }
        let curveIndex = whichCurve[index]
        let length = curveIndex >= 0 && curveIndex < curveLengthArray.count ? curveLengthArray[curveIndex] : 0
        var matrix = Matrix4()
        matrix.makeTranslation(length, CGFloat(curveIndex), offsets[index])
        mesh.setMatrixAt(index, matrix)
        mesh.instanceMatrix.needsUpdate = true
    }

    /// Moves one instance along its current curve.
    public func moveIndividualAlongCurve(_ index: Int, offset: CGFloat) {
        guard index >= 0 && index < count else { return }
        offsets[index] += offset
        writeChanges(index)
    }

    /// Assigns one instance to a curve index.
    public func setCurve(_ index: Int, curveNo: Int) {
        guard index >= 0 && index < count else { return }
        whichCurve[index] = curveNo
        writeChanges(index)
    }
}
