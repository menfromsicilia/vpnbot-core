import Vapor

struct ApiRouter: RouteCollection {
    func boot(routes: RoutesBuilder) throws {
        let controller = ApiController()
        let route = routes.grouped("api")
        // Проверка работоспособности сервиса
        route.on(.GET, "health", use: controller.health)
        // Debug эндпоинт для диагностики
        route.on(.GET, "debug", use: controller.debug)

        let secured = route.grouped(APIKeyCheck())
        
        // MARK: - Nodes
        
        // Создание конфига для ноды Vless
        secured.on(.POST, "create", use: controller.nodeCreateUserVless)
        // Удалить пользователя на ноде
        secured.on(.DELETE, "deleteUser", use: controller.nodeDeleteUser)
        // Получить активных пользователей с ноды
        secured.on(.POST, "getUsers", use: controller.nodeGetUsers)
        // Получить конфиги ноды
        secured.on(.POST, "getInbounds", use: controller.nodeGetInbounds)
        
        // MARK: - Servers
        
        let servers = secured.grouped("servers")
        // Установка серверов в БД
        servers.on(.POST, use: controller.postServers)
        // Список серверов для подключения
        servers.on(.GET, use: controller.getServers)
        // Изменение серверов в БД
        servers.on(.PUT, use: controller.putServers)
        // Удаление серверов из БД
        servers.on(.DELETE, use: controller.deleteServers)
    }
}
