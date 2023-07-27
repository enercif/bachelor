import Foundation
import RealityKit
import Combine

/// Class that manages the USDZ Models in the Documents Directory
class USDZManager: ObservableObject{
    @Published var shapeEModels: [USDZModel] = []
    @Published var photoModels: [USDZModel] = []
    @Published var importModels: [USDZModel] = []
    @Published var favModels: [USDZModel] = []
    let filemanager = FileManager.default
    
    init(){
        shapeEModels = getFromDocuments(path: "ShapE")
    }
    
    /// Gets all available USDZ Models from directory
    /// - Parameters:
    ///     - path: Directory to search Models in
    /// - Returns: Array of USDZModels
    func getFromDocuments(path: String) -> [USDZModel]{
        var modelsArray: [USDZModel] = []
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(path, isDirectory: true)
        let files = try! filemanager.contentsOfDirectory(atPath: path.path)
        for file in files where file.hasSuffix("usdz") {
            let url = path.appendingPathComponent(file)
            if let entity = try? Entity.load(contentsOf: url){
                entity.name = file.replacingOccurrences(of: ".usdz", with: "")
                modelsArray.append(USDZModel(entity: entity, url: url))
            } else {
                print("DEBUG: Error while loading Entity")
            }
        }
        
        return modelsArray
    }
    
    func getModels(type: ModelType) -> [USDZModel]{
        switch(type){
            case .fav:
                return favModels
                
            case .imp:
                return importModels
                
            case .photo:
                return photoModels
                
            case .shape:
                return shapeEModels
        }
    }
}

