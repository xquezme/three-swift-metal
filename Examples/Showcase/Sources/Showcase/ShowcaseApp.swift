import Observation
import SwiftUI
import ThreeSwift

@MainActor
@Observable
final class ShowcaseModel {
    let rig: ShowcaseRig?
    let errorMessage: String?

    init() {
        do {
            rig = try ShowcaseScene.build()
            errorMessage = nil
        } catch {
            rig = nil
            errorMessage = error.localizedDescription
        }
    }
}

struct ShowcaseUIApp: App {
    var body: some SwiftUI.Scene {
        SwiftUI.WindowGroup("ThreeSwift Showcase") {
            ShowcaseRootView()
                .frame(minWidth: 960, minHeight: 600)
        }
    }
}

@MainActor
struct ShowcaseRootView: View {
    @State private var model = ShowcaseModel()

    var body: some View {
        if let rig = model.rig {
            MetalView(
                scene: rig.scene,
                camera: rig.camera,
                onHostReady: { host in
                    rig.configureRenderer(host.renderer)
                    host.onFrame = { [weak rig] time in
                        rig?.animate(time)
                    }
                },
            )
            .ignoresSafeArea()
        } else {
            Text(model.errorMessage ?? "Unable to start the showcase.")
                .foregroundStyle(.red)
                .padding()
        }
    }
}

@main
struct Showcase {
    @MainActor
    static func main() async throws {
        let arguments = CommandLine.arguments
        if let flagIndex = arguments.firstIndex(of: "--render") {
            let outputIndex = flagIndex + 1
            guard outputIndex < arguments.count else {
                fputs("Usage: Showcase --render <output.png>\n", stderr)
                exit(2)
            }
            let url = URL(fileURLWithPath: arguments[outputIndex])
            try await ShowcaseScene.render(to: url)
            print("Rendered \(url.path)")
            return
        }
        ShowcaseUIApp.main()
    }
}
