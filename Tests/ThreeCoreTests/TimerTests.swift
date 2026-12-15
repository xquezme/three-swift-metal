import CoreGraphics
import Testing
import ThreeMath

@testable import ThreeCore

@MainActor
@Suite("Timer")
struct TimerTests {
    @Test("Instancing")
    func instancing() {
        let timer = Timer()
        #expect(timer.getDelta() == 0)
        #expect(timer.getElapsed() == 0)
        #expect(timer.getTimescale() == 1)
    }

    @Test("update computes delta and elapsed")
    func updateComputesDeltaAndElapsed() {
        var time: CGFloat = 1000
        let timer = Timer { time }

        timer.update(1500)
        expectClose(timer.getDelta(), 0.5, tolerance: 1e-4)
        expectClose(timer.getElapsed(), 0.5, tolerance: 1e-4)

        time = 2000
        timer.update()
        expectClose(timer.getDelta(), 0.5, tolerance: 1e-4)
        expectClose(timer.getElapsed(), 1.0, tolerance: 1e-4)
    }

    @Test("timescale scales deltas")
    func timescaleScalesDeltas() {
        let timer = Timer { 0 }
        let returned = timer.setTimescale(2)
        #expect(returned === timer)
        #expect(timer.getTimescale() == 2)

        timer.update(500)
        expectClose(timer.getDelta(), 1.0, tolerance: 1e-4)
        expectClose(timer.getElapsed(), 1.0, tolerance: 1e-4)
    }

    @Test("reset rebases current time")
    func resetRebasesCurrentTime() {
        var time: CGFloat = 1000
        let timer = Timer { time }
        time = 1400
        let returned = timer.reset()
        #expect(returned === timer)

        time = 1500
        timer.update(1500)
        expectClose(timer.getDelta(), 0.1, tolerance: 1e-4)
        expectClose(timer.getElapsed(), 0.1, tolerance: 1e-4)
    }

    @Test("connect and dispose")
    func connectAndDispose() {
        let timer = Timer { 0 }
        timer.connect()
        timer.dispose()
        #expect(timer.getDelta() == 0)
    }
}
