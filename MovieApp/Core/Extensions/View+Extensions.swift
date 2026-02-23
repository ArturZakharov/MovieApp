import SwiftUI

extension View {
    func shimmer(isActive: Bool) -> some View {
        self.modifier(ShimmerModifier(isActive: isActive))
    }
}

struct ShimmerModifier: ViewModifier {
    let isActive: Bool
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        if isActive {
            content
                .overlay(
                    GeometryReader { geo in
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0),
                                .init(color: .white.opacity(0.35), location: 0.4),
                                .init(color: .white.opacity(0.35), location: 0.6),
                                .init(color: .clear, location: 1)
                            ],
                            startPoint: .init(x: phase - 1, y: 0.5),
                            endPoint: .init(x: phase, y: 0.5)
                        )
                        .frame(width: geo.size.width * 3)
                        .offset(x: -geo.size.width)
                    }
                )
                .onAppear {
                    withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                        phase = 2
                    }
                }
                .clipped()
        } else {
            content
        }
    }
}
