import SwiftUI

struct MediaCarousel<Item: MediaDisplayable>: View {
    let items: [Item]
    let isLoadingMore: Bool
    let onTap: (Item) -> Void
    let onLoadMore: () async -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 14) {
                ForEach(items) { item in
                    MediaCardView(item: item)
                        .onTapGesture {
                            onTap(item)
                        }
                        .task {
                            guard item.id == items.last?.id else { return }
                            await onLoadMore()
                        }
                }

                if isLoadingMore {
                    ProgressView()
                        .frame(width: 44, height: 195)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
    }
}
