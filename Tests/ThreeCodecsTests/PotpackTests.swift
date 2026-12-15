import Testing
import ThreeCodecs

@Suite("Potpack")
struct PotpackTests {
    @Test("Packs boxes without overlap")
    func packsBoxes() {
        var boxes = [
            PotpackBox(w: 100, h: 50),
            PotpackBox(w: 50, h: 50),
            PotpackBox(w: 30, h: 80),
            PotpackBox(w: 40, h: 20),
        ]
        let result = potpack(&boxes)
        #expect(result.width > 0)
        #expect(result.height > 0)
        #expect(result.fill > 0.5 && result.fill <= 1.0)
        for box in boxes {
            #expect(box.x >= 0)
            #expect(box.y >= 0)
            #expect(box.x + box.w <= result.width + 1e-4)
            #expect(box.y + box.h <= result.height + 1e-4)
        }
        for i in boxes.indices {
            for j in boxes.indices where i < j {
                let a = boxes[i]
                let b = boxes[j]
                let overlap =
                    a.x < b.x + b.w && a.x + a.w > b.x
                    && a.y < b.y + b.h && a.y + a.h > b.y
                #expect(!overlap)
            }
        }
    }

    @Test("Empty input has an empty container")
    func emptyInput() {
        var boxes: [PotpackBox] = []
        let result = potpack(&boxes)
        #expect(result.width == 0)
        #expect(result.height == 0)
        #expect(result.fill == 0)
    }

    @Test("Single box fills the container")
    func singleBox() {
        var boxes = [PotpackBox(w: 32, h: 16)]
        let result = potpack(&boxes)
        #expect(result.width == 32)
        #expect(result.height == 16)
        #expect(abs(result.fill - 1) < 1e-5)
        #expect(boxes[0].x == 0)
        #expect(boxes[0].y == 0)
    }
}
