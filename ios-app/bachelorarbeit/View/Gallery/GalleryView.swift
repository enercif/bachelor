import SwiftUI

struct GalleryView: View {    
    var body: some View {
        ScrollView(.vertical){
            GallerySectionView(title: "Favoriten", type: ModelType.fav, favSection: true)
            GallerySectionView(title: "Generative KI", type: ModelType.shape)
            GallerySectionView(title: "Photogrammmetrie", type: ModelType.photo)
            GallerySectionView(title: "Imports", type: ModelType.imp)
        }
    }
}

struct GalleryView_Previews: PreviewProvider {
    static var previews: some View {
        GalleryView()
    }
}
