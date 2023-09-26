import Foundation
import RealityKit
import MultipeerConnectivity
import ARKit

@MainActor class BackendManager: NSObject, ObservableObject{
    
    //FileManager
    let filemanager = FileManager.default
    let documentsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    let processInfoEnv = ProcessInfo.processInfo.environment
    
    //Models
    @Published var shapeEModels: [USDZModel] = []
    @Published var photoModels: [USDZModel] = []
    @Published var importModels: [USDZModel] = []
    @Published var favModels: [USDZModel] = []
    
    //Sync
    @Published var lockedPG : Bool = false
    var lockedGenAI: Bool = false
    
    //Multipeer
    let serviceType = "ar-bachdigeng"
    let myPeerID = MCPeerID(displayName: UIDevice.current.name)
    let serviceAdvertiser: MCNearbyServiceAdvertiser
    let serviceBrowser: MCNearbyServiceBrowser
    let session: MCSession
    @Published var connectedPeers: [MCPeerID] = []
    @Published var arView: ARView
    @Published var selectedEntity: ModelEntity?
    @Published var online = false
    var tempData: [Any]!
    
    override init(){
        session = MCSession(peer: myPeerID, securityIdentity: nil, encryptionPreference: .required)
        serviceAdvertiser = MCNearbyServiceAdvertiser(peer: myPeerID, discoveryInfo: nil, serviceType: serviceType)
        serviceBrowser = MCNearbyServiceBrowser(peer: myPeerID, serviceType: serviceType)
        arView = ARView(frame: .zero)
        
        super.init()
        
        //Backend
        shapeEModels = getAllFromDocuments(dir: "ShapE")
        photoModels = getAllFromDocuments(dir: "Photogrammmetrie")
        importModels = getAllFromDocuments(dir: "Import")
        createDir(dir: "Favorit")
        
        //Multipeer
        session.delegate = self
        serviceAdvertiser.delegate = self
        serviceBrowser.delegate = self
        serviceBrowser.stopBrowsingForPeers()
        serviceAdvertiser.stopAdvertisingPeer()
        
        //ARKit
        setupAR()
    }
    
    deinit{
        session.disconnect()
        serviceBrowser.stopBrowsingForPeers()
        serviceAdvertiser.stopAdvertisingPeer()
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
        var urlRequest = URLRequest(url: url, timeoutInterval: 360)
        urlRequest.httpMethod = "\(method)"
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
                print("DEBUG: Entityname -> \(entity.name)")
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
    
    //MARK: searchModel
    func searchModel(name: String) -> Bool{
        let allArrays = [shapeEModels, photoModels, importModels, favModels]
        for array in allArrays {
            if array.contains(where: { $0.entity.name == name }) {
                return true
            }
        }
        return false
    }
    
    //MARK: getModels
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
