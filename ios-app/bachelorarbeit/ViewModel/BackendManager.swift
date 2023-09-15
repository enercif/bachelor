import Foundation
import RealityKit

@MainActor class BackendManager: ObservableObject{
    
    let filemanager = FileManager.default
    let documentsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    let processInfoEnv = ProcessInfo.processInfo.environment
    
    @Published var shapeEModels: [USDZModel] = []
    @Published var photoModels: [USDZModel] = []
    @Published var importModels: [USDZModel] = []
    @Published var favModels: [USDZModel] = []
    var locked: Bool = false
    
    init(){
        shapeEModels = getAllFromDocuments(dir: "ShapE")
        photoModels = getAllFromDocuments(dir: "Photogrammmetrie")
        importModels = getAllFromDocuments(dir: "Import")
        createDir(dir: "Favorit")
    }

    //MARK: getShapE
    /// Request USDZ from Shap-E Server
    /// - Parameters:
    ///     - name: Name that the Model should have
    ///     - prompt: Prompt that describes the Model
    ///     - scale: Guidance Scale for ShapE
    /// - Returns: USDZ Model
    func getShapE(name: String, prompt: String, scale: Int){
        lockProcess()
        //TODO: Add Errors for: -MacOS Server down, -Windows Server Down
        
        ///Create path to ShapE directory
        let modelPath = documentsDir.appendingPathComponent("ShapE", isDirectory: true).appendingPathComponent("\(name).usdz")

        ///Create urlRequest
        guard var urlRequest = createURLRequest(path: "shape", method: "POST")
        else {
            print("DEBUG: Error with the URL Rquest")
            return
        }

        ///Add parameters to urlRequest
        let parameter:[String: Any] = ["prompt": prompt, "name": "\(name)_shape", "scale": scale]
        do {
            urlRequest.httpBody = try JSONSerialization.data(withJSONObject: parameter, options: .prettyPrinted)
        } catch let error {
            print("DEBUG: Error creating JSON body: \(error)")
        }

        ///API Call
        let task = URLSession.shared.dataTask(with: urlRequest) { (data, res, err) in
            if(err != nil){
                print("DEBUG: Error with URLSession -> \(String(describing: err))")
                Task{ await self.unlockProcess() }
                return
            }
            guard let data = data else {
                print("DEBUG: Could not retrieve Data")
                Task{ await self.unlockProcess() }
                return
            }
            do {
                try data.write(to: modelPath)
                Task{
                    await self.appendToShape(path:modelPath, name:name)
                }
                
            } catch {
                print("DEBUG: Error saving usdz: \(error)")
            }
            Task{ await self.unlockProcess() }
        }
        task.resume()
    }
    
    //MARK: appendToShape
    ///Adds entity to ShapeE-Array
    /// - Parameters:
    ///     - path: URL where the entity is
    ///     - name: Name of the entity
    func appendToShape(path: URL, name: String){
        if let entity = try? Entity.load(contentsOf: path){
            entity.name = name
            let usdzModel = USDZModel(entity: entity, url: path)
            shapeEModels.append(usdzModel)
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
    
    //MARK: createURLRequest
    /// Tries to create a URL Request
    /// -   Parameters:
    ///     - path: Subdirectory of URL
    ///     - method: HTTP Method for URLRequest
    /// -   Returns: Created URLRequest or nil
    func createURLRequest(path: String, method: String) -> URLRequest?{
        let server_ip = String(describing: processInfoEnv["SERVER_IP"]!)
        let server_port = String(describing: processInfoEnv["SERVER_PORT"]!)
        guard let url = URL(string: "http://\(server_ip):\(server_port)/\(path)")
        else {
            print("DEBUG: Invalid URL")
            return nil
        }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "\(method)"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        return urlRequest
    }
    
    //MARK: removeFromFav
    /// Removes given USDZModel from "Favourite" Selection
    ///  - Parameters:
    ///     - usdz: USDZModel that will get removed from Favourite
    func removeFromFav(usdz: USDZModel){
        let path = documentsDir.appending(path: "Favorit", directoryHint: .isDirectory).appending(path: "\(usdz.entity.name).usdz")
        do{
            try FileManager.default.removeItem(at: path)
            usdz.isFav = false
            favModels = favModels.filter{$0.entity.name != usdz.entity.name}
            print("DEBUG: Removed from Favorit")
        } catch {
            print("DEBUG: Error while removing from Favorit")
        }
    }
    
    //MARK: moveToFav
    /// Adds USDZModel to "Favourite" Section
    ///  - Parameters:
    ///     - path: USDZModel that will get added to Favourite
    func moveToFav(usdz: USDZModel){
        let path = documentsDir.appending(path: "Favorit", directoryHint: .isDirectory).appending(path: "\(usdz.entity.name).usdz")
        do {
            try filemanager.copyItem(at: usdz.url, to: path)
            usdz.isFav = true
            favModels.append(usdz)
            print("DEBUG: Copyied to Favorit")
        } catch {
            print("DEBUG: Error copying \(usdz.url) to \(path)")
        }
    }
    
    //MARK: getAllFromDocuments
    /// Gets all available USDZ Models from directory
    /// - Parameters:
    ///     - path: Directory to search Models in
    /// - Returns: Array of USDZModels
    func getAllFromDocuments(dir: String) -> [USDZModel]{
        var modelsArray: [USDZModel] = []
        let path = documentsDir.appendingPathComponent(dir, isDirectory: true)
        let favPath = documentsDir.appending(path: "Favorit", directoryHint: .isDirectory)
        createDir(dir: dir)
        let files = try! filemanager.contentsOfDirectory(atPath: path.path)
        for file in files where file.hasSuffix("usdz") {
            let url = path.appendingPathComponent(file)
            if let entity = try? Entity.load(contentsOf: url){
                entity.name = file.replacingOccurrences(of: ".usdz", with: "")
                let usdzModel = USDZModel(entity: entity, url: url)
                if(FileManager.default.fileExists(atPath: favPath.appending(path: file).path)){
                    usdzModel.isFav = true
                    favModels.append(usdzModel)
                }
                modelsArray.append(usdzModel)
            } else {
                print("DEBUG: Error while loading Entity")
            }
        }
        return modelsArray
    }
    
    //MARK: createDir
    /// Creats directory if it did not exist
    /// - Parameters:
    ///     - dir: Name of the directory that should be created
    func createDir(dir: String){
        let path = documentsDir.appendingPathComponent(dir, isDirectory: true)
        if(!filemanager.fileExists(atPath: path.path)){
            do {
                try filemanager.createDirectory(at: path, withIntermediateDirectories: true)
                print("DEBUG: \(path) directory created")
            } catch {
                print("DEBUG: Error creating \(path) directory -> \(error.localizedDescription)")
            }
        }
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
    
    /// Locks the Process
    func lockProcess(){
        locked = true
    }
    /// Unlocks the Process
    func unlockProcess(){
        locked = false
    }
}
