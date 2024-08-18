import Vapor

struct VlessResponse: Content {
    struct ConnectionConfig: Content {
        struct Tcp: Content {
            let port: Int
        }
        
        struct TcpReality: Content {
            struct Reality: Content {
                let fingerprint: String
                let privateKey: String
                let publicKey: String
                let serverName: String
                let shortId: String
                let spiderX: String
            }
            
            let port: Int
            let reality: Reality
        }
        
        struct Websocket: Content {
            let path: String
            let port: Int
        }
        
        let encryption: String
        let flowReality: String
        let flowTcp: String
        let flowWs: String
        let level: Int
        let tcp: Tcp
        let tcpReality: TcpReality
        let websocket: Websocket
    }
    
    let connectionConfig: ConnectionConfig
    let id: String
    let inbound: String
    
    var endpoint: String?
}
