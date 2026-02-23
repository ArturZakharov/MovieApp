import SwiftUI

struct SkeletonView: View {
    var cornerRadius: CGFloat = 8

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Color.skeletonBaseColor)
            .shimmer(isActive: true)
    }
}

struct MediaCardSkeletonView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            SkeletonView(cornerRadius: 10)
                .aspectRatio(2/3, contentMode: .fit)

            SkeletonView()
                .frame(height: 12)
                .padding(.horizontal, 4)

            SkeletonView()
                .frame(width: 50, height: 10)
                .padding(.horizontal, 4)
        }
        .frame(width: 130)
    }
}

struct MediaGridSkeletonView: View {
    let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(0..<8, id: \.self) { _ in
                VStack(alignment: .leading, spacing: 6) {
                    SkeletonView(cornerRadius: 10)
                        .aspectRatio(2/3, contentMode: .fit)
                    SkeletonView().frame(height: 12)
                    SkeletonView().frame(width: 60, height: 10)
                }
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    ScrollView(.horizontal) {
        HStack(spacing: 12) {
            ForEach(0..<5, id: \.self) { _ in
                MediaCardSkeletonView()
            }
        }
        .padding()
    }
}
