import Foundation

struct VideoMapper {
    static func toDomain(_ dto: VideoDTO) -> VideoItem {
        VideoItem(
            id: dto.id,
            name: dto.name,
            key: dto.key,
            site: dto.site,
            type: dto.type
        )
    }
}
