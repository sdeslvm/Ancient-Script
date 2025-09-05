import Foundation
import SwiftUI

struct AncientEntryScreen: View {
    @StateObject private var loader: AncientWebLoader

    init(loader: AncientWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            AncientWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                AncientProgressIndicator(value: percent)
            case .failure(let err):
                AncientErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                AncientOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct AncientProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            AncientLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct AncientErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct AncientOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
