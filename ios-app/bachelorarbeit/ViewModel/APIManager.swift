import Foundation

/// Class that handles Server Communication
@MainActor class APIManager: ObservableObject {
    
    let processInfoEnv = ProcessInfo.processInfo.environment
    @Published var prompt: String = ""
    @Published var name: String = ""
    var scale: Int = 20
    var locked: Bool = false

    /// Request USDZ from Shap-E Server
    /// - Returns: USDZ Model
    func getShapE(){
        lockProcess()
        //TODO: Add Errors for: -MacOS Server down, -Windows Server Down
        
        ///Create path to ShapE directory
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("ShapE", isDirectory: true)
        
        ///If directory doesnt exist (first boot) create it
        if(!FileManager.default.fileExists(atPath: path.path)){
            do {
                try FileManager.default.createDirectory(at: path, withIntermediateDirectories: true)
                print("DEBUG: ShapE directory created")
            } catch {
                print("DEBUG: Error creating ShapE directory -> \(error.localizedDescription)")
            }
        }
        
        ///Append model to path
        let modelPath = path.appendingPathComponent("\(name).usdz")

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
            if((err) != nil){
                print("DEBUG: Error with URLSession -> \(String(describing: err))")
                Task{
                     await self.unlockProcess()
                }
                return
            }
            guard let data = data else {
                print("DEBUG: Could not retrieve Data")
                Task{
                     await self.unlockProcess()
                }
                return
            }
            do {
                try data.write(to: modelPath)
                Task{
                     await self.unlockProcess()
                }
            } catch {
                print("DEBUG: Error saving usdz: \(error)")
                Task{
                     await self.unlockProcess()
                }
            }
        }
        task.resume()
    }

    /// Tries to create a URL Request
    /// -   Parameters:
    ///     - path: Subdirectory of URL
    ///     - method: HTTP Method for URLRequest
    /// -   Returns: Created URLRequest or nil
    func createURLRequest(path: String, method: String) -> URLRequest?{
        
        guard let url = URL(string: "http://\(String(describing: processInfoEnv["SERVER_IP"]!)):\(String(describing: processInfoEnv["SERVER_PORT"]!))/\(path)")
        else {
            print("DEBUG: Invalid URL")
            return nil
        }
        print("DEBUG: Created URL: \(url)")

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "\(method)"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        return urlRequest
    }
    
    /// Sets the Inputs(name, prompt) back to an empty String
    func resetInputs(){
        name = ""
        prompt = ""
        scale = 20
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
