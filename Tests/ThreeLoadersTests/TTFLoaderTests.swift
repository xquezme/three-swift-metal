import Foundation
import Testing
import ThreeCore
import ThreeLoaders

private let ttfFixtureLong =
    "AAEAAAAJAIAAAAAAY21hcAAAAAAAAACcAAAANGdseWYAAAAAAAAA0AAAAEloZWFkAAAAAAAAARwAAAA2aGhlYQAAAAAAAAFUAAAAJGhtdHgAAAAAAAABeAAAAAxsb2NhAAAAAAAAAYQAAAAQbWF4cAAAAAAAAAGUAAAAIG5hbWUAAAAAAAABtAAAAIxwb3N0AAAAAAAAAkAAAAAgAAAAAQADAAEAAAAMAAQAKAAAAAYAAgABAAAAQQBC//8AAABBAEL////A/8AAAQAAAAAAAAABAAAAAAK8ArwAAwAAAQEBAQAAAAACvAAAAAACvAAA/UQAAQBkAAADIAK8AAQAAAEBAQABAGQCvAAA/nD+1AAAAAABkAEsAAAAAAAAAQAAAAAAAAAAAABfDzz1AAAD6AAAAAAAAAAAAAAAAAAAAAD/zv84AyADhAAAAAgAAgABAAAAAAABAAADIP84AAADhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAwH0AAADIAAAA4QAAAAAAAAAAAAAAAAAIgAAAEkAAQAAAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQANgADAAEECQABABYAAAADAAEECQACAA4AFgADAAEECQAEABIAJAADAAEECQAGACAANgBUAGUAcwB0ACAARgBhAG0AaQBsAHkAUgBlAGcAdQBsAGEAcgBUAGUAcwB0ACAARgBvAG4AdABUAGUAcwB0AEYAbwBuAHQALQBSAGUAZwB1AGwAYQByAAMAAAAAAAD/BgBkAAAAAAAAAAAAAAAAAAAAAAAAAAA="

private let ttfFixtureShort =
    "AAEAAAAJAIAAAAAAY21hcAAAAAAAAACcAAAANGdseWYAAAAAAAAA0AAAAEpoZWFkAAAAAAAAARwAAAA2aGhlYQAAAAAAAAFUAAAAJGhtdHgAAAAAAAABeAAAAAxsb2NhAAAAAAAAAYQAAAAIbWF4cAAAAAAAAAGMAAAAIG5hbWUAAAAAAAABrAAAAIxwb3N0AAAAAAAAAjgAAAAgAAAAAQADAAoAAAAMAAwAAAAAACgAAAAAAAAAAgAAAEEAAABBAAAAAQAAAEIAAABCAAAAAgABAAAAAAK8ArwAAwAAAQEBAQAAAAACvAAAAAACvAAA/UQAAQBkAAADIAK8AAQAAAEBAQABAGQCvAAA/nD+1AAAAAABkAEsAAAAAAAAAQAAAAAAAAAAAABfDzz1AAAD6AAAAAAAAAAAAAAAAAAAAAD/zv84AyADhAAAAAgAAgAAAAAAAAABAAADIP84AAADhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAwH0AAADIAAAA4QAAAAAAAAAEQAlAAEAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEADYAAwABBAkAAQAWAAAAAwABBAkAAgAOABYAAwABBAkABAASACQAAwABBAkABgAgADYAVABlAHMAdAAgAEYAYQBtAGkAbAB5AFIAZQBnAHUAbABhAHIAVABlAHMAdAAgAEYAbwBuAHQAVABlAHMAdABGAG8AbgB0AC0AUgBlAGcAdQBsAGEAcgADAAAAAAAA/wYAZAAAAAAAAAAAAAAAAAAAAAAAAAAA"

private func ttfData(_ base64: String) -> Data {
    Data(base64Encoded: base64)!
}

@MainActor
@Suite("TTFLoader")
struct TTFLoaderTests {
    @Test("Extending")
    func extending() {
        let object = TTFLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = TTFLoader()
        #expect(loader.priority == "auto")
        #expect(loader.path == "")
        #expect(loader.reversed == false)
    }

