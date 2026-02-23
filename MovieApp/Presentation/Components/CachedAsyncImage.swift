import SwiftUI
import Kingfisher

struct CachedAsyncImage<Content: View>: View {
    let url: URL?
    let content: (AsyncImagePhase) -> Content

    @State private var phase: AsyncImagePhase = .empty

    init(url: URL?, @ViewBuilder content: @escaping (AsyncImagePhase) -> Content) {
        self.url = url
        self.content = content
    }

    var body: some View {
        content(phase)
            .task(id: url?.absoluteString) {
                await load()
            }
    }

    private func load() async {
        guard let url else {
            phase = .empty
            return
        }

        phase = .empty

        do {
            let result = try await KingfisherManager.shared.retrieveImage(with: url)
            withAnimation(.easeIn(duration: 0.2)) {
                phase = .success(Image(uiImage: result.image))
            }
        } catch {
            phase = .failure(error)
        }
    }
}
