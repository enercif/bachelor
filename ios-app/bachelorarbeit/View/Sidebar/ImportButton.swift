import SwiftUI

struct ImportButton: View {
    @EnvironmentObject var backend: BackendManager
    @State var showFile: Bool = false
    var body: some View {
        Button{
            showFile.toggle()
        } label: {
            Label("Neuer Import", systemImage: "plus.square.fill")
                .symbolRenderingMode(.hierarchical)
        }
        .fileImporter(isPresented: $showFile, allowedContentTypes: [.usdz]){ result in
            switch result{
                case .success(let url):
                backend.appendToImport(url: url)
                case .failure(let error):
                    print("DEBUG: \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    ImportButton()
}
