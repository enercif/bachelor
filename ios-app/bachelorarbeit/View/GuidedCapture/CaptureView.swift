import SwiftUI
import RealityKit

struct CaptureView: View {
    
    @EnvironmentObject var backend: BackendManager
    var session: ObjectCaptureSession
    
    var body: some View {
        ZStack{
            ObjectCaptureView(session: session)
            if case .ready = session.state{
                VStack{
                    Spacer()
                    Button{
                        session.startDetecting()
                    } label: {
                        Text("Start Detecting")
                            .frame(width: 120)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.bottom, 75)
                    .disabled(backend.lockedPG)
                }
            }
            else if case .detecting = session.state{
                VStack{
                    Spacer()
                    Button{
                        session.startCapturing()
                    } label: {
                        Text("Start Capturing")
                            .frame(width: 120)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.bottom, 75)
                }
            }
            else if case .capturing = session.state {
                VStack{
                    Spacer()
                    HStack{
                        Text("\(session.numberOfShotsTaken) Pictures taken")
                            .padding(.horizontal, 100)
                            .padding(.bottom, 75)
                            .foregroundStyle(.white)
                            .font(.title3)
                        Spacer()
                    }
                    
                }
            }
        }
    }
}
