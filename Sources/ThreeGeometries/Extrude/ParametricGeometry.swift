import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A geometry generated from a parametric surface function.
///
/// ```js
/// const geometry = new ParametricGeometry( ( u, v, target ) => {
///   target.set( u, v, Math.cos( u ) * Math.sin( v ) );
/// }, 16, 16 );
/// ```
///
/// ```swift
/// let geometry = ParametricGeometry({ u, v in
///     Vector3(u, v, cos(u) * sin(v))
/// }, 16, 16)
/// ```
@MainActor
@ThreeFlag("isParametricGeometry")
open class ParametricGeometry: BufferGeometry {
    public var function: (CGFloat, CGFloat) -> Vector3
    public var slices: Int
    public var stacks: Int

    public override init() {
        function = { u, v in Vector3(u, v, cos(u) * sin(v)) }
        slices = 8
        stacks = 8
        super.init()
        configure()
    }

    public convenience init(
        _ function: @escaping (CGFloat, CGFloat) -> Vector3,
        _ slices: Int = 8,
        _ stacks: Int = 8,
    ) {
        self.init()
        self.function = function
        self.slices = slices
        self.stacks = stacks
        configure()
    }

    private func configure() {
        type = "ParametricGeometry"
        let slices = max(1, slices)
        let stacks = max(1, stacks)
        var indices: [Int] = []
        var vertices: [CGFloat] = []
        var normals: [CGFloat] = []
        var uvs: [CGFloat] = []
        let eps: CGFloat = 0.00001
        var normal = Vector3()
        var p0 = Vector3()
        var p1 = Vector3()
        var pu = Vector3()
        var pv = Vector3()
        let sliceCount = slices + 1
        for i in 0...stacks {
            let v = CGFloat(i) / CGFloat(stacks)
            for j in 0...slices {
                let u = CGFloat(j) / CGFloat(slices)
                p0 = function(u, v)
                vertices.append(contentsOf: [p0.x, p0.y, p0.z])
                if u - eps >= 0 {
                    p1 = function(u - eps, v)
                    pu.subVectors(p0, p1)
                } else {
                    p1 = function(u + eps, v)
                    pu.subVectors(p1, p0)
                }
                if v - eps >= 0 {
                    p1 = function(u, v - eps)
                    pv.subVectors(p0, p1)
                } else {
                    p1 = function(u, v + eps)
                    pv.subVectors(p1, p0)
                }
                normal.crossVectors(pu, pv)
                normal.normalize()
                normals.append(contentsOf: [normal.x, normal.y, normal.z])
                uvs.append(contentsOf: [u, v])
            }
        }
        for i in 0..<stacks {
            for j in 0..<slices {
                let a = i * sliceCount + j
                let b = i * sliceCount + j + 1
                let c = (i + 1) * sliceCount + j + 1
                let d = (i + 1) * sliceCount + j
                indices.append(contentsOf: [a, b, d, b, c, d])
            }
        }
        setIndex(indices)
        setAttribute("position", Float32BufferAttribute(vertices, 3))
        setAttribute("normal", Float32BufferAttribute(normals, 3))
        setAttribute("uv", Float32BufferAttribute(uvs, 2))
    }

    /// Copies geometry data and parameters from another parametric geometry.
    @discardableResult
    open override func copy(_ source: BufferGeometry) -> Self {
        super.copy(source)
        if let source = source as? ParametricGeometry {
            function = source.function
            slices = source.slices
            stacks = source.stacks
        }
        return self
    }
}
