import Vapor

struct ServerDTO: Content {
    let id: String?
    let countryCode: String
    let cityName: String
    let extName: String?
    
    let endpoint: String
    let active: Bool
}
