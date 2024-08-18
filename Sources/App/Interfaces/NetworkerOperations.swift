import Vapor

enum InboundType: String {
    case vless
    
    var name: String {
        rawValue
    }
}

protocol NetworkerOperations {
    var application: Application { get set }
    
    init(application: Application)
    
    func getUsers(for endpoint: String) async throws -> UsersResponse
    func createUser<T: Content>(for endpoint: String, inbound: InboundType, id: UUID?, password: String?) async throws -> T
    func deleteUser(for endpoint: String, id: UUID) async throws -> HTTPStatus
    
    func getInbounds(for endpoint: String) async throws -> InboundsResponse
    func countUsers(for endpoint: String) async throws -> Int
    func countActive(for endpoint: String) async throws -> Int
}
