import Foundation
import CoreGraphics

enum AspectRatio: String, CaseIterable, Codable, Identifiable {
    case square
    case portrait
    case landscape

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .square: return "Square"
        case .portrait: return "Portrait"
        case .landscape: return "Landscape"
        }
    }

    var ratioLabel: String {
        switch self {
        case .square: return "1:1"
        case .portrait: return "9:16"
        case .landscape: return "16:9"
        }
    }

    var previewWidth: CGFloat {
        switch self {
        case .square: return 24
        case .portrait: return 14
        case .landscape: return 32
        }
    }

    var previewHeight: CGFloat {
        switch self {
        case .square: return 24
        case .portrait: return 24
        case .landscape: return 18
        }
    }
}
