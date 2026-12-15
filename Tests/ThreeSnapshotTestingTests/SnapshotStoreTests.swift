import Foundation
import Testing

@testable import ThreeSnapshotTesting

@Suite("SnapshotStore")
struct SnapshotStoreTests {
    private func makeStore(_ mode: SnapshotStore.Mode) -> (SnapshotStore, URL) {
        let base = FileManager.default.temporaryDirectory
            .appendingPathComponent("three-swift-snapshot-tests")
            .appendingPathComponent(UUID().uuidString)
        let store = SnapshotStore(
            root: base.appendingPathComponent("goldens"),
            failureRoot: base.appendingPathComponent("failures"),
            mode: mode,
        )
        return (store, base)
    }

    @Test("record writes golden and verify passes")
    func recordThenVerify() throws {
        let base = FileManager.default.temporaryDirectory
            .appendingPathComponent("three-swift-snapshot-tests")
            .appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: base) }

        let bitmap = SnapshotComparator.makeSolid(width: 4, height: 4, r: 30, g: 60, b: 90)
        let root = base.appendingPathComponent("goldens")
        let failureRoot = base.appendingPathComponent("failures")

        let recorder = SnapshotStore(root: root, failureRoot: failureRoot, mode: .init(isRecording: true))
        try recorder.verify(bitmap, named: "solid-color", module: "ThreeSnapshotTestingTests")

        let golden = recorder.goldenURL(module: "ThreeSnapshotTestingTests", name: "solid-color")
        #expect(FileManager.default.fileExists(atPath: golden.path))

        let verifier = SnapshotStore(root: root, failureRoot: failureRoot, mode: .init(isRecording: false))
        try verifier.verify(bitmap, named: "solid-color", module: "ThreeSnapshotTestingTests")
    }

    @Test("missing golden throws with recording hint")
    func missingGolden() {
        let (store, base) = makeStore(.init())
        defer { try? FileManager.default.removeItem(at: base) }
        let bitmap = SnapshotComparator.makeSolid(width: 2, height: 2, r: 0, g: 0, b: 0)
        do {
            try store.verify(bitmap, named: "absent", module: "ThreeSnapshotTestingTests")
            Issue.record("expected missingGolden")
        } catch let error as SnapshotError {
            #expect(error.description.contains("THREE_SWIFT_SNAPSHOT_RECORD=1"))
        } catch {
            Issue.record("unexpected error: \(error)")
        }
    }

    @Test("record mode refuses to run on CI")
    func recordingOnCIFails() {
        let (store, base) = makeStore(.init(isRecording: true, isCI: true))
        defer { try? FileManager.default.removeItem(at: base) }
        let bitmap = SnapshotComparator.makeSolid(width: 2, height: 2, r: 0, g: 0, b: 0)
        #expect(throws: SnapshotError.self) {
            try store.verify(bitmap, named: "ci-refusal", module: "ThreeSnapshotTestingTests")
        }
    }

    @Test("tolerance failure writes actual, diff, and report files")
    func failureWritesArtifacts() throws {
        let base = FileManager.default.temporaryDirectory
            .appendingPathComponent("three-swift-snapshot-tests")
            .appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: base) }
        let root = base.appendingPathComponent("goldens")
        let failureRoot = base.appendingPathComponent("failures")

        let expected = SnapshotComparator.makeSolid(width: 4, height: 4, r: 0, g: 0, b: 0)
        let recorder = SnapshotStore(root: root, failureRoot: failureRoot, mode: .init(isRecording: true))
        try recorder.verify(expected, named: "black", module: "ThreeSnapshotTestingTests")

        let actual = SnapshotComparator.makeSolid(width: 4, height: 4, r: 255, g: 255, b: 255)
        let verifier = SnapshotStore(root: root, failureRoot: failureRoot, mode: .init())
        do {
            try verifier.verify(actual, named: "black", module: "ThreeSnapshotTestingTests")
            Issue.record("expected toleranceExceeded")
        } catch let error as SnapshotError {
            guard case .toleranceExceeded(let report, let diffPath, let actualPath, let expectedPath) = error else {
                Issue.record("wrong error: \(error)")
                return
            }
            #expect(report.contains("Mismatched pixels: 16/16"))
            #expect(FileManager.default.fileExists(atPath: diffPath))
            #expect(FileManager.default.fileExists(atPath: actualPath))
            #expect(FileManager.default.fileExists(atPath: expectedPath))
        } catch {
            Issue.record("unexpected error: \(error)")
        }
    }
}
