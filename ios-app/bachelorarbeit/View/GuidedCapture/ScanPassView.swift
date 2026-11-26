import SwiftUI
import RealityKit

struct ScanPassView: View {
    @EnvironmentObject var pgManager: PGManager
    @EnvironmentObject var backend: BackendManager
    var session: ObjectCaptureSession
    
    var body: some View {
        VStack{
            Spacer()
                Text("\(pgManager.iteration) Scan beendet")
                    .font(.title)
                    .padding()
                Text("Es werden 3-4 Scans empfohlen")
            Spacer()
            ObjectCapturePointCloudView(session: pgManager.session!)
                .frame(height: 500)
                .padding()
            Spacer()
            Button{
                pgManager.iteration += 1
                pgManager.session?.beginNewScanPass()
            } label: {
                Text("Nächster Scan")
                    .frame(width: 120)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            Button{
                backend.zipData(url: pgManager.picturesDir)
                session.finish()
            } label: {
                Text("Capture Beenden")
                    .frame(width: 120)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding()
            .padding(.bottom, 75)
        }
    }
}
