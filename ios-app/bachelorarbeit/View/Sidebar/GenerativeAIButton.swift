import SwiftUI

/// Button in NavigationSplitView for New Generative AI
struct GenerativeAIButton: View {
    
    @StateObject var apiManager = APIManager()
    @State private var showAlert: Bool = false
    
    var body: some View {
        Button{
            showAlert.toggle()
        } label: {
            Label("Neue Generative KI", systemImage: "plus.square.fill")
                .symbolRenderingMode(.hierarchical)
        }
        .environmentObject(apiManager)
        .alert("Neue Generative KI", isPresented: $showAlert){
            TextField("Model Name", text: $apiManager.name)
            TextField("Prompt", text: $apiManager.prompt)
            Button("Senden"){
                apiManager.getShapE()
                apiManager.resetInputs()
            }
            Button("Abbrechen", role: .cancel){
                apiManager.resetInputs()
            }
        } message: {
            Text("Sende einen Request für Shap-E")
        }
    }
}

struct GenerativeAIButton_Previews: PreviewProvider {
    static var previews: some View {
        GenerativeAIButton()
    }
}
