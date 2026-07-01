import Foundation

enum ImageStyle: String, CaseIterable, Codable, Identifiable {
    case realistic
    case anime
    case oilPainting
    case watercolor
    case cinematic
    case threeDRender
    case sketch
    case pixelArt

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .realistic: return "Realistic"
        case .anime: return "Anime"
        case .oilPainting: return "Oil Painting"
        case .watercolor: return "Watercolor"
        case .cinematic: return "Cinematic"
        case .threeDRender: return "3D Render"
        case .sketch: return "Sketch"
        case .pixelArt: return "Pixel Art"
        }
    }

    var iconName: String {
        switch self {
        case .realistic: return "camera.fill"
        case .anime: return "sparkles"
        case .oilPainting: return "paintbrush.fill"
        case .watercolor: return "drop.fill"
        case .cinematic: return "film.fill"
        case .threeDRender: return "cube.fill"
        case .sketch: return "pencil"
        case .pixelArt: return "square.grid.3x3.fill"
        }
    }
}
