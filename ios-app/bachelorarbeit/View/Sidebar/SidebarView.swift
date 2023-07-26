import SwiftUI

/// NavigationSplitView for App Navigation
struct SidebarView: View {
    
    @State var selection: NavTag? = .gallery
    
    var body: some View {
        NavigationSplitView{
            List(selection: $selection){
                NavigationLink(value: NavTag.ar){
                    Label("Augmented Reality", systemImage: "arkit")
                }.tag(NavTag.ar)
                NavigationLink(value: NavTag.gallery){
                    Label("Gallery", systemImage: "photo.on.rectangle.angled")
                }.tag(NavTag.gallery)
                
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
            .navigationDestination(for: NavTag.self) { value in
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

