import UIKit
import ARKit
import RealityKit
import MultipeerConnectivity

extension BackendManager{
    
    func setupAR(){
        #if !targetEnvironment(simulator)
        arView.automaticallyConfigureSession = false
        #endif
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        config.environmentTexturing = .automatic
        config.isCollaborationEnabled = true
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            config.sceneReconstruction = .mesh
        }
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentationWithDepth){
            config.frameSemantics.insert(.personSegmentationWithDepth)
        }
        arView.session.run(config)
        arView.scene.synchronizationService = try? MultipeerConnectivityService(session: session)
        arView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap(recognizer:))))
    }
    
    //MARK: handleTap
    ///Handles taps on ARView
    @objc func handleTap(recognizer: UITapGestureRecognizer) {
        if let entity = selectedEntity{
            let tapLocation = recognizer.location(in: arView)
            let results = arView.raycast(from: tapLocation, allowing: .estimatedPlane, alignment: .horizontal)
            if let firstResult = results.first {
                placeModel(location: firstResult, entity: entity)
            }
        }
    }
    
    //MARK: placeModel
    func placeModel(location: ARRaycastResult, entity: ModelEntity){
        #if !targetEnvironment(simulator)
        let tempEntity = entity.clone(recursive: true)
        tempEntity.generateCollisionShapes(recursive: true)
        arView.installGestures([.all], for: tempEntity)
        let anchorEntity = AnchorEntity(world: location.worldTransform)
        anchorEntity.addChild(tempEntity)
        anchorEntity.name = UUID().uuidString
        print("DEBUG: AnchorName -> \(anchorEntity.name)")
        arView.scene.addAnchor(anchorEntity)

        let data = "HAVE_\(entity.name)".data(using: .utf8)!
        print("DEBUG: Send message: HAVE_\(entity.name)")
        sendToPeers(data)
        #endif

        selectedEntity = nil
        tempData = [location, entity, anchorEntity.name]
    }
    
    //MARK: startCollab
    func startCollab(){
        print("DEBUG: Starting Collab")
        serviceAdvertiser.startAdvertisingPeer()
        serviceBrowser.startBrowsingForPeers()
        online = true
    }
    
    //MARK: stopCollab
    func stopCollab(){
        print("DEBUG: Stopping Collab")
        serviceBrowser.stopBrowsingForPeers()
        serviceAdvertiser.stopAdvertisingPeer()
        session.disconnect()
        online = false
    }
}

//MARK: BrowserDelegate
extension BackendManager: MCNearbyServiceBrowserDelegate {
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 30)
        print("DEBUG: Inviting peer: \(peerID)")
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        
    }
}

//MARK: AdvertiserDelegate
extension BackendManager: MCNearbyServiceAdvertiserDelegate{
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, session)
        print("DEBUG: Accepting invite from peer: \(peerID)")
    }
    
    
}

//MARK: SessionDelegate
extension BackendManager: MCSessionDelegate{
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        
        if state == .connected{
            DispatchQueue.main.async {
                self.connectedPeers.append(peerID)
                print("DEBUG: Added Peer to connections")
            }
        }
        ///Not Connected State
        else if state == .notConnected {
            DispatchQueue.main.async {
                if let index = self.connectedPeers.firstIndex(of: peerID){
                    self.connectedPeers.remove(at: index)
                    print("DEBUG: Removed Peer from connections")
                }
            }
        }
    }
    
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        
        //TEST!!!!
        ///Use collaborationData
        if let collaborationData = try? NSKeyedUnarchiver.unarchivedObject(ofClass: ARSession.CollaborationData.self, from: data) {
            arView.session.update(with: collaborationData)
            return
        }
        
        if let encodedData = String(data: data, encoding: .utf8){
            
            ///Peer asks if you have a certain custom Model
            if encodedData.starts(with: "HAVE"){
                let modelName = String(encodedData.dropFirst("HAVE_".count))
                if(!searchModel(name: modelName)){
                    print("DEBUG: Model not found requesting it")
                    getImport(name: modelName)
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                        print("DEBUG: Sending GOT_\(modelName) to \(peerID)")
                        let data = "GOT_\(modelName)".data(using: .utf8)!
                        
                        do {
                            try session.send(data, toPeers: [peerID], with: .reliable )
                        } catch {
                            print("DEBUG: Error sending data to peers: \(error.localizedDescription)")
                        }
                    }
                }
            }
            
            if encodedData.starts(with: "GOT"){
                let modelName = String(encodedData.dropFirst("GOT_".count))
                print("DEBUG: Other peer got \(modelName)")
                let anchors = arView.scene.anchors
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    for anchor in anchors {
                        if(anchor.name.contains(self.tempData[2] as! String)){
                            anchor.removeFromParent()
                            ///Structure [0]: location, [1]: entity [2]: anchorName,
                            self.placeModel(location: self.tempData[0] as! ARRaycastResult, entity: self.tempData[1] as! ModelEntity)
                            print("DEBUG: Replaced \(modelName)")
                        }
                    }
                }
            }
        }
    }
    
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {
        
    }
    
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {
        
    }
    
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {
        
    }
    
    ///Send Data to select Peers
    func sendToPeers(_ data: Data){
        if(!session.connectedPeers.isEmpty){
            do {
                try session.send(data, toPeers: session.connectedPeers, with: .reliable )
            } catch {
                print("DEBUG: Error sending data to peers: \(error.localizedDescription)")
            }
        } else {
            print("DEBUG: No peers found")
        }
    }
}
