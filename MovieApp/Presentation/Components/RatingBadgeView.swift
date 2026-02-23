import SwiftUI

struct RatingBadgeView: View {
    let rating: Double
    var style: Style = .compact

    enum Style {
        case compact
        case large
    }

    private var color: Color {
        switch rating {
        case 7.5...: return .green
        case 6.0..<7.5: return Color.orange
        default: return .red
        }
    }

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "star.fill")
                .font(style == .compact ? .caption2 : .footnote)
                .foregroundStyle(Color.starGoldColor)
            Text(String(format: "%.1f", rating))
                .font(style == .compact ? .caption2.bold() : .subheadline.bold())
                .foregroundStyle(.white)
        }
        .padding(.horizontal, style == .compact ? 6 : 8)
        .padding(.vertical, style == .compact ? 3 : 5)
        .background(color.opacity(0.85))
        .clipShape(Capsule())
    }
}
