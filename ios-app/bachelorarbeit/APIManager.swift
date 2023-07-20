//TODO: Add Errors for: -MacOS Server down, -Windows Server Down
import Foundation

@MainActor class APIManager: ObservableObject {

    @Published var prompt: String = ""
    @Published var name: String = ""
    @Published var scale: Int = 20

    ///Request USDZ from Server
    func getModel(){
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!.appendingPathComponent("\(name).usdz")

        guard var urlRequest = createURLRequest(path: "shape", method: "POST")
        else {
            print("DEBUG: Error with urlRequest")
            return
        }

        let parameter:[String: Any] = ["prompt": prompt, "name": name, "scale": scale]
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
        print("DEBUG: Creating URL with IP: \(String(describing: ProcessInfo.processInfo.environment["SERVER_IP"]!)), PORT: \(String(describing: ProcessInfo.processInfo.environment["SERVER_PORT"]!))")

        guard let url = URL(string: "\(String(describing: ProcessInfo.processInfo.environment["SERVER_IP"]!)):\(String(describing: ProcessInfo.processInfo.environment["SERVER_PORT"]!))/shape")
        else {
            print("DEBUG: Invalid URL")
            return nil
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "\(method)"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        return urlRequest
    }
}
