import Foundation
import RealityKit

extension BackendManager {
    
    //MARK: getShapE
    /// Request USDZ from Shap-E Server
    /// - Parameters:
    ///     - name: Name that the Model should have
    ///     - prompt: Prompt that describes the Model
    ///     - scale: Guidance Scale for ShapE
    /// - Returns: USDZ Model
    func getShapE(name: String, prompt: String, scale: Int){
        lockProcessGenAI()
        
        ///Create path to ShapE directory
        let modelPath = documentsDir.appendingPathComponent("ShapE", isDirectory: true).appendingPathComponent("\(name).usdz")

        ///Create urlRequest
        guard var urlRequest = createURLRequest(path: "shape", method: "POST")
        else {
            print("DEBUG: Error with the URL Rquest")
            return
        }
        
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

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
                self.unlockProcessGenAI()
                return
            }
            guard let data = data else {
                print("DEBUG: Could not retrieve Data")
                self.unlockProcessGenAI()
                return
            }
            do {
                try data.write(to: modelPath)
                Task{ self.appendToShape(path:modelPath, name:name) }
                
            } catch {
                print("DEBUG: Error saving usdz: \(error)")
            }
            self.unlockProcessGenAI()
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
    
    //MARK: Lock/Unlock
    /// Locks the Process
    func lockProcessGenAI(){
        lockedGenAI = true
    }
    /// Unlocks the Process
    func unlockProcessGenAI(){
        lockedGenAI = false
    }
}
