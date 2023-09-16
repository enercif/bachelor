import SwiftUI

/// NavigationSplitView for App Navigation
struct SidebarView: View {
    @StateObject var backend = BackendManager()
    @StateObject var collab = CollabManager()
    var body: some View {
        NavigationSplitView(){
            List(){
                NavigationLink(value: NavValue.ar){
                    Label("Augmented Reality", systemImage: "arkit")
                }
                NavigationLink(value: NavValue.gallery){
                    Label("Gallery", systemImage: "photo.on.rectangle.angled")
                }
                
                GenerativeAIButton()
                
                NavigationLink(value: NavValue.pg){
                    Label("Neue Photogrammmetrie", systemImage: "plus.square.fill")
                        .symbolRenderingMode(.hierarchical)
                }
                
                ImportButton()
            }
            .navigationDestination(for: NavValue.self) { value in
                if(value == .ar){
                    ARViewContainer()
                        .edgesIgnoringSafeArea(.all)
                        .overlay(ToolBar(),alignment: .bottomTrailing)
                } else if (value == .gallery) {
                    GalleryView()
                } else if (value == .pg){
                    GuidedCapture()
                        .environmentObject(backend)
                }
            }
            .navigationTitle("BachelorApp")
        } detail: {
            GalleryView()
        }
        .environmentObject(backend)
        .environmentObject(collab)
    }
}



struct SidebarView_Previews: PreviewProvider {
    static var previews: some View {
        SidebarView()
    }
}

