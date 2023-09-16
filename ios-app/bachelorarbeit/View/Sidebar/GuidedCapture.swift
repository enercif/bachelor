import SwiftUI
import RealityKit

@MainActor
struct GuidedCapture: View {
    @EnvironmentObject var backend: BackendManager
    @StateObject var pgManager: PGManager = PGManager()
    @State var showSheet = false

    var body: some View {
        if let session = pgManager.session {
            ZStack{
                ObjectCaptureView(session: session)
                
                if backend.lockedPG {
                    VStack{
                        Spacer()
                        Text("Currently Running Job")
                            .font(.title)
                            .foregroundStyle(.white)
                        Spacer()
                    }
                }
                
                if case .ready = session.state{
                    VStack{
                        Spacer()
                        Button{
                            //session.startDetecting()
                            backend.getPG()
                        } label: {
                            Text("Starten")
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
                            Text("Capture")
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
                            Text("\(session.numberOfShotsTaken) Taken")
                                .padding(.horizontal, 100)
                                .padding(.bottom, 75)
                                .foregroundStyle(.white)
                            Spacer()
                        }
                        
                    }
                }
            }
            .onChange(of: session.userCompletedScanPass, {
                showSheet.toggle()
            })
            .sheet(isPresented: $showSheet, content: {
                SheetView(parent: self)
            })
            .environmentObject(pgManager)
        } else {
            Text("No Session Found")
        }
        
    }
}

struct SheetView: View{
    @EnvironmentObject var backend: BackendManager
    @EnvironmentObject var pgManager: PGManager
    
    var parent: GuidedCapture
    
    var body: some View{
        VStack{
            Spacer()
            
            if(pgManager.iteration <= 3){
                Text("\(pgManager.iteration) von 3 Scans beendet")
                    .font(.title)
            } else {
                Text("Genügend Scans beendet")
            }
            
            Spacer()
            
            ObjectCapturePointCloudView(session: pgManager.session!)
                .frame(height: 500)
                .padding()
            
            Spacer()
            
            Button{
                pgManager.iteration += 1
                pgManager.session?.beginNewScanPass()
            } label: {
                Text("Continue")
                    .frame(width: 120)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            
            
            if case .completed = pgManager.session!.state{
                Button{
                    //pgManager.startNewSession()
                    //parent.showSheet = false
                    //pgManager.endSession()
                    backend.getPG()
                } label: {
                    Text("Completed")
                        .frame(width: 120)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding()
                .padding(.bottom, 75)
            } else {
                Button{
                    backend.zipData(url: pgManager.picturesDir)
                    pgManager.session?.finish()
                } label: {
                    Text("Finish")
                        .frame(width: 120)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding()
                .padding(.bottom, 75)
            }
        }
    }
}
