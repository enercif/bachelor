import SwiftUI

struct GalleryView: View {
    @StateObject var usdzManager = USDZManager()
    
    var body: some View {
        ScrollView(.vertical){
            GallerySection(title: "Favoriten", type: ModelType.fav)
            GallerySection(title: "Generative KI", type: ModelType.shape)
            GallerySection(title: "Photogrammmetrie", type: ModelType.photo)
            GallerySection(title: "Imports", type: ModelType.imp)
        }.environmentObject(usdzManager)
    }
}

struct GalleryView_Previews: PreviewProvider {
    static var previews: some View {
        GalleryView()
    }
}
