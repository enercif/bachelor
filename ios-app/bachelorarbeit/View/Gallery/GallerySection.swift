import SwiftUI

struct GallerySection: View {
    
    @EnvironmentObject var usdzManager: USDZManager
    var title: String
    var filter: String
        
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
            
            if(usdzManager.availableModels.filter({$0.name.hasSuffix(filter)}).isEmpty){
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
                        ForEach(usdzManager.availableModels.filter({$0.name.hasSuffix(filter)})){
                            //TODO: Struct für USDZ Modelle
                            Text("\($0.name.replacingOccurrences(of: "_shape", with: ""))")
                                    .foregroundStyle(.white)
                                    .font(.title2)
                                    .frame(width: 200, height: 200)
                                    .background(.red)
                                    .cornerRadius(16)
                                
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
        GallerySection(title: "Title",filter: "shape")
            .environmentObject(USDZManager())
    }
}
