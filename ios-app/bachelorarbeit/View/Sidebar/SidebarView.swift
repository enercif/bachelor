import SwiftUI

/// NavigationSplitView for App Navigation
struct SidebarView: View {
    @StateObject var backend = BackendManager()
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
                
                //TODO: Add GuidedCapture Here
                Button{
                    
                } label: {
                    Label("Neue Photogrammmetrie", systemImage: "plus.square.fill")
                        .symbolRenderingMode(.hierarchical)
                }
                
                ImportButton()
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
        .environmentObject(backend)
    }
}



struct SidebarView_Previews: PreviewProvider {
    static var previews: some View {
        SidebarView()
    }
}