    @Test("parse TrueType font with format 4 cmap and long loca")
    func parseFont() throws {
        let font = try TTFLoader().parse(ttfData(ttfFixtureLong))
        #expect(font.glyphs.count == 2)
        #expect(font.familyName == "Test Font")
        #expect(font.ascender == 1111)
        #expect(font.descender == -278)
        #expect(font.underlinePosition == -250)
        #expect(font.underlineThickness == 100)
        #expect(font.resolution == 1000)
        #expect(font.boundingBox == TTFFontData.BoundingBox(xMin: -50, xMax: 800, yMin: -200, yMax: 900))
        #expect(font.originalFontInformation["fullName"] == "Test Font")
        #expect(font.originalFontInformation["fontFamily"] == "Test Family")
        #expect(font.originalFontInformation["fontSubfamily"] == "Regular")
        #expect(font.originalFontInformation["postScriptName"] == "TestFont-Regular")

        let a = try #require(font.glyphs["A"])
        #expect(a.ha == 1111)
        #expect(a.xMin == 0)
        #expect(a.xMax == 972)
        #expect(a.o == "m 0 0 l 0 972 l 972 972 l 972 0 z ")

        let b = try #require(font.glyphs["B"])
        #expect(b.ha == 1250)
        #expect(b.xMin == 139)
        #expect(b.xMax == 1111)
        #expect(b.o == "m 139 0 l 1111 0 l 1111 556 q 139 972 556 972 z ")
    }

    @Test("parse format 12 cmap and short loca")
    func parseShortLoca() throws {
        let font = try TTFLoader().parse(ttfData(ttfFixtureShort))
        #expect(font.glyphs.count == 2)
        #expect(font.glyphs["A"]?.ha == 1111)
        #expect(font.glyphs["A"]?.o == "m 0 0 l 0 972 l 972 972 l 972 0 z ")
        #expect(font.glyphs["B"]?.ha == 1250)
        #expect(font.glyphs["B"]?.o == "m 139 0 l 1111 0 l 1111 556 q 139 972 556 972 z ")
        #expect(font.familyName == "Test Font")
    }

    @Test("reversed commands")
    func reversedCommands() throws {
        let loader = TTFLoader()
        loader.reversed = true
        let font = try loader.parse(ttfData(ttfFixtureLong))
        let a = try #require(font.glyphs["A"])
        #expect(a.o == "m 972 0 l 972 972 l 0 972 l 0 0 ")
        let b = try #require(font.glyphs["B"])
        #expect(b.o == "m 139 972 q 1111 556 556 972 l 1111 0 l 139 0 ")
    }

    @Test("load asynchronously and base entry point")
    func loadAsync() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "font.ttf", data: ttfData(ttfFixtureLong), in: directory)
        let loader = TTFLoader()
        let written = try await loader.loadAsync(url.path) as? TTFFontData
        #expect(written?.glyphs.count == 2)
        let parsed = TTFLoader().parse(ttfData(ttfFixtureLong) as Any) as? TTFFontData
        #expect(parsed?.glyphs.count == 2)
    }

    @Test("malformed input throws")
    func malformedInput() throws {
        #expect(throws: LoaderError.self) {
            _ = try TTFLoader().parse(Data())
        }
        #expect(throws: LoaderError.self) {
            _ = try TTFLoader().parse(Data(repeating: 0, count: 64))
        }
        var otto = Data("OTTO".utf8)
        otto.append(contentsOf: [UInt8](repeating: 0, count: 32))
        #expect(throws: LoaderError.self) {
            _ = try TTFLoader().parse(otto)
        }
        var ttc = Data("ttcf".utf8)
        ttc.append(contentsOf: [UInt8](repeating: 0, count: 32))
        #expect(throws: LoaderError.self) {
            _ = try TTFLoader().parse(ttc)
        }
        let full = ttfData(ttfFixtureLong)
        #expect(throws: LoaderError.self) {
            _ = try TTFLoader().parse(full.prefix(20))
        }
        var missingTable = full
        if let range = missingTable.range(of: Data("glyf".utf8)) {
            missingTable[range.lowerBound] = 0x58
        }
        #expect(throws: LoaderError.self) {
            _ = try TTFLoader().parse(missingTable)
        }
    }
}
