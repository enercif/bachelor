//
//  ContentView.swift
//  bachelorarbeit
//
//  Created by Enis Erdem Ciftci on 21.07.23.
//

import SwiftUI
import RealityKit

struct ContentView : View {
    @StateObject var apiManager = APIManager()

        var body: some View {
            //ARViewContainer().edgesIgnoringSafeArea(.all)
            VStack{
                TextField("Prompt Here", text: $apiManager.prompt)
                TextField("Name Here", text: $apiManager.name)
                Button{
                    apiManager.getModel()
                } label: {
                    Text("Send Prompt")
                }
            }.environmentObject(apiManager)
        }
}

struct ARViewContainer: UIViewRepresentable {
    
    func makeUIView(context: Context) -> ARView {
        
        let arView = ARView(frame: .zero)
        return arView
        
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {}
    
}

#if DEBUG
struct ContentView_Previews : PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
#endif
