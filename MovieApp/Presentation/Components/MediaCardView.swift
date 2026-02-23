import SwiftUI

struct MediaCardView<Item: MediaDisplayable>: View {
    let item: Item
    var width: CGFloat = 130

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            posterImage
            titleAndRating
        }
        .frame(width: width)
        .contentShape(Rectangle())
        .shadow(color: Color.appPurpleColor.opacity(0.45), radius: 6, x: 0, y: 0)
    }

    private var posterImage: some View {
        CachedAsyncImage(url: item.posterURL) { phase in
            Group {
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    posterPlaceholder
                default:
                    SkeletonView(cornerRadius: 10)
                }
            }
        }
        .frame(width: width, height: width * 1.5)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(alignment: .bottomLeading) {
            RatingBadgeView(rating: item.voteAverage)
                .padding(6)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.18), .white.opacity(0.04)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.6
                )
        }
    }

    private var titleAndRating: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(item.displayTitle)
                .font(.caption.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .multilineTextAlignment(.leading)

            Text(item.mediaType.displayName)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 2)
    }

    private var posterPlaceholder: some View {
        ZStack {
            Color.skeletonBaseColor
            Image(systemName: "film")
                .font(.title2)
                .foregroundStyle(.secondary)
        }
    }
}
