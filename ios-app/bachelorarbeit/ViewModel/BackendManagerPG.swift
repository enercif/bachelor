import Foundation
import RealityKit
import Zip

extension BackendManager {
    
    //MARK: zipData
    /// Compressen Directory
    /// - Parameters:
    ///     - url: Path to Directoy
    func zipData(url: URL){
        do {
            let zipFilePath = documentsDir.appendingPathComponent("archive.zip")
            try Zip.zipFiles(paths: [url], zipFilePath: zipFilePath, password: nil, progress: { (progress) -> () in
            })
            print("DEBUG: ZIP successfull")
        }
        catch {
          print("DEBUG: Error -> \(error)")
        }
    }
    
    //MARK: getPG
    /// Request USDZ from Photogrammetry-API
    /// - Parameters:
    ///     - name: Name that the Model should have
    /// - Returns: USDZ Model
    func getPG(name: String){
        
        lockedPG = true
        
        let modelPath = documentsDir.appendingPathComponent("Photogrammmetrie", isDirectory: true).appendingPathComponent("\(name).usdz")
        let zipFilePath = documentsDir.appendingPathComponent("archive.zip")
        
        ///Create urlRequest
        guard var urlRequest = createURLRequest(path: "pg", method: "POST")
        else {
            print("DEBUG: Error with the URL Rquest")
            return
        }
        let boundary = "Boundary-\(UUID().uuidString)"
        urlRequest.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        ///Read ZIP-Data
        guard let zipData = try? Data(contentsOf: zipFilePath)
        else {
            print("DEBUG: Can't read ZIP-Data")
            return
        }
        print("DEBUG: Can read ZIP-Data")
        
        ///Create HTTP-Body
        var body = Data()
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"modelName\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(name)_pg\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"zipfile\"; filename=\"archive.zip\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: application/zip\r\n\r\n".data(using: .utf8)!)
        body.append(zipData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        urlRequest.httpBody = body
        
        ///API Call
        let task = URLSession.shared.dataTask(with: urlRequest) { (data, res, err) in
            if(err != nil){
                print("DEBUG: Error with URLSession -> \(String(describing: err))")
                self.unlockProcessPG()
                return
            }
            guard let data = data else {
                print("DEBUG: Could not retrieve Data")
                self.lockedPG = false
                return
            }
            do {
                try data.write(to: modelPath)
                Task{ self.appendToPG(path:modelPath, name:name) }
            } catch {
                print("DEBUG: Error saving usdz: \(error)")
            }
            self.unlockProcessPG()
        }
        task.resume()
        
        do {
            try FileManager.default.removeItem(at: zipFilePath)
            print("DEBUG: Removed ZIP-File")
        } catch {
            print("DEBUG: Error deleting dir -> \(error)")
        }
    }
    
    
    //MARK: appendToPG
    ///Adds entity to Photogrammetry-Array
    /// - Parameters:
    ///     - path: URL where the entity is
    ///     - name: Name of the entity
    func appendToPG(path: URL, name: String){
        print("DEBUG: Appending PG")
        if let entity = try? Entity.load(contentsOf: path){
            entity.name = name
            let usdzModel = USDZModel(entity: entity, url: path)
            photoModels.append(usdzModel)
        }
    }
    
    
    //MARK: Lock/Unlock
    /// Locks the Process
    func lockProcessPG(){
        lockedPG = true
    }
    /// Unlocks the Process
    func unlockProcessPG(){
        lockedPG = false
    }
}
