import SwiftUI

struct GallerySection: View {
    
    @EnvironmentObject var usdzManager: USDZManager
    var title: String
    var type: ModelType
    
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
            
            if(usdzManager.getModels(type: type).isEmpty){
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
                        ForEach(usdzManager.getModels(type: type)){
                            ModelView(usdzModel: $0)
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
            GallerySection(title: "Title", type: ModelType.shape)
                .environmentObject(USDZManager())
        }
    }
