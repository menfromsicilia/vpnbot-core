import Vapor

struct UsersResponse: Content {
    struct User: Content {
        let id: String
        let inbound: String
    }

    let users: [User]?
}
