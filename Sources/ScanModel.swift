import ARKit
import Combine
import SceneKit
import UIKit

struct ExportedFile: Identifiable {
    let url: URL
    var id: URL { url }
}

/// Acompanha a sessão do ARKit e acumula os pontos vistos enquanto o usuário anda.
final class ScanModel: NSObject, ObservableObject, ARSessionDelegate {
    @Published var status = "Toque em Iniciar e ande devagar"
    @Published var pointCount = 0
    @Published var isScanning = false
    @Published var exportedFile: ExportedFile?

    private var cloud = PointCloud()
    private let cloudNode = SCNNode()
    private var lastSample: TimeInterval = 0
    private var lastRedraw: TimeInterval = 0

    func attach(to view: ARSCNView) {
        view.scene.rootNode.addChildNode(cloudNode)
        view.session.delegate = self

        guard ARWorldTrackingConfiguration.isSupported else {
            status = "Este aparelho não suporta o rastreamento do ARKit"
            return
        }
        view.session.run(ARWorldTrackingConfiguration())
    }

    func toggleScanning() {
        isScanning.toggle()
        UIApplication.shared.isIdleTimerDisabled = isScanning
        status = isScanning ? "Escaneando: ande devagar" : "Pausado"
    }

    func clear() {
        cloud.removeAll()
        pointCount = 0
        cloudNode.geometry = nil
    }

    func export() {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let name = "nuvem_\(formatter.string(from: Date())).ply"
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url = folder.appendingPathComponent(name)

        do {
            try cloud.ply().write(to: url, atomically: true, encoding: .utf8)
            exportedFile = ExportedFile(url: url)
        } catch {
            status = "Falha ao salvar: \(error.localizedDescription)"
        }
    }

    // MARK: - ARSessionDelegate

    func session(_ session: ARSession, didUpdate frame: ARFrame) {
        guard isScanning,
              case .normal = frame.camera.trackingState,
              frame.timestamp - lastSample >= 0.1,
              let features = frame.rawFeaturePoints else { return }
        lastSample = frame.timestamp

        cloud.add(features, from: frame)
        pointCount = cloud.count

        if frame.timestamp - lastRedraw >= 0.5 {
            lastRedraw = frame.timestamp
            cloudNode.geometry = cloud.geometry()
        }
    }

    func session(_ session: ARSession, cameraDidChangeTrackingState camera: ARCamera) {
        switch camera.trackingState {
        case .normal:
            status = isScanning ? "Escaneando: ande devagar" : "Pronto"
        case .notAvailable:
            status = "Rastreamento indisponível"
        case .limited(.initializing):
            status = "Inicializando: mova o celular"
        case .limited(.excessiveMotion):
            status = "Muito rápido: ande mais devagar"
        case .limited(.insufficientFeatures):
            status = "Pouco detalhe ou pouca luz"
        case .limited(.relocalizing):
            status = "Relocalizando: volte a um lugar já visto"
        case .limited:
            status = "Rastreamento limitado"
        }
    }

    func session(_ session: ARSession, didFailWithError error: Error) {
        status = "Erro no ARKit: \(error.localizedDescription)"
    }
}
