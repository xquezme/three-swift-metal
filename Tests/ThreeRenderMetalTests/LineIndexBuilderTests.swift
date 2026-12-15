#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import CoreGraphics
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("LineIndexBuilder")
    struct LineIndexBuilderTests {
        private func makeGeometry(
            positions: [CGFloat],
            indices: [Int]? = nil,
        ) -> BufferGeometry {
            let geometry = BufferGeometry()
            geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
            if let indices {
                geometry.setIndex(indices)
            }
            return geometry
        }

        @Test("Line expands consecutive vertex pairs")
        func linePairs() {
            let geometry = makeGeometry(positions: [0, 0, 0, 1, 0, 0, 2, 0, 0, 3, 0, 0])
            let pairs = LineIndexBuilder.segments(geometry: geometry, kind: .line, start: 0, count: Int.max)
            #expect(pairs == [0, 1, 1, 2, 2, 3])
        }

        @Test("LineSegments pairs vertices and ignores a trailing odd vertex")
        func lineSegmentPairs() {
            let geometry = makeGeometry(positions: [0, 0, 0, 1, 0, 0, 2, 0, 0, 3, 0, 0, 4, 0, 0])
            let pairs = LineIndexBuilder.segments(
                geometry: geometry,
                kind: .lineSegments,
                start: 0,
                count: Int.max,
            )
            #expect(pairs == [0, 1, 2, 3])
        }

        @Test("LineLoop closes back to the first vertex")
        func lineLoopPairs() {
            let geometry = makeGeometry(positions: [0, 0, 0, 1, 0, 0, 1, 1, 0])
            let pairs = LineIndexBuilder.segments(
                geometry: geometry,
                kind: .lineLoop,
                start: 0,
                count: Int.max,
            )
            #expect(pairs == [0, 1, 1, 2, 2, 0])
        }

        @Test("Indexed geometry follows index order")
        func indexedPairs() {
            let geometry = makeGeometry(
                positions: [0, 0, 0, 1, 0, 0, 2, 0, 0],
                indices: [2, 0, 1],
            )
            let line = LineIndexBuilder.segments(geometry: geometry, kind: .line, start: 0, count: Int.max)
            #expect(line == [2, 0, 0, 1])
            let loop = LineIndexBuilder.segments(
                geometry: geometry,
                kind: .lineLoop,
                start: 0,
                count: Int.max,
            )
            #expect(loop == [2, 0, 0, 1, 1, 2])
            let segments = LineIndexBuilder.segments(
                geometry: geometry,
                kind: .lineSegments,
                start: 0,
                count: Int.max,
            )
            #expect(segments == [2, 0])
        }

        @Test("Draw range limits the index or vertex sequence")
        func drawRange() {
            let geometry = makeGeometry(positions: [0, 0, 0, 1, 0, 0, 2, 0, 0, 3, 0, 0, 4, 0, 0])
            let line = LineIndexBuilder.segments(geometry: geometry, kind: .line, start: 1, count: 3)
            #expect(line == [1, 2, 2, 3])
            let segments = LineIndexBuilder.segments(
                geometry: geometry,
                kind: .lineSegments,
                start: 1,
                count: 4,
            )
            #expect(segments == [1, 2, 3, 4])

            let indexed = makeGeometry(
                positions: [0, 0, 0, 1, 0, 0, 2, 0, 0, 3, 0, 0],
                indices: [0, 1, 2, 3],
            )
            let limited = LineIndexBuilder.segments(geometry: indexed, kind: .line, start: 1, count: 2)
            #expect(limited == [1, 2])
        }

        @Test("Out-of-range vertices are skipped and short lines draw nothing")
        func invalidAndShortLines() {
            let geometry = makeGeometry(
                positions: [0, 0, 0, 1, 0, 0, 2, 0, 0],
                indices: [0, 1, 9, 2],
            )
            #expect(
                LineIndexBuilder.segments(geometry: geometry, kind: .line, start: 0, count: Int.max)
                    == [0, 1]
            )
            let single = makeGeometry(positions: [0, 0, 0])
            #expect(
                LineIndexBuilder.segments(geometry: single, kind: .line, start: 0, count: Int.max).isEmpty
            )
            #expect(
                LineIndexBuilder.segments(geometry: single, kind: .lineLoop, start: 0, count: Int.max)
                    .isEmpty
            )
            #expect(
                LineIndexBuilder.segments(geometry: single, kind: .lineSegments, start: 0, count: Int.max)
                    .isEmpty
            )
        }
    }
#endif
