import Vapor

struct InboundsResponse: Content {
    struct Inbound: Content {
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
                let reality: Reality?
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

            let tcp: Tcp
            let tcpReality: TcpReality?
            let websocket: Websocket?
        }

        let connectionConfig: ConnectionConfig
        let inbound: String
    }

    let inbounds: [Inbound]
}
