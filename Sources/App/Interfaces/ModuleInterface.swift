import Vapor

protocol ModuleInterface {
    static var identifier: String { get }
    func boot(_ app: Application) throws
}

extension ModuleInterface {
    static var identifier: String {
        String(describing: self).dropLast(6).lowercased()
    }
    func boot(_ app: Application) throws {}
}
