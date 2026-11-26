import SwiftUI

struct FavButton: View {
    @EnvironmentObject var backend: BackendManager
    var usdzModel: USDZModel
    var body: some View {
        Button{
            usdzModel.isFav ? backend.removeFromFav(usdz: usdzModel) : backend.moveToFav(usdz: usdzModel)
        } label: {
            Image(systemName: usdzModel.isFav ? "heart.fill" : "heart")
        }.padding(10)
    }
}
