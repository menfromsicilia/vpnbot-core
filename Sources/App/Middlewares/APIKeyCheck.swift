import Vapor

// 3f75f092-4019-4d98-8def-9d0af8fec75e

struct APIKeyCheck: Middleware {
    func respond(
        to request: Request,
        chainingTo next: Responder
    ) -> EventLoopFuture<Response> {
        guard
            let apiKey: String = request.headers["X-Api-Key"].first,
            let storedKey: String = Environment.get("API_KEY_REQUESTS"),
            apiKey == storedKey
        else {
            return request.eventLoop.makeFailedFuture(
                Abort(.forbidden)
            )
        }
        
        return next.respond(to: request)
    }
}
