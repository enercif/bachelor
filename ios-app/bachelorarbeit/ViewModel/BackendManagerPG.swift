import Foundation
import Zip

extension BackendManager {
    
    //MARK: zipData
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
    func getPG(){
        
        lockedPG = true
        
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
        
        let modelName = "IhrModellName"
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"modelName\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(modelName)\r\n".data(using: .utf8)!)
        
        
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
                //Task{ await self.unlockProcess() }
                self.lockedPG = false
                return
            }
            
            print("DEBUG: Inside URLSession")
            
            guard let data = data else {
                print("DEBUG: Could not retrieve Data")
                //Task{ await self.unlockProcess() }
                self.lockedPG = false
                return
            }
            do {
                //try data.write(to: modelPath)
                print("DEBUG: Data gotten: \(res) / \(data)")
                Task{
                    //await self.appendToShape(path:modelPath, name:name)
                }
                self.lockedPG = false
            } catch {
                print("DEBUG: Error saving usdz: \(error)")
                self.lockedPG = false
            }
            //Task{ await self.unlockProcess() }
        }
        task.resume()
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
