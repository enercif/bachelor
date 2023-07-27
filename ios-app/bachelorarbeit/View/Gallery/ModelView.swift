import QuickLookThumbnailing
import SwiftUI


struct ModelView: View {

    var usdzModel: USDZModel
    @State private var thumbnail: CGImage? = nil
    
    var body: some View {
        if thumbnail != nil {
            VStack{
                Image(self.thumbnail!, scale: (UIScreen.main.scale), label: Text("Preview"))
                    .overlay(OOVERLAY(),alignment: .topLeading)
                Text(usdzModel.entity.name)
            }
        } else {
            Text("Error")
                .foregroundStyle(.red)
                .font(.title2)
                .background(.white)
                .cornerRadius(16)
                .onAppear(perform: generateThumbnail)
        }
    }
    
    func generateThumbnail(){
        let size: CGSize = CGSize(width: 180, height: 180)
        let request = QLThumbnailGenerator.Request(fileAt: usdzModel.url, size: size, scale: (UIScreen.main.scale), representationTypes: .all)
        let generator = QLThumbnailGenerator.shared
        
        generator.generateRepresentations(for: request){ (thumbnail, type, error) in
            DispatchQueue.main.async {
                if thumbnail == nil || error != nil{
                    print("DEBUG: Thumbnail failed")
                } else {
                    DispatchQueue.main.async {
                        self.thumbnail = thumbnail!.cgImage
                    }
                }
            }
        }
    }
}

struct OOVERLAY: View {
    var body: some View {
        Button{
            
        } label: {
            Image(systemName: "heart")
        }
    }
}
