//TODO: Add Errors for: -MacOS Server down, -Windows Server Down
import Foundation

/// Class that handles Server Communication
@MainActor class APIManager: ObservableObject {
    
    let processInfoEnv = ProcessInfo.processInfo.environment
    @Published var prompt: String = ""
    @Published var name: String = ""

    /// Request USDZ from Shap-E Server
    /// - Returns: USDZ Model
    func getShapE(){
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!.appendingPathComponent("\(name).usdz")

        guard var urlRequest = createURLRequest(path: "shape", method: "POST")
        else {
            print("DEBUG: Error with the URL Rquest")
            return
        }

        let parameter:[String: Any] = ["prompt": prompt, "name": name]
        do {
            urlRequest.httpBody = try JSONSerialization.data(withJSONObject: parameter, options: .prettyPrinted)
        } catch let error {
            print("DEBUG: Error creating JSON body: \(error)")
        }

        let task = URLSession.shared.dataTask(with: urlRequest) { (data, res, err) in
            guard let data = data else {
                print("DEBUG: Could not retrieve Data")
                return
            }
            do {
                try data.write(to: path)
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
}
