import Foundation
import ThreeSwift

@objc(TSWSimplifyModifier)
@MainActor
public final class TSWSimplifyModifier: NSObject {
    private let modifier = SimplifyModifier()
    @objc public override init() { super.init() }
    @objc(modifyGeometry:count:completion:)
    public func modify(_ geometry: TSWGeometry, count: Int, completion: @escaping (TSWGeometry?, NSError?) -> Void) {
        Task { @MainActor in
            do {
                completion(TSWGeometry(geometry: try await modifier.modify(geometry.geometry, count)), nil)
            } catch {
                completion(nil, error as NSError)
            }
        }
    }
}
