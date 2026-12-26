import ARKit
import SceneKit
import SwiftUI

struct ContentView: View {
    @StateObject private var model = ScanModel()

    var body: some View {
        ZStack {
            ARViewContainer(model: model)
                .ignoresSafeArea()

            VStack {
                VStack(spacing: 4) {
                    Text(model.status)
                    Text("\(model.pointCount) pontos")
                        .font(.title2.monospacedDigit().bold())
                }
                .padding(12)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                Spacer()

                HStack(spacing: 12) {
                    Button(model.isScanning ? "Pausar" : "Iniciar") {
                        model.toggleScanning()
                    }
                    Button("Limpar", role: .destructive) {
                        model.clear()
                    }
                    .disabled(model.pointCount == 0)
                    Button("Exportar PLY") {
                        model.export()
                    }
                    .disabled(model.pointCount == 0)
                }
                .buttonStyle(.borderedProminent)
                .padding(12)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
            .padding()
        }
        .sheet(item: $model.exportedFile) { file in
            ShareSheet(url: file.url)
        }
    }
}

private struct ARViewContainer: UIViewRepresentable {
    let model: ScanModel

    func makeUIView(context: Context) -> ARSCNView {
        let view = ARSCNView()
        view.scene = SCNScene()
        model.attach(to: view)
        return view
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {}
}

private struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
