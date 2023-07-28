import QuickLookThumbnailing
import QuickLook
import SwiftUI

struct ModelView: View {
    
    var usdzModel: USDZModel
    var favView: Bool = false
    @State private var thumbnail: CGImage? = nil
    @State var qlURL: URL?
    
    var body: some View {
        if thumbnail != nil {
            VStack{
                Button{
                    qlURL = usdzModel.url
                } label: {
                    Image(self.thumbnail!, scale: (UIScreen.main.scale), label: Text("Preview"))
                        .overlay(favView ? nil : FavButton(usdzModel: usdzModel),alignment: .topLeading)
                }
                .cornerRadius(10)
                .quickLookPreview($qlURL)
                Text(usdzModel.entity.name)
            }
        } else {
            Image(systemName: "circle.dotted")
                .cornerRadius(10)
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
