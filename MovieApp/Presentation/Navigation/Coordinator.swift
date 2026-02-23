
import SwiftUI

@Observable
class Coordinator <CoordinatorPage: Coordinatable> {
    var path: NavigationPath = NavigationPath()
    var sheet: CoordinatorPage?
    
    enum PushType {
        case link
        case sheet
    }
    enum PopType {
        case link(last: Int)
        case sheet
    }
    
    func push(_ page: CoordinatorPage, type: PushType = .link) {
        switch type {
        case .link:
            path.append(page)
        case .sheet:
            sheet = page
        }
    }
    
    func pop(type: PopType = .link(last: 1)) {
        switch type {
        case .link(let last):
            path.removeLast(last)
        case .sheet:
            sheet = nil
        }
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
}
