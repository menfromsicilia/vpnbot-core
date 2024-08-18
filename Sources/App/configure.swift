import Vapor

public func configure(_ app: Application) async throws {
    codable()
    server(app)
    try modules(app)
    
    info(app)
}

/// CODABLE
func codable() {
    /// JSONDecoder
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    decoder.dateDecodingStrategy = .iso8601
    ContentConfiguration.global.use(decoder: decoder, for: .json)
    
    /// JSONEncoder
    let encoder = JSONEncoder()
    encoder.keyEncodingStrategy = .convertToSnakeCase
    encoder.dateEncodingStrategy = .iso8601
    ContentConfiguration.global.use(encoder: encoder, for: .json)
}

/// SERVER
func server(_ app: Application) {
    let port = 8080
    app.http.server.configuration.port = port
    app.http.server.configuration.tcpNoDelay = true
    app.http.server.configuration.responseCompression = .enabled
}

/// SETUP MODULES
func modules(_ app: Application) throws {
    let modules: [ModuleInterface] = [
        ApiModule()
    ]
    for module in modules {
        try module.boot(app)
    }
}

/// INFO
func info(_ app: Application) {
    if app.environment == .development {
        app.logger.info("*** routes ***")
        for route in app.routes.all {
            app.logger.info(Logger.Message(stringLiteral: route.description))
        }
        app.logger.info("*** routes ***")
    }
    app.logger.info("[SERVER START TIME] \(Date())")
}
