import Foundation

/// A native Swift task pool that limits concurrent asynchronous work.
///
/// ```js
/// const pool = new WorkerPool( 4 );
/// await pool.postMessage( payload );
/// ```
///
/// ```swift
/// let pool = WorkerPool(pool: 4)
/// let result = try await pool.postMessage(payload)
/// ```
@MainActor
public final class WorkerPool {
    /// The maximum number of concurrent tasks. Defaults to `4`.
    public var pool: Int
    /// The number of queued jobs waiting for a free slot.
    public var queue: Int = 0
    private var active = 0
    private var waiting: [CheckedContinuation<Void, Never>] = []
    private var creator: (@Sendable (Data) async throws -> Data)?

    /// Creates a worker pool with the given worker limit.
    public init(pool: Int = 4) {
        self.pool = max(1, pool)
    }

    /// Sets the asynchronous worker function that processes each message.
    public func setWorkerCreator(_ creator: @escaping @Sendable (Data) async throws -> Data) {
        self.creator = creator
    }

    /// Sets the maximum number of concurrent workers.
    public func setWorkerLimit(_ pool: Int) {
        self.pool = max(1, pool)
        resumeWaitingIfNeeded()
    }

    /// Sends a message to an idle worker and returns its result.
    public func postMessage(_ msg: Data) async throws -> Data {
        guard let creator else {
            throw NSError(
                domain: "WorkerPool",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "WorkerPool: No worker creator is set."],
            )
        }
        if active >= pool {
            queue += 1
            await withCheckedContinuation { continuation in
                waiting.append(continuation)
            }
            queue -= 1
        } else {
            active += 1
        }
        defer {
            active -= 1
            if let continuation = waiting.first {
                waiting.removeFirst()
                active += 1
                continuation.resume()
            }
        }
        return try await creator(msg)
    }

    /// Cancels pending work and clears queued jobs.
    public func dispose() {
        waiting.removeAll()
        queue = 0
        creator = nil
    }

    private func resumeWaitingIfNeeded() {
        while active < pool, !waiting.isEmpty {
            let continuation = waiting.removeFirst()
            active += 1
            continuation.resume()
        }
    }
}
