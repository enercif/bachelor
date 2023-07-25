import SwiftUI

//TODO: DataModel for List?
//TODO: Programmatic Selection
enum Tag: String, Hashable {
        case ar
        case gallery
}

enum NavValue{
    case ar
    case gallery
}

/// NavigationSplitView for App Navigation
struct SidebarView: View {
    
    @State var selection: Tag? = .gallery
    
    var body: some View {
        NavigationSplitView{
            List(selection: $selection){
                NavigationLink(value: NavValue.ar){
                    Label("Augmented Reality", systemImage: "arkit")
                }.tag(Tag.ar)
                NavigationLink(value: NavValue.gallery){
                    Label("Gallery", systemImage: "photo.on.rectangle.angled")
                }.tag(Tag.gallery)
                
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
            Text("Please select a row")
        }
    }
}



struct SidebarView_Previews: PreviewProvider {
    static var previews: some View {
        SidebarView()
    }
}

