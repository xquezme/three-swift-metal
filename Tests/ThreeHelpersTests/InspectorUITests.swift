import Foundation
import Testing
import ThreeHelpers

@MainActor
@Suite("InspectorUI")
struct InspectorUITests {
    @Test("Creates graph lines, items, lists, and value controls")
    func uiModels() {
        let graph = Graph(maxPoints: 4)
        graph.addLine(id: "fps", color: "#ffffff")
        graph.addPoint(lineId: "fps", value: 60)
        graph.update()
        #expect(graph.lines["fps"]?.points.count == 1)

        let item = Item("Name", "Value")
        #expect(item.getValue(0) as? String == "Name")
        item.setValue(1, "Changed")
        #expect(item.getValue(1) as? String == "Changed")

        let list = List("Name", "Value")
        list.add(item)
        #expect(list.children.count == 1)

        let tab = Tab("Viewer")
        #expect(tab.title == "Viewer")
        tab.show()
        #expect(tab.isActive == false)

        let number = ValueNumber(value: 5, min: 0, max: 10)
        #expect(number.min == 0)
        #expect(number.max == 10)
        #expect(number.input.value == "5")
    }
}
