import Foundation
import ThreeMaterials
import ThreeNodes

/// Objective-C facade for NodeLibrary.
@MainActor @objc(TSWNodeLibrary) public final class TSWNodeLibrary: NSObject {
    public let library: NodeLibrary
    public init(_ library: NodeLibrary) { self.library = library }
    public func fromMaterial(_ material: Material) -> Material? { library.fromMaterial(material) }
}

/// Objective-C facade for NodeMaterialObserver.
@MainActor @objc(TSWNodeMaterialObserver) public final class TSWNodeMaterialObserver: NSObject {
    public let observer: NodeMaterialObserver
    public init(_ observer: NodeMaterialObserver) { self.observer = observer }
    @objc public var hasNode: Bool { observer.hasNode }
    @objc public var hasAnimation: Bool { observer.hasAnimation }
    @objc public var renderId: Int { observer.renderId }
}

/// Objective-C facade for NodeViewportFramebufferProvider.
@objc(TSWNodeViewportFramebufferProvider) public protocol TSWNodeViewportFramebufferProvider: NSObjectProtocol {}
