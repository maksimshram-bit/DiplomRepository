import Foundation

struct NBRBRate: Codable {
    let curAbbreviation: String
    let curOfficialRate: Double
    let curScale: Int
    
    enum CodingKeys: String, CodingKey {
        case curAbbreviation = "Cur_Abbreviation"
        case curOfficialRate = "Cur_OfficialRate"
        case curScale = "Cur_Scale"
    }
}

struct CurrencyRates {
    let usd: Double
    let eur: Double
    let rub: Double
    let dateString: String
}
