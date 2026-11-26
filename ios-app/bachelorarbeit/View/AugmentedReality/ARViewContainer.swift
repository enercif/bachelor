import SwiftUI
import RealityKit
import ARKit

struct ARViewContainer: UIViewRepresentable {
    
    /*
    @EnvironmentObject var backend: BackendManager
    
    func makeUIView(context: Context) -> ARView {
        
        return backend.arView
        
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {}
     */
    
    @EnvironmentObject var backend: BackendManager
    
    typealias UIViewType = ARView
    
    func makeUIView(context: Context) -> ARView {
        backend.arView.session.delegate = context.coordinator
        
        return backend.arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {
        
    }
    
    //MARK: - Coordinator
    class Coordinator: NSObject, ARSessionDelegate {
        var parent: ARViewContainer
        
        init(_ parent: ARViewContainer) {
            self.parent = parent
        }
        
        func session(_ session: ARSession, didUpdate frame: ARFrame) {
        }
                        
        func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        }
        
        ///CollaborationData was send
        @MainActor func session(_ session: ARSession, didOutputCollaborationData data: ARSession.CollaborationData) {
            if(!parent.backend.session.connectedPeers.isEmpty) {
                guard let encodedData = try? NSKeyedArchiver.archivedData(withRootObject: data, requiringSecureCoding: true)
                else { fatalError("DEBUG: Unexpectedly failed to encode collaboration data.") }
                parent.backend.sendToPeers(encodedData)
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator(self)
    }
    
}




struct AugmentedRealityView: View {
    
    var body: some View {
        ARViewContainer()
            .edgesIgnoringSafeArea(.all)
            .overlay(ToolBar(),alignment: .bottomTrailing)
    }
}
