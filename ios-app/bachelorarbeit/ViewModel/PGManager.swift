import RealityKit
import SwiftUI


@MainActor
class PGManager: ObservableObject{
    @Published var session: ObjectCaptureSession?
    @Published var iteration: Int = 1
    var config: ObjectCaptureSession.Configuration?
    var picturesDir: URL!
    
    init(){
        deleteInput()
        session = ObjectCaptureSession()
        config = ObjectCaptureSession.Configuration()
        config!.isOverCaptureEnabled = true
        picturesDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appending(path: "Input/", directoryHint: .isDirectory)
        session!.start(imagesDirectory: picturesDir, configuration: config!)
    }
    
    func startNewSession(){
        deleteInput()
        session = ObjectCaptureSession()
        config = ObjectCaptureSession.Configuration()
        config!.isOverCaptureEnabled = true
        picturesDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appending(path: "Input/", directoryHint: .isDirectory)
        session!.start(imagesDirectory: picturesDir, configuration: config!)
    }
    
    func endSession(){
        session = nil
        config = nil
    }
    
    func deleteInput(){
        let inputPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appending(path: "Input/", directoryHint: .isDirectory)
        
        if(FileManager.default.fileExists(atPath: inputPath.path)){
            do {
                try FileManager.default.removeItem(at: inputPath)
                print("DEBUG: Removed Directory")
            } catch {
                print("DEBUG: Error deleting dir -> \(error)")
            }
        } else {
            print("DEBUG: No Input dir found")
        }
    }
}
