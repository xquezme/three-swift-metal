import GalleryCore
import Observation
import SwiftUI
import ThreeSwift

@main
struct GalleryApp: App {
    var body: some SwiftUI.Scene {
        SwiftUI.WindowGroup("ThreeSwift Gallery") {
            GalleryView()
                .frame(minWidth: 1000, minHeight: 680)
        }
    }
}

@MainActor
struct GalleryView: View {
    @State private var model = GalleryModel()
    @State private var lastDragTranslation = CGSize.zero

    var body: some View {
        NavigationSplitView {
            List(GalleryExample.allCases, selection: $model.selected) { example in
                VStack(alignment: .leading, spacing: 2) {
                    Text(example.title)
                    Text(example.usesDSL ? "ThreeDSL" : "Class API")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .tag(example)
            }
            .navigationTitle("Examples")
            .frame(minWidth: 240)
        } detail: {
            ZStack(alignment: .topTrailing) {
                MetalView(
                    scene: nil,
                    camera: nil,
                    onHostReady: { host in
                        model.attach(host)
                    },
                )
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 1)
                        .onChanged { value in
                            let dx = value.translation.width - lastDragTranslation.width
                            let dy = value.translation.height - lastDragTranslation.height
                            lastDragTranslation = value.translation
                            model.controls.orbitYaw -= CGFloat(dx) * 0.006
                            model.controls.orbitPitch = max(
                                -1.35,
                                min(1.35, model.controls.orbitPitch - CGFloat(dy) * 0.006),
                            )
                        }
                        .onEnded { _ in
                            lastDragTranslation = .zero
                        }
                )
                .overlay(alignment: .bottomLeading) {
                    if !model.isLoaded {
                        ProgressView(model.errorMessage ?? "Loading \(model.selected.title)")
                            .padding(12)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
                            .padding(16)
                    }
                }
                ExampleControlsPanel(controls: model.controls, example: model.selected, model: model)
                    .padding(16)
            }
            .navigationTitle(model.selected.title)
        }
        .task(id: model.selected) {
            await model.load(model.selected)
        }
    }
}

@MainActor
struct ExampleControlsPanel: View {
    @Bindable var controls: GalleryControls
    let example: GalleryExample
    let model: GalleryModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Controls").font(.headline)
                Text("Drag to orbit. Use zoom slider.").font(.caption).foregroundStyle(.secondary)
                labeledSlider("Zoom", value: $controls.zoom, range: 0.35...2.5)
                HStack {
                    Button("Reset") { controls.resetCamera() }
                    Toggle("Pause", isOn: $controls.isPaused)
                        .toggleStyle(.switch)
                }
                labeledSlider("Time scale", value: $controls.timeScale, range: 0...3)
                labeledSlider("Exposure", value: $controls.exposure, range: 0...4)
                Toggle("Auto rotate", isOn: $controls.autoRotate)
                    .toggleStyle(.switch)

                switch example {
                case .textureUltraHDR:
                    labeledSlider("Metalness", value: $controls.metalness, range: 0...1)
                    labeledSlider("Roughness", value: $controls.roughness, range: 0...1)
                case .lightsSpotlight:
                    labeledSlider("Intensity", value: $controls.spotIntensity, range: 0...500)
                    labeledSlider("Distance", value: $controls.spotDistance, range: 0...20)
                    labeledSlider("Angle", value: $controls.spotAngle, range: 0...CGFloat.pi / 3)
                    labeledSlider("Penumbra", value: $controls.spotPenumbra, range: 0...1)
                    labeledSlider("Decay", value: $controls.spotDecay, range: 1...2)
                    labeledSlider("Focus", value: $controls.spotFocus, range: 0...1)
                    labeledSlider("Shadow", value: $controls.spotShadowIntensity, range: 0...1)
                    Toggle("Projected map", isOn: $controls.spotUseMap)
                        .toggleStyle(.switch)
                case .unrealBloom:
                    labeledSlider("Threshold", value: $controls.bloomThreshold, range: 0...1)
                    labeledSlider("Strength", value: $controls.bloomStrength, range: 0...3)
                    labeledSlider("Radius", value: $controls.bloomRadius, range: 0...1)
                default:
                    EmptyView()
                }

                Divider()
                Text("Metal").font(.headline)
                Toggle("Frame metrics", isOn: $controls.showFrameMetrics)
                    .toggleStyle(.switch)
                    .onChange(of: controls.showFrameMetrics) { _, _ in
                        model.updateMetrics()
                    }
                if !controls.frameMetricsText.isEmpty {
                    Text(controls.frameMetricsText)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Button(controls.captureActive ? "Stop GPU capture" : "Start GPU capture") {
                    model.toggleCapture()
                }
                Text("Ray tracing: \(controls.rayTracingAvailable ? "available" : "unavailable")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !controls.statusMessage.isEmpty {
                    Text(controls.statusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(14)
        }
        .frame(width: 250)
        .frame(maxHeight: 540)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private func labeledSlider(_ label: String, value: Binding<CGFloat>, range: ClosedRange<CGFloat>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label).font(.caption)
                Spacer()
                Text(String(format: "%.2f", value.wrappedValue))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            Slider(value: value, in: range)
        }
    }
}
