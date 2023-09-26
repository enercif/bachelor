import Foundation
import RealityKit
import ARKit
import Combine


class USDZModel: Identifiable{
    @Published var isFav: Bool = false
    var entity: Entity
    var url: URL
    var modelEntity: ModelEntity?
    private var cancellable: AnyCancellable? = nil
    
    init(entity: Entity, url: URL) {
        self.entity = entity
        self.url = url
        
        self.cancellable = ModelEntity.loadModelAsync(contentsOf: url)
            .sink(receiveCompletion: { loadCompletion in
            }, receiveValue: { modelEntity in
                self.modelEntity = modelEntity
                modelEntity.name = entity.name
                print("DEBUG: ModelEntityName -> \(modelEntity.name)")
            })
    }
}
