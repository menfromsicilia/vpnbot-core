import Vapor

struct ApiModule: ModuleInterface {
    func boot(_ app: Application) throws {
        let router = ApiRouter()
        try router.boot(routes: app.routes)
    }
}
