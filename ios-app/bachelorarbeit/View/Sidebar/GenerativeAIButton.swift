import SwiftUI

/// Button in NavigationSplitView for New Generative AI
struct GenerativeAIButton: View {
    
    @StateObject var apiManager = APIManager()
    @State private var showAlert: Bool = false
    @State private var showRunning: Bool = false
    
    var body: some View {
        Button{
            apiManager.locked ? showRunning.toggle() : showAlert.toggle()
        } label: {
            Label("Neue Generative KI", systemImage: "plus.square.fill")
                .symbolRenderingMode(.hierarchical)
        }
        .environmentObject(apiManager)
        //  Form Alert to start Request
        .alert("Neue Generative KI", isPresented: $showAlert){
            TextField("Model Name", text: $apiManager.name)
            TextField("Prompt", text: $apiManager.prompt)
            Button("Kreativ"){
                runShape(10)
            }
            Button("Neutral"){
                runShape(20)
            }
            Button("Strikt"){
                runShape(30)
            }
            Button("Abbrechen", role: .cancel){
                apiManager.resetInputs()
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
    
    func runShape(_ scale: Int){
        apiManager.scale = scale
        apiManager.getShapE()
        apiManager.resetInputs()
    }
}

struct GenerativeAIButton_Previews: PreviewProvider {
    static var previews: some View {
        GenerativeAIButton()
    }
}
