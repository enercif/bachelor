import SwiftUI

/// Button in NavigationSplitView for New Generative AI
struct GenerativeAIButton: View {
    
    @EnvironmentObject var backend: BackendManager
    @State private var showAlert: Bool = false
    @State private var showRunning: Bool = false
    @State var nameInput: String = ""
    @State var promptInput: String = ""
    
    var body: some View {
        Button{
            backend.locked ? showRunning.toggle() : showAlert.toggle()
        } label: {
            Label("Neue Generative KI", systemImage: "plus.square.fill")
                .symbolRenderingMode(.hierarchical)
        }
        //  Form Alert to start Request
        .alert("Neue Generative KI", isPresented: $showAlert){
            TextField("Model Name", text: $nameInput)
            TextField("Prompt", text: $promptInput)
            Button("Kreativ"){
                backend.getShapE(name: nameInput, prompt: promptInput, scale: 10)
            }
            Button("Neutral"){
                backend.getShapE(name: nameInput, prompt: promptInput, scale: 20)
            }
            Button("Strikt"){
                backend.getShapE(name: nameInput, prompt: promptInput, scale: 30)
            }
            Button("Abbrechen", role: .cancel){
                nameInput = ""
                promptInput = ""
            }
        } message: {
            Text("Sende einen Request für Shap-E")
        }
        //  Dissmisable Alert if APIManager is currently Running
        .alert("Neue Generative KI", isPresented: $showRunning){
            Button("OK", role: .cancel){}
        } message: {
            Text("Ein Request läuft bereits")
        }
    }
}

struct GenerativeAIButton_Previews: PreviewProvider {
    static var previews: some View {
        GenerativeAIButton()
    }
}
