import SwiftUI
import RealityKit
import ARKit

struct ARViewContainer: UIViewRepresentable {
    
    @EnvironmentObject var collab: CollabManager
    
    func makeUIView(context: Context) -> ARView {
        
        collab.arView.session.delegate = context.coordinator
        
        return collab.arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {}
    
    //MARK: - Coordinator
    class Coordinator: NSObject, ARSessionDelegate {
        var parent: ARViewContainer
        
        init(_ parent: ARViewContainer) {
            self.parent = parent
        }
        
        func session(_ session: ARSession, didUpdate frame: ARFrame) {
           
        }
                        
        ///Anchor added to scene
        func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
           
        }
        
        ///CollaborationData was send
        func session(_ session: ARSession, didOutputCollaborationData data: ARSession.CollaborationData) {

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
