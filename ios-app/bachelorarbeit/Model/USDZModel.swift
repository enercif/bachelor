import Foundation
import RealityKit

class USDZModel: Identifiable{
    @Published var isFav: Bool = false
    var entity: Entity
    var url: URL
    
    init(entity: Entity, url: URL) {
        self.entity = entity
        self.url = url
    }
}
