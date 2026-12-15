import CoreGraphics

/// A source of vector components for `fromBufferAttribute(_:_:)` methods.
///
/// The concrete `BufferAttribute` in ThreeCore conforms to this protocol. Math types accept any conforming source so they stay independent of the scene modules.
///
/// ```js
/// const v = new THREE.Vector3();
/// v.fromBufferAttribute( attribute, 1 );
/// ```
///
/// ```swift
/// var v = Vector3()
/// v.fromBufferAttribute(attribute, 1)
/// ```
public protocol BufferAttributeReadable {
    var count: Int { get }
    func getX(_ index: Int) -> CGFloat
    func getY(_ index: Int) -> CGFloat
    func getZ(_ index: Int) -> CGFloat
    func getW(_ index: Int) -> CGFloat
}

extension BufferAttributeReadable {
    public var count: Int { 0 }
}
