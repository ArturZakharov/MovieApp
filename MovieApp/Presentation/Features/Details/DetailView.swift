import SwiftUI
import UIKit

struct DetailView: View {

    @State private var viewModel: DetailViewModel
    @Environment(Coordinator<MainCoordinatorPages>.self) private var coordinator

    init(viewModel: DetailViewModel) {
        _viewModel = State(wrappedValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.isLoading {
                detailSkeleton
            } else if let error = viewModel.error, viewModel.detail == nil {
                ErrorView(error: error) { await viewModel.retry() }
                    .navigationBarTitleDisplayMode(.inline)
            } else if let detail = viewModel.detail {
                detailContent(detail)
            }
        }
        .task {
            await viewModel.load()
        }
    }

    // MARK: - Detail Content

    @ViewBuilder
    private func detailContent(_ detail: MediaDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                heroHeader(detail)
                infoSection(detail)
            }
        }
        .background {
            LinearGradient.appBackground
                .ignoresSafeArea()
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                backButton
            }
        }
    }

    // MARK: - Back Button

    private var backButton: some View {
        Button {
            coordinator.pop()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(width: 32, height: 32)
                .background(.regularMaterial, in: Circle())
                .shadow(color: .white.opacity(0.15), radius: 6, x: 0, y: 0)
        }
    }

    // MARK: - Backdrop Header

    private func heroHeader(_ detail: MediaDetail) -> some View {
        ZStack(alignment: .bottom) {
            CachedAsyncImage(url: detail.backdropURL ?? detail.posterURL) { phase in
                Group {
                    switch phase {
                    case .success(let image):
                        image.resizable()
                    case .failure, .empty:
                        Color.skeletonBaseColor
                            .overlay(
                                Image(systemName: "film")
                                    .font(.system(size: 56))
                                    .foregroundStyle(.secondary)
                            )
                    @unknown default:
                        Color.skeletonBaseColor
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 280)
            .clipped()

            LinearGradient(
                colors: [.clear, Color.black.opacity(0.9)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 160)

            VStack(alignment: .leading, spacing: 6) {
                Text(detail.title)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .shadow(radius: 4)

                if let tagline = detail.tagline, !tagline.isEmpty {
                    Text(tagline)
                        .font(.subheadline.italic())
                        .foregroundStyle(.white.opacity(0.8))
                }

                HStack(spacing: 10) {
                    RatingBadgeView(rating: detail.voteAverage, style: .large)

                    if let year = detail.releaseYear {
                        Label(year, systemImage: "calendar")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.white.opacity(0.9))
                    }

                    if let runtime = detail.formattedRuntime {
                        Label(runtime, systemImage: "clock")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.white.opacity(0.9))
                    }

                    if let seasons = detail.numberOfSeasons {
                        Label("\(seasons) season\(seasons > 1 ? "s" : "")", systemImage: "tv")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.white.opacity(0.9))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }

    // MARK: - Info Section

    private func infoSection(_ detail: MediaDetail) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            actionButtons(detail)

            if !detail.genres.isEmpty {
                genreChips(detail.genres)
            }

            keyDetailsGrid(detail)

            Divider()

            if !detail.overview.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Overview")
                        .font(.headline)
                    Text(detail.overview)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding()
    }

    // MARK: - Action Buttons

    private func actionButtons(_ detail: MediaDetail) -> some View {
        VStack(spacing: 10) {
            if let trailer = viewModel.trailerVideo {
                Button {
                    openYouTube(trailer)
                } label: {
                    Label("Play Trailer", systemImage: "play.fill")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }

            HStack(spacing: 12) {
                shareButtonLarge(detail)
                favoriteButtonLarge
            }
        }
    }

    // MARK: - YouTube

    private func openYouTube(_ video: VideoItem) {
        if let appURL = video.youtubeAppURL, UIApplication.shared.canOpenURL(appURL) {
            UIApplication.shared.open(appURL)
        } else if let webURL = video.youtubeWebURL {
            UIApplication.shared.open(webURL)
        }
    }

    // MARK: - Share

    private func shareButtonLarge(_ detail: MediaDetail) -> some View {
        Button {
            presentShareSheet(text: shareText(for: detail))
        } label: {
            Label("Share", systemImage: "square.and.arrow.up")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
                .background(Color.appSecondaryBackground)
                .foregroundStyle(.primary)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                )
        }
    }

    private func presentShareSheet(text: String) {
        guard
            let windowScene = UIApplication.shared.connectedScenes
                .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
            let rootVC = windowScene.keyWindow?.rootViewController
        else { return }

        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)

        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = rootVC.view
            popover.sourceRect = CGRect(
                x: rootVC.view.bounds.midX,
                y: rootVC.view.bounds.midY,
                width: 0, height: 0
            )
            popover.permittedArrowDirections = []
        }

        var topVC = rootVC
        while let presented = topVC.presentedViewController {
            topVC = presented
        }
        topVC.present(activityVC, animated: true)
    }

    private func shareText(for detail: MediaDetail) -> String {
        var text = "🎬 \(detail.title)"
        if let year = detail.releaseYear {
            text += " (\(year))"
        }
        text += "\n⭐ \(detail.formattedRating)/10"
        if !detail.overview.isEmpty {
            let preview = String(detail.overview.prefix(200))
            text += "\n\n\(preview)..."
        }
        if let url = detail.tmdbURL {
            text += "\n\n\(url.absoluteString)"
        }
        return text
    }

    // MARK: - Favorite Button

    private var favoriteButtonLarge: some View {
        Button {
            Task { await viewModel.toggleFavorite() }
        } label: {
            Label(
                viewModel.isFavorite ? "Saved" : "Favorite",
                systemImage: viewModel.isFavorite ? "heart.fill" : "heart"
            )
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(viewModel.isFavorite ? Color.pink.opacity(0.12) : Color.appSecondaryBackground)
            .foregroundStyle(viewModel.isFavorite ? .pink : .primary)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        viewModel.isFavorite ? Color.pink.opacity(0.4) : Color.secondary.opacity(0.2),
                        lineWidth: 1
                    )
            )
            .symbolEffect(.bounce, value: viewModel.isFavorite)
        }
        .disabled(viewModel.isTogglingFavorite)
    }

    // MARK: - Genre Chips

    private func genreChips(_ genres: [Genre]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(genres) { genre in
                    Text(genre.name)
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(Color.accentColor.opacity(0.15))
                        .foregroundStyle(Color.accentColor)
                        .clipShape(Capsule())
                }
            }
        }
    }

    // MARK: - Key Details Grid

    private func keyDetailsGrid(_ detail: MediaDetail) -> some View {
        let items = buildKeyDetails(detail)
        return LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
            spacing: 12
        ) {
            ForEach(items, id: \.label) { item in
                detailCell(label: item.label, value: item.value, icon: item.icon)
            }
        }
    }

    private func detailCell(label: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Color.accentColor)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.appSecondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private struct KeyDetail {
        let label: String
        let value: String
        let icon: String
    }

    private func buildKeyDetails(_ d: MediaDetail) -> [KeyDetail] {
        var items: [KeyDetail] = []
        items.append(KeyDetail(label: "Rating", value: "\(d.formattedRating)/10", icon: "star.fill"))
        items.append(KeyDetail(label: "Votes", value: formatCount(d.voteCount), icon: "person.2.fill"))
        if let runtime = d.formattedRuntime {
            items.append(KeyDetail(label: "Runtime", value: runtime, icon: "clock.fill"))
        }
        if let seasons = d.numberOfSeasons {
            items.append(KeyDetail(label: "Seasons", value: "\(seasons)", icon: "tv.fill"))
        }
        if let episodes = d.numberOfEpisodes {
            items.append(KeyDetail(label: "Episodes", value: "\(episodes)", icon: "play.square.stack.fill"))
        }
        if let status = d.status {
            items.append(KeyDetail(label: "Status", value: status, icon: "checkmark.seal.fill"))
        }
        if let year = d.releaseYear {
            items.append(KeyDetail(label: "Year", value: year, icon: "calendar"))
        }
        if !d.originalLanguage.isEmpty {
            items.append(KeyDetail(label: "Language", value: d.originalLanguage.uppercased(), icon: "globe"))
        }
        items.append(KeyDetail(label: "Type", value: d.mediaType.displayName, icon: "film.fill"))
        return Array(items.prefix(6))
    }

    private func formatCount(_ count: Int) -> String {
        if count >= 1_000_000 {
            return String(format: "%.1fM", Double(count) / 1_000_000)
        } else if count >= 1_000 {
            return String(format: "%.1fK", Double(count) / 1_000)
        }
        return "\(count)"
    }

    // MARK: - Skeleton

    private var detailSkeleton: some View {
        VStack(spacing: 0) {
            SkeletonView(cornerRadius: 0)
                .frame(maxWidth: .infinity, minHeight: 280)

            VStack(alignment: .leading, spacing: 16) {
                SkeletonView().frame(width: 220, height: 22)
                SkeletonView().frame(width: 140, height: 14)
                HStack(spacing: 12) {
                    SkeletonView().frame(width: 50, height: 24)
                    SkeletonView().frame(width: 60, height: 16)
                    SkeletonView().frame(width: 50, height: 16)
                }
                SkeletonView().frame(height: 44)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(0..<6, id: \.self) { _ in
                        SkeletonView().frame(height: 72)
                    }
                }
                SkeletonView().frame(height: 80).frame(maxWidth: .infinity)
                SkeletonView().frame(height: 60).frame(maxWidth: .infinity)
            }
            .padding()
        }
        .ignoresSafeArea(edges: .top)
    }
}
