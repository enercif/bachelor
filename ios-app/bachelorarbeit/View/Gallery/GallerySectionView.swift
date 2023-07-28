import SwiftUI

struct GallerySectionView: View {
    @EnvironmentObject var backend: BackendManager
    var title: String
    var type: ModelType
    var favSection: Bool = false
    
    var body: some View {
        VStack{
            HStack{
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                Spacer()
                Button("Alle Anzeigen"){
                    
                }
            }
            .padding(.horizontal, 60)
            if(backend.getModels(type: type).isEmpty){
                HStack{
                    Spacer()
                    Text("Noch keine \(title) vorhanden")
                        .font(.footnote)
                        .padding(.vertical, 100)
                    Spacer()
                }
            } else{
                ScrollView(.horizontal){
                    HStack(spacing: 20) {
                        ForEach(backend.getModels(type: type)){
                            ModelView(usdzModel: $0, favView: favSection)
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                    .padding(.horizontal, 60)
                    .padding(.vertical)
                }
                Divider()
                    .padding(.horizontal, 60)
                    .padding(.bottom, 30)
            }
        }
    }
    
    struct GallerySection_Previews: PreviewProvider {
        static var previews: some View {
            GallerySectionView(title: "Title", type: ModelType.shape)
                .environmentObject(BackendManager())
        }
    }
