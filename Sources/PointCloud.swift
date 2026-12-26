import ARKit
import SceneKit

/// Nuvem de pontos em coordenadas do ARKit (metros, eixo Y para cima).
struct PointCloud {
    private static let limit = 500_000

    private var indexById: [UInt64: Int] = [:]
    private var positions: [SIMD3<Float>] = []
    private var colors: [SIMD3<Float>] = []

    var count: Int { positions.count }

    mutating func removeAll() {
        indexById.removeAll()
        positions.removeAll()
        colors.removeAll()
    }

    /// Junta os pontos do quadro atual. Um ponto já conhecido só tem a posição atualizada.
    mutating func add(_ features: ARPointCloud, from frame: ARFrame) {
        let image = frame.capturedImage
        CVPixelBufferLockBaseAddress(image, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(image, .readOnly) }

        for (point, id) in zip(features.points, features.identifiers) {
            if let index = indexById[id] {
                positions[index] = point
            } else if positions.count < Self.limit,
                      let color = Self.color(of: point, camera: frame.camera, image: image) {
                indexById[id] = positions.count
                positions.append(point)
                colors.append(color)
            }
        }
    }

    /// Cor do pixel da câmera onde o ponto aparece. A imagem do ARKit vem em YCbCr.
    private static func color(of point: SIMD3<Float>, camera: ARCamera, image: CVPixelBuffer) -> SIMD3<Float>? {
        let width = CVPixelBufferGetWidth(image)
        let height = CVPixelBufferGetHeight(image)
        let pixel = camera.projectPoint(point,
                                        orientation: .landscapeRight,
                                        viewportSize: CGSize(width: width, height: height))
        guard pixel.x >= 0, pixel.y >= 0, pixel.x < CGFloat(width), pixel.y < CGFloat(height),
              let lumaBase = CVPixelBufferGetBaseAddressOfPlane(image, 0),
              let chromaBase = CVPixelBufferGetBaseAddressOfPlane(image, 1) else { return nil }

        let x = Int(pixel.x)
        let y = Int(pixel.y)
        let luma = lumaBase.assumingMemoryBound(to: UInt8.self)
        let chroma = chromaBase.assumingMemoryBound(to: UInt8.self)
        let lumaOffset = y * CVPixelBufferGetBytesPerRowOfPlane(image, 0) + x
        let chromaOffset = (y / 2) * CVPixelBufferGetBytesPerRowOfPlane(image, 1) + (x / 2) * 2

        let yValue = Float(luma[lumaOffset]) / 255
        let cb = Float(chroma[chromaOffset]) / 255 - 0.5
        let cr = Float(chroma[chromaOffset + 1]) / 255 - 0.5

        let rgb = SIMD3<Float>(yValue + 1.402 * cr,
                               yValue - 0.344136 * cb - 0.714136 * cr,
                               yValue + 1.772 * cb)
        return simd_clamp(rgb, SIMD3<Float>(repeating: 0), SIMD3<Float>(repeating: 1))
    }

    func geometry() -> SCNGeometry? {
        guard !positions.isEmpty else { return nil }

        let element = SCNGeometryElement(indices: (0..<Int32(positions.count)).map { $0 },
                                         primitiveType: .point)
        element.pointSize = 0.01
        element.minimumPointScreenSpaceRadius = 2
        element.maximumPointScreenSpaceRadius = 6

        let geometry = SCNGeometry(sources: [Self.source(positions, .vertex), Self.source(colors, .color)],
                                   elements: [element])
        geometry.firstMaterial?.lightingModel = .constant
        return geometry
    }

    private static func source(_ values: [SIMD3<Float>], _ semantic: SCNGeometrySource.Semantic) -> SCNGeometrySource {
        let stride = MemoryLayout<SIMD3<Float>>.stride
        return SCNGeometrySource(data: values.withUnsafeBufferPointer { Data(buffer: $0) },
                                 semantic: semantic,
                                 vectorCount: values.count,
                                 usesFloatComponents: true,
                                 componentsPerVector: 3,
                                 bytesPerComponent: MemoryLayout<Float>.size,
                                 dataOffset: 0,
                                 dataStride: stride)
    }

    /// PLY em texto, com o eixo Z para cima (padrão do CloudCompare, QGIS e CAD).
    func ply() -> String {
        var lines = [
            "ply",
            "format ascii 1.0",
            "element vertex \(positions.count)",
            "property float x",
            "property float y",
            "property float z",
            "property uchar red",
            "property uchar green",
            "property uchar blue",
            "end_header"
        ]
        lines.reserveCapacity(lines.count + positions.count)

        for (p, c) in zip(positions, colors) {
            lines.append("\(p.x) \(-p.z) \(p.y) \(Int(c.x * 255)) \(Int(c.y * 255)) \(Int(c.z * 255))")
        }
        return lines.joined(separator: "\n") + "\n"
    }
}
