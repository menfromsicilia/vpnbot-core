import Vapor

struct Networker: NetworkerOperations  {
    struct Body: Content {
        let inbound: String
        let id: UUID?
        let password: String?
    }
    
    var application: Application
    
    private var client: Client {
        application.client
    }

    init(application: Application) {
        self.application = application
    }
    
    // MARK: - Xray Node
    
    private var xrayNodeHeaders: HTTPHeaders {
        HTTPHeaders(
            [
                ("Accept", "application/json"),
                ("Authorization", "Bearer \(Environment.get("XRAY_NODE_TOKEN") ?? "")")
            ]
        )
    }
    
    func getUsers(for endpoint: String) async throws -> UsersResponse {
        let response = try await client.get(
            "http://\(endpoint)/user", 
            headers: xrayNodeHeaders
        ) { req in
            req.url.port = 8000
        }
        
        return try response.content.decode(UsersResponse.self, as: .json)
    }

    func createUser<T>(
        for endpoint: String, 
        inbound: InboundType, 
        id: UUID? = nil, 
        password: String? = nil
    ) async throws -> T where T : Content {
        let response = try await client.post(
            "http://\(endpoint)/user", 
            headers: xrayNodeHeaders
        ) { req in
            req.url.port = 8000
            
            let body = Body(
                inbound: inbound.name,
                id: id,
                password: password
            )
            try req.content.encode(body)
        }
        
        return try response.content.decode(T.self)
    }
    
    @discardableResult
    func deleteUser(
        for endpoint: String,
        id: UUID
    ) async throws -> HTTPStatus {
        let response = try await client.delete(
            "http://\(endpoint)/user", 
            headers: xrayNodeHeaders
        ) { req in
            req.url.port = 8000
            try req.query.encode(["id": id])
        }
        
        return response.status
    }

    func getInbounds(for endpoint: String) async throws -> InboundsResponse {
        let response = try await client.get(
            "http://\(endpoint)/inbound", 
            headers: xrayNodeHeaders
        ) { req in
            req.url.port = 8000
        }
        
        return try response.content.decode(InboundsResponse.self)
    }
    
    func countUsers(for endpoint: String) async throws -> Int {
        struct Parameters: Codable {
            let count: Int
        }
        let response = try await client.get(
            "http://\(endpoint)/user/count",
            headers: xrayNodeHeaders
        ) { req in
            req.url.port = 8000
        }
        
        return try response.content.decode(Parameters.self).count
    }
    
    func countActive(for endpoint: String) async throws -> Int {
        struct Parameters: Codable {
            let count: Int
        }
        let response = try await client.get(
            "http://\(endpoint)/user/count/active",
            headers: xrayNodeHeaders
        ) { req in
            req.url.port = 8000
        }
        
        return try response.content.decode(Parameters.self).count
    }
}
