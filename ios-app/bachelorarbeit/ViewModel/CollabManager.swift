import MultipeerConnectivity
import RealityKit
import ARKit

class CollabManager: NSObject, ObservableObject {
    private let serviceType = "bachdigeng"
    private let myPeerID = MCPeerID(displayName: UIDevice.current.name)
    private let serviceAdvertiser: MCNearbyServiceAdvertiser
    private let serviceBrowser: MCNearbyServiceBrowser
    private let session: MCSession
    @Published var connectedPeers: [MCPeerID] = []
    @Published var arView: ARView
    
    @Published var selectedEntity: Entity?
    
    override init(){
        session = MCSession(peer: myPeerID, securityIdentity: nil, encryptionPreference: .required)
        serviceAdvertiser = MCNearbyServiceAdvertiser(peer: myPeerID, discoveryInfo: nil, serviceType: serviceType)
        serviceBrowser = MCNearbyServiceBrowser(peer: myPeerID, serviceType: serviceType)
        arView = ARView(frame: .zero)
        super.init()
        
        //Multipeer
        session.delegate = self
        serviceAdvertiser.delegate = self
        serviceBrowser.delegate = self
        serviceBrowser.stopBrowsingForPeers()
        serviceAdvertiser.stopAdvertisingPeer()
        
        //ARKit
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
    
    deinit{
        serviceBrowser.stopBrowsingForPeers()
        serviceAdvertiser.stopAdvertisingPeer()
    }
    
    
    func startCollab(){
        print("DEBUG: Starting Collab")
        serviceAdvertiser.startAdvertisingPeer()
        serviceBrowser.startBrowsingForPeers()
    }
    
    func stopCollab(){
        serviceBrowser.stopBrowsingForPeers()
        serviceAdvertiser.stopAdvertisingPeer()
    }
    
    ///Handles taps on ARView
    @objc func handleTap(recognizer: UITapGestureRecognizer) {
        if let entity = selectedEntity{
            let tapLocation = recognizer.location(in: arView)
            let results = arView.raycast(from: tapLocation, allowing: .estimatedPlane, alignment: .horizontal)
            if let firstResult = results.first {
                #if !targetEnvironment(simulator)
                let tempEntity = entity.clone(recursive: true)
                tempEntity.generateCollisionShapes(recursive: true)
                //let tryEntity = tempEntity as? Entity & HasCollision
                //arView.installGestures([.all], for: tryEntity!)
                let anchorEntity = AnchorEntity(world: firstResult.worldTransform)
                anchorEntity.addChild(tempEntity)
                anchorEntity.name = "ANCHOR_NAME"
                arView.scene.addAnchor(anchorEntity)
                #endif
                
                selectedEntity = nil
            }
        }
    }
}

//MARK: BrowserDelegate
extension CollabManager: MCNearbyServiceBrowserDelegate {
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 30)
        print("DEBUG: Inviting peer: \(peerID)")
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        
    }
}

//MARK: AdvertiserDelegate
extension CollabManager: MCNearbyServiceAdvertiserDelegate{
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, session)
        print("DEBUG: Accepting invite from peer: \(peerID)")
    }
    
    
}

//MARK: SessionDelegate
extension CollabManager: MCSessionDelegate{
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            self.connectedPeers = session.connectedPeers
        }
    }
    
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        
    }
    
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {
        
    }
    
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {
        
    }
    
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {
        
    }
}

