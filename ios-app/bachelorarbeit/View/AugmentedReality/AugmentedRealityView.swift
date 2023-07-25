import SwiftUI
import RealityKit

struct AugmentedRealityView: View {
    var body: some View {
        ARViewContainer()
            .edgesIgnoringSafeArea(.all)
            .overlay(ToolBar(),alignment: .bottomTrailing)
    }
}

struct ARViewContainer: UIViewRepresentable {
    
    func makeUIView(context: Context) -> ARView {
        
        let arView = ARView(frame: .zero)
        return arView
        
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {}
    
}

struct AugmentedRealityView_Previews: PreviewProvider {
    static var previews: some View {
        AugmentedRealityView()
    }
}
