//
//  File.swift
//  vpnbot-core
//
//  Created by Vitaliy Podolskiy on 31.07.2025.
//

import Vapor

struct TrojanResponse: Content {
    struct ConnectionConfig: Content {
        struct Tcp: Content {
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
        
        let level: Int
        let password: String
        let tcp: Tcp
    }
    
    let connectionConfig: ConnectionConfig
    let id: String
    let inbound: String
    
    var endpoint: String?
    var trojanConfigString: String?
}
