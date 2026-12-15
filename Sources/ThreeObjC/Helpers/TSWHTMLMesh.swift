import Foundation
import ThreeSwift

@objc(TSWHTMLMesh)
@MainActor
public final class TSWHTMLMesh: TSWObject3D {
    private var htmlMesh: HTMLMesh { object as! HTMLMesh }

    @objc(initWithDom:) public convenience init(dom: AnyObject) {
        self.init(html: HTMLMesh(dom: dom))
    }

    @objc public override init() {
        super.init(object: HTMLMesh())
    }

    private init(html: HTMLMesh) {
        super.init(object: html)
    }

    @objc public func update() { htmlMesh.update() }
    @objc public func dispose() { htmlMesh.dispose() }
    @objc public var textureWidth: Int { (htmlMesh.material as? MeshBasicMaterial)?.map?.image?.size.width ?? 0 }
    @objc public var textureHeight: Int { (htmlMesh.material as? MeshBasicMaterial)?.map?.image?.size.height ?? 0 }
}
