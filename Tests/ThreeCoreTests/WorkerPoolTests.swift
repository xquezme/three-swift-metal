import Foundation
import Testing
import ThreeCore

@MainActor
@Suite("WorkerPool")
struct WorkerPoolTests {
    @Test("Runs queued messages through the worker creator")
    func postsMessages() async throws {
        let pool = WorkerPool(pool: 2)
        #expect(pool.pool == 2)
        pool.setWorkerCreator { message in
            try await Task.sleep(nanoseconds: 1_000_000)
            var bytes = [UInt8](message)
            for index in bytes.indices { bytes[index] = bytes[index] &* 2 }
            return Data(bytes)
        }
        let first = try await pool.postMessage(Data([3]))
        let second = try await pool.postMessage(Data([5]))
        #expect([UInt8](first) == [6])
        #expect([UInt8](second) == [10])
        pool.setWorkerLimit(4)
        #expect(pool.pool == 4)
        pool.dispose()
        #expect(pool.queue == 0)
    }

    @Test("Throws without a worker creator")
    func requiresCreator() async {
        let pool = WorkerPool()
        await #expect(throws: Error.self) {
            _ = try await pool.postMessage(Data([1]))
        }
        pool.dispose()
    }
}
