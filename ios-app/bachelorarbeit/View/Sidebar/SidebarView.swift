import SwiftUI

/// NavigationSplitView for App Navigation
struct SidebarView: View {

    var body: some View {
        NavigationSplitView {
            List{
                NavigationLink(value: "Augmented Reality"){
                    Label("Augmented Reality", systemImage: "arkit")
                }
                NavigationLink(value: "Gallery"){
                    Label("Gallery", systemImage: "photo.on.rectangle.angled")
                }
                GenerativeAIButton()
                
                Button{
                    
                } label: {
                    Label("Neue Photogrammmetrie", systemImage: "plus.square.fill")
                        .symbolRenderingMode(.hierarchical)
                }
                Button{
                    
                } label: {
                    Label("Neuer Import", systemImage: "plus.square.fill")
                        .symbolRenderingMode(.hierarchical)
                }
            }
            .navigationDestination(for: String.self) { str in
                Text("Selected \(str) ")
            }
            .navigationTitle("BachelorApp")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button{
                        
                    } label: {
                        Text("Bearbeiten")
                    }
                }
            }
        } detail: {
            Text("Please select a row")
        }
    }
}



struct SidebarView_Previews: PreviewProvider {
    static var previews: some View {
        SidebarView()
    }
}

