import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeRenderMetal

@MainActor
@Suite("XRButtons")
struct XRButtonTests {
    @Test("Native buttons report unsupported without a request handler")
    func unsupported() throws {
        let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
        let vr = VRButton.createButton(renderer: renderer)
        let ar = ARButton.createButton(renderer: renderer)
        let xr = XRButton.createButton(renderer: renderer)
        #expect(vr.title == "VR NOT SUPPORTED")
        #expect(ar.title == "AR NOT SUPPORTED")
        #expect(xr.title == "XR NOT SUPPORTED")
        #expect(!vr.enabled && !ar.enabled && !xr.enabled)
        #if os(macOS)
            #expect(vr.nativeButton is AnyObject)
        #endif
    }

    @Test("Native button requests and ends sessions and falls back modes")
    func sessions() async throws {
        let renderer = try MetalRenderer(offscreenWidth: 16, offscreenHeight: 16)
        var requestedModes: [String] = []
        let request: XRButtonSessionRequest = { mode, options in
            requestedModes.append(mode)
            if mode == "immersive-ar" { throw CancellationError() }
            return XRButtonSession()
        }
        let button = XRButton.createButton(renderer: renderer, sessionInit: ["requestSession": request])
        #expect(button.title == "START XR")
        #expect(button.enabled)
        button.click()
        try await Task.sleep(for: .milliseconds(20))
        #expect(button.title == "STOP XR")
        #expect(requestedModes == ["immersive-ar", "immersive-vr"])
        button.click()
        try await Task.sleep(for: .milliseconds(100))
        #expect(button.title == "START XR")

        let vrButton = VRButton.createButton(renderer: renderer, sessionInit: ["requestSession": request])
        vrButton.click()
        try await Task.sleep(for: .milliseconds(20))
        #expect(vrButton.title == "EXIT VR")
        #expect(requestedModes.last == "immersive-vr")
        vrButton.click()
        try await Task.sleep(for: .milliseconds(100))
        #expect(vrButton.title == "ENTER VR")

        let arRequest: XRButtonSessionRequest = { mode, _ in
            #expect(mode == "immersive-ar")
            return XRButtonSession()
        }
        let arButton = ARButton.createButton(renderer: renderer, sessionInit: ["requestSession": arRequest])
        arButton.click()
        try await Task.sleep(for: .milliseconds(20))
        #expect(arButton.title == "STOP AR")
        arButton.click()
        try await Task.sleep(for: .milliseconds(100))
        #expect(arButton.title == "START AR")
    }
}
