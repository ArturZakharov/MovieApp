import SwiftUI

extension Color {
    static let appBackground = Color(.systemBackground)
    static let appSecondaryBackground = Color(.secondarySystemBackground)
    static let starGoldColor = Color("StarGold")
    static let skeletonBaseColor = Color("SkeletonBase")
    static let appPurpleColor = Color("AppPurple")
}

extension LinearGradient {
    static let appBackground = LinearGradient(
        stops: [
            .init(color: .gradientTop, location: 0.0),
            .init(color: .gradientMid, location: 0.45),
            .init(color: .black, location: 1.0)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}
