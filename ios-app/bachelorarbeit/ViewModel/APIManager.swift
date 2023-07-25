import Foundation

/// Class that handles Server Communication
@MainActor class APIManager: ObservableObject {
    
    let processInfoEnv = ProcessInfo.processInfo.environment
    @Published var prompt: String = ""
    @Published var name: String = ""
    var locked: Bool = false

    /// Request USDZ from Shap-E Server
    /// - Returns: USDZ Model
    func getShapE(){
        lockProcess()
        //TODO: Add Errors for: -MacOS Server down, -Windows Server Down
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!.appendingPathComponent("\(name)_shape.usdz")

        guard var urlRequest = createURLRequest(path: "shape", method: "POST")
        else {
            print("DEBUG: Error with the URL Rquest")
            return
        }

        let parameter:[String: Any] = ["prompt": prompt, "name": "\(name)_shape"]
        do {
            urlRequest.httpBody = try JSONSerialization.data(withJSONObject: parameter, options: .prettyPrinted)
        } catch let error {
            print("DEBUG: Error creating JSON body: \(error)")
        }

        let task = URLSession.shared.dataTask(with: urlRequest) { (data, res, err) in
            if((err) != nil){
                print("DEBUG: Error with URLSession -> \(String(describing: err))")
                return
            }
            guard let data = data else {
                print("DEBUG: Could not retrieve Data")
                return
            }
            do {
                try data.write(to: path)
                Task{
                     await self.unlockProcess()
                }
            } catch {
                print("DEBUG: Error saving usdz: \(error)")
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
