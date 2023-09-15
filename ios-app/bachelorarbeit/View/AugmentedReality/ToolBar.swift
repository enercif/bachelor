import SwiftUI

struct ToolBar: View{
    
    @EnvironmentObject var collab: CollabManager
    
    var body: some View{
        HStack{
            Button{
                
            } label: {
                Image(systemName: "plus")
            }
            .font(.largeTitle)
            .padding(20)
            
            Button{
                print("DEBUG: Pressed Collab Button")
                collab.startCollab()
            } label: {
                Image(systemName: "person.2.wave.2.fill")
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
