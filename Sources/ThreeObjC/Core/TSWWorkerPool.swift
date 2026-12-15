import Foundation
import ThreeSwift

@objc(TSWWorkerPool)
@MainActor
public final class TSWWorkerPool: NSObject {
    private let pool: WorkerPool

    public override init() {
        pool = WorkerPool()
        super.init()
    }

    @objc(initWithPool:)
    public init(pool: Int) {
        self.pool = WorkerPool(pool: pool)
        super.init()
    }

    @objc public var workerLimit: Int {
        get { pool.pool }
        set { pool.setWorkerLimit(newValue) }
    }

    @objc(setWorkerCreator:)
    public func setWorkerCreator(_ handler: @escaping @Sendable (Data) -> Data) {
        pool.setWorkerCreator { data in handler(data) }
    }

    @objc(postMessage:completion:)
    public func postMessage(_ data: Data, completion: @escaping @Sendable (Data?, NSError?) -> Void) {
        Task { @MainActor in
            do {
                let result = try await pool.postMessage(data)
                completion(result, nil)
            } catch {
                completion(
                    nil,
                    NSError(domain: "TSWWorkerPool", code: 1, userInfo: [NSLocalizedDescriptionKey: "\(error)"]),
                )
            }
        }
    }

    @objc public func dispose() {
        pool.dispose()
    }
}
