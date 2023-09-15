import SwiftUI
import RealityKit

struct ARViewContainer: UIViewRepresentable {
    
    @EnvironmentObject var collab: CollabManager
    
    func makeUIView(context: Context) -> ARView {
        
        return collab.arView
        
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {}
    
}




struct AugmentedRealityView: View {
    
    var body: some View {
        ARViewContainer()
            .edgesIgnoringSafeArea(.all)
            .overlay(ToolBar(),alignment: .bottomTrailing)
    }
}
