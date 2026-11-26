import SwiftUI

struct ToolBar: View{
    
    //@EnvironmentObject var collab: CollabManager
    @EnvironmentObject var backend: BackendManager
    
    var body: some View{
        HStack{
            Button{
                print("DEBUG: Pressed Collab Button")
                backend.online ? backend.stopCollab() : backend.startCollab()
                
            } label: {
                Image(systemName: "person.2.wave.2.fill")
                    .foregroundStyle(backend.online ? backend.session.connectedPeers.isEmpty ? .orange : .green : .blue)
            }
            .font(.largeTitle)
            .padding(20)
        }
        .background(.thinMaterial)
        .cornerRadius(50)
        .padding()
    }
}


struct ToolBar_Previews: PreviewProvider {
    static var previews: some View {
        ToolBar()
    }
}
