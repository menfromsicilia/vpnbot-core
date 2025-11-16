import Vapor

struct ApiController {
    private let defaults = UserDefaults.standard
    private let serversKey = "servers"
    
    // MARK: - Utils
    
    /// Проверка работоспособности сервиса
    /// - Parameter req: запрос
    /// - Returns: HTTPStatus
    func health(req: Request) -> EventLoopFuture<HTTPStatus> {
        req.eventLoop.makeSucceededFuture(.ok)
    }

    /// Debug эндпоинт для диагностики
    /// - Parameter req: запрос
    /// - Returns: JSON с информацией
    func debug(req: Request) async throws -> Response {
        struct DebugInfo: Content {
            let hasApiKey: Bool
            let apiKeyLength: Int
            let timestamp: String
        }

        let storedKey = Environment.get("API_KEY_REQUESTS")
        let info = DebugInfo(
            hasApiKey: storedKey != nil,
            apiKeyLength: storedKey?.count ?? 0,
            timestamp: Date().description
        )

        return try await info.encodeResponse(for: req)
    }
}

// MARK: - Servers

extension ApiController {
    /// Список серверов для подключения
    /// - Parameter req: запрос
    /// - Returns: массив моделей серверов
    func getServers(req: Request) async throws -> [ServerDTO] {
        if 
            let data = defaults.data(forKey: serversKey),
            let servers = try? JSONDecoder().decode([ServerDTO].self, from: data)
        {
            return servers.filter { $0.active }
        }
        else {
            return []
        }
    }
    
    /// Установка серверов в БД
    func postServers(req: Request) async throws -> HTTPStatus {
        struct Parameters: Content {
            let servers: [ServerDTO]
        }
        guard let parameters = try? req.content.decode(Parameters.self) else {
            throw Abort(
                .badRequest,
                reason: "Missing servers for request"
            )
        }
        
        var prepared: [ServerDTO] = []
        for server in parameters.servers {
            let item = ServerDTO(
                id: server.id ?? UUID().uuidString,
                countryCode: server.countryCode,
                cityName: server.cityName,
                extName: server.extName,
                endpoint: server.endpoint,
                active: server.active
            )
            prepared.append(item)
        }
        let data = try JSONEncoder().encode(prepared)
        defaults.set(data, forKey: serversKey)
        
        return .created
    }
    
    /// Изменение серверов в БД
    /// - Parameter req: запрос
    /// - Returns: массив моделей серверов с измененными серверами
    func putServers(req: Request) async throws -> HTTPStatus {
        struct Parameters: Content {
            let servers: [ServerDTO]
        }
        guard let parameters = try? req.content.decode(Parameters.self) else {
            throw Abort(
                .badRequest,
                reason: "Missing servers for request"
            )
        }
        
        if
            let data = defaults.data(forKey: serversKey),
            var servers = try? JSONDecoder().decode([ServerDTO].self, from: data)
        {
            for server in parameters.servers {
                if let index = servers.firstIndex(where: { $0.id == server.id }) {
                    servers[index] = server
                }
            }
            
            let data = try JSONEncoder().encode(servers)
            defaults.set(data, forKey: serversKey)
        }
        
        return .ok
    }
    
    /// Удаление серверов из БД
    /// - Parameter req: запрос
    /// - Returns: массив моделей с удаленными серверами
    func deleteServers(req: Request) async throws -> HTTPStatus {
        struct Parameters: Content {
            let servers: [ServerDTO]
        }
        guard let parameters = try? req.content.decode(Parameters.self) else {
            throw Abort(
                .badRequest,
                reason: "Missing servers for request"
            )
        }
        
        if
            let data = defaults.data(forKey: serversKey),
            var servers = try? JSONDecoder().decode([ServerDTO].self, from: data)
        {
            for server in parameters.servers {
                if let index = servers.firstIndex(where: { $0.id == server.id }) {
                    servers.remove(at: index)
                }
            }
            
            let data = try JSONEncoder().encode(servers)
            defaults.set(data, forKey: serversKey)
        }
        
        return .ok
    }
}


// MARK: - Nodes

