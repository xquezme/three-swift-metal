import Foundation
import Testing
import ThreeCore
import ThreeHelpers

@MainActor
@Suite("NRRDLoader")
struct NRRDLoaderTests {
    @Test("Parses ascii and raw NRRD volumes")
    func nrrd() throws {
        let ascii =
            "NRRD0004\ntype: float\ndimension: 3\nsizes: 2 2 2\nspacings: 1 2 3\nspace origin: 4 5 6\nencoding: ascii\n\n1 2 3 4 5 6 7 8\n"
        let loader = NRRDLoader()
        loader.setSegmentation(true)
        let volume = try loader.parse(Data(ascii.utf8))
        #expect(volume.xLength == 2 && volume.yLength == 2 && volume.zLength == 2)
        #expect(volume.data.length == 8)
        #expect(volume.getData(0, 0, 0) == 1)
        #expect(volume.getData(1, 1, 1) == 8)
        #expect(volume.spacing == [1, 2, 3])
        #expect(volume.offset == [4, 5, 6])
        #expect(volume.segmentation)
        #expect(volume.min == 1 && volume.max == 8)

        var raw = Data("NRRD0004\ntype: uchar\ndimension: 3\nsizes: 2 1 1\nencoding: raw\n\n".utf8)
        raw.append(contentsOf: [10, 200])
        let rawVolume = try NRRDLoader().parse(raw)
        #expect(rawVolume.getData(0, 0, 0) == 10)
        #expect(rawVolume.getData(1, 0, 0) == 200)
        #expect(rawVolume.spacing == [1, 1, 1])

        #expect(throws: NRRDLoaderError.self) {
            try loader.parse(Data("not nrrd".utf8))
        }
        let bad = "NRRD0004\ntype: float\ndimension: 3\nsizes: 2 2 2\nencoding: gzip\n\nx"
        #expect(throws: NRRDLoaderError.self) {
            try loader.parse(Data(bad.utf8))
        }
    }
}
