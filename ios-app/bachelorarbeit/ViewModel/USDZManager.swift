import Foundation
import RealityKit
import Combine

/// Class that manages the USDZ Models in the Documents Directory
class USDZManager: ObservableObject{
    @Published var availableModels: [Entity] = []
    let filemanager = FileManager.default
    
    init(){
        getFromDocuments()
    }
    
    /// Adds all available USDZ Models from Documents to availableModel
    func getFromDocuments() {
        availableModels = []
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let files = try! filemanager.contentsOfDirectory(atPath: path.path)
        for file in files where file.hasSuffix("usdz") {
            let url = path.appendingPathComponent(file)
            if let entity = try? Entity.load(contentsOf: url){
                entity.name = file.replacingOccurrences(of: ".usdz", with: "")
                availableModels.append(entity)
            } else {
                print("DEBUG: Error while loading Entity")
            }
        }
    }
}