extension ApiController {
    /// Создание конфигурации для VLESS
    /// - Parameter req: запрос
    /// - Returns: результат выполнения операции
    func nodeCreateUserVless(req: Request) async throws -> Response {
        struct Parameters: Content {
            let endpoint: String
            let id: UUID
        }
        struct Body: Content {
            let tcp: String
            let ws: String
            let reality: String
        }
        
        guard let parameters = try? req.content.decode(Parameters.self) else {
            throw Abort(
                .badRequest,
                reason: "Missing parameters for request"
            )
        }
        
        let networker = Networker(application: req.application)
//        var response: VlessResponse = try await networker.createUser(
//            for: parameters.endpoint,
//            inbound: .vless,
//            id: parameters.id
//        )
//        response.endpoint = parameters.endpoint
        
//        let tcp = "vless://\(response.id)@\(parameters.endpoint):\(response.connectionConfig.tcp.port)?type=tcp&security=none#TCP:\(response.id)"
//        let ws = "vless://\(response.id)@\(parameters.endpoint):\(response.connectionConfig.websocket.port)?type=ws&security=none&path=\(response.connectionConfig.websocket.path)#WS:\(response.id)"
//        let reality = "vless://\(response.id)@\(parameters.endpoint):\(response.connectionConfig.tcpReality.port)?flow=\(response.connectionConfig.flowReality)&type=tcp&security=reality&fp=\(response.connectionConfig.tcpReality.reality.fingerprint)&sni=\(response.connectionConfig.tcpReality.reality.serverName)&pbk=\(response.connectionConfig.tcpReality.reality.publicKey)&sid=\(response.connectionConfig.tcpReality.reality.shortId)&spx=\(response.connectionConfig.tcpReality.reality.spiderX)#XTLS-Reality:\(response.id)"

        var response: TrojanResponse = try await networker.createUser(
            for: parameters.endpoint,
            inbound: .trojan,
            id: parameters.id
        )
        response.endpoint = parameters.endpoint
        
        let trojan = "trojan://\(response.connectionConfig.password)@\(parameters.endpoint):\(response.connectionConfig.tcp.port)?type=raw&security=reality&fp=\(response.connectionConfig.tcp.reality.fingerprint)&sni=\(response.connectionConfig.tcp.reality.serverName)&pbk=\(response.connectionConfig.tcp.reality.publicKey)&sid=\(response.connectionConfig.tcp.reality.shortId)&spx=\(response.connectionConfig.tcp.reality.spiderX)#Config: \(response.id)"
        
        let body = Body(
            tcp: trojan,
            ws: trojan,
            reality: trojan
        )
        
        return try await body.encodeResponse(for: req)
    }
    
    /// Удаление пользователя на ноде
    /// - Parameter req: запрос
    /// - Returns: результат выполнения операции
    func nodeDeleteUser(req: Request) async throws -> HTTPStatus {
        struct Parameters: Content {
            let endpoint: String
            let id: UUID
        }
        guard let parameters = try? req.content.decode(Parameters.self) else {
            throw Abort(
                .badRequest,
                reason: "Missing parameters for request"
            )
        }
        
        let networker = Networker(application: req.application)
        return try await networker.deleteUser(
            for: parameters.endpoint,
            id: parameters.id
        )
    }
}

/// Служебные запросы
extension ApiController {
    /// Получение активных пользователей с ноды
    /// - Parameter req: запрос
    /// - Returns: результат выполнения операции
    func nodeGetUsers(req: Request) async throws -> [UsersResponse.User] {
        struct Parameters: Content {
            let endpoint: String
        }
        guard let parameters = try? req.content.decode(Parameters.self) else {
            throw Abort(
                .badRequest,
                reason: "Missing parameters for request"
            )
        }
        let networker = Networker(application: req.application)
        let users = try await networker.getUsers(for: parameters.endpoint).users ?? []
        return users
    }
    
    /// Получение всех конфигураций с ноды
    /// - Parameter req: запрос
    /// - Returns: результат выполнения операции
    func nodeGetInbounds(req: Request) async throws -> InboundsResponse {
        struct Parameters: Content {
            let endpoint: String
        }
        guard let parameters = try? req.content.decode(Parameters.self) else {
            throw Abort(
                .badRequest,
                reason: "Missing parameters for request"
            )
        }
        
        let networker = Networker(application: req.application)
        let inbounds = try await networker.getInbounds(
            for: parameters.endpoint
        )
        return inbounds
    }
}
