import SwiftUI

/// NavigationSplitView for App Navigation
struct SidebarView: View {
    var body: some View {
        NavigationSplitView{
            List(){
                NavigationLink(value: NavValue.ar){
                    Label("Augmented Reality", systemImage: "arkit")
                }
                NavigationLink(value: NavValue.gallery){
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
            .navigationDestination(for: NavValue.self) { value in
                if(value == .ar){
                    AugmentedRealityView()
                } else {
                    GalleryView()
                }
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
            GalleryView()
        }
    }
}



struct SidebarView_Previews: PreviewProvider {
    static var previews: some View {
        SidebarView()
    }
}

