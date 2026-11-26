import SwiftUI
import RealityKit

@MainActor
struct GuidedCapture: View {
    @EnvironmentObject var backend: BackendManager
    @StateObject var pgManager = PGManager()
    @State var name: String = ""

    var body: some View {
        if let session = pgManager.session {
            if case .completed = session.state{
                VStack{
                    Spacer()
                    Text("Scan Komplett")
                        .font(.title)
                    Spacer()
                    TextField("Name des 3D-Models", text: $name)
                        .frame(width: 300)
                    Spacer()
                    Button{
                        pgManager.endSession()
                        backend.getPG(name: name)
                        name = ""
                    } label: {
                        Text("Sende Request")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.bottom, 75)
                }
            } else {
                if session.userCompletedScanPass{
                    ScanPassView(session: session).environmentObject(pgManager)
                } else {
                    CaptureView(session: session).environmentObject(pgManager)
                }
            }
        } else {
            VStack{
                Spacer()
                Text(backend.lockedPG ? "Akutell läuft ein Request" : "Keine Session aktiv")
                Spacer()
                Button{
                    pgManager.startNewSession()
                } label: {
                    Text("Starte Session")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.bottom, 75)
                .disabled(backend.lockedPG)
            }
        }
    }
}
