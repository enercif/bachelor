import SwiftUI

struct ToolBar: View{
    var body: some View{
        HStack{
            Button{
                
            } label: {
                Image(systemName: "plus")
            }
            .font(.largeTitle)
            .padding(20)
            
            Button{
                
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
