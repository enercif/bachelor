import SwiftUI

//TODO: Test another "Alert" Style
struct GAIButton2: View {
    @State var showSheet: Bool = false
    
    var body: some View {
        Button("Show Sheet"){
            showSheet.toggle()
        }
        .sheet(isPresented: $showSheet) {
            Text("Hello from the SwiftUI sheet!")
                .presentationDetents([.medium, .large])
        }
    }
}

struct GAIButton2_Previews: PreviewProvider {
    static var previews: some View {
        GAIButton2()
    }
}
