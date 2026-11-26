import Foundation
import RealityKit

extension BackendManager {
    
    //MARK: getImport
    /// Request USDZ from ShapE-API
    /// - Parameters:
    ///     - name: Name that the Model should have
    ///     - prompt: Prompt that describes the Model
    ///     - scale: Guidance Scale for ShapE
    /// - Returns: USDZ Model
    func getImport(name: String){
        
        ///Create path to ShapE directory
        let modelPath = documentsDir.appendingPathComponent("Import", isDirectory: true).appendingPathComponent("\(name).usdz")

        ///Create urlRequest
        guard var urlRequest = createURLRequest(path: "want\(name)", method: "GET")
        else {
            print("DEBUG: Error with the URL Rquest")
            return
        }
        
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        ///API Call
        let task = URLSession.shared.dataTask(with: urlRequest) { (data, res, err) in
            if(err != nil){
                print("DEBUG: Error with URLSession -> \(String(describing: err))")
                return
            }
            guard let data = data else {
                print("DEBUG: Could not retrieve Data")
                return
            }
            do {
                try data.write(to: modelPath)
                Task{ self.appendToImportfromURL(path:modelPath, name:name) }
                
            } catch {
                print("DEBUG: Error saving usdz: \(error)")
            }
        }
        task.resume()
    }
    
    //MARK: appendToImportfromURL
    ///Adds entity to ShapeE-Array
    /// - Parameters:
    ///     - path: URL where the entity is
    ///     - name: Name of the entity
    func appendToImportfromURL(path: URL, name: String){
        if let entity = try? Entity.load(contentsOf: path){
            entity.name = name
            let usdzModel = USDZModel(entity: entity, url: path)
            importModels.append(usdzModel)
        }
    }
    
    //MARK: appendToImport
    func appendToImport(url: URL){
        _ = url.startAccessingSecurityScopedResource()
        let name = url.lastPathComponent.replacingOccurrences(of: ".usdz", with: "")
        let importPath = documentsDir.appending(path: "Import", directoryHint: .isDirectory).appending(path: "\(name).usdz")
        do {
            try FileManager.default.moveItem(at: url, to: importPath)
            if let entity = try? Entity.load(contentsOf: importPath){
                entity.name = name
                let usdzModel = USDZModel(entity: entity, url: importPath)
                importModels.append(usdzModel)
                print("DEBUG: appended!")
            }
        } catch {
            print("DEBUG: Error while moving to Import -> \(error.localizedDescription)")
        }
    }
}
