import SwiftUI

struct GalleryView: View {
    @StateObject var usdzManager = USDZManager()
    
    var body: some View {
        ScrollView(.vertical){
            //TODO: Für Favoriten -> UserDefaults mit SanityChecks
            GallerySection(title: "Favoriten", filter: "fav")
            GallerySection(title: "Generative KI", filter: "shape")
            GallerySection(title: "Photogrammmetrie", filter: "photo")
            GallerySection(title: "Imports", filter: "import")
        }.environmentObject(usdzManager)
    }
}

struct GalleryView_Previews: PreviewProvider {
    static var previews: some View {
        GalleryView()
    }
}
