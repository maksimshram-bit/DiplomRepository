import Foundation

struct PostAdDraft {
    var category: String = ""
    var brand: String = ""
    var model: String = ""
    var year: String = ""
    var generation: String = ""
    var modification: String = ""
    
    var mileageKm: String = ""
    var bodyType: String = ""
    var engineType: String = ""
    var engineVolume: String = ""
    var powerHp: String = ""
    var transmission: String = ""
    var drive: String = ""
    var color: String = ""
    var vin: String = ""
    
    var photos: [String] = []
    
    var price: String = ""
    var currency: String = "USD"
    var negotiable: Bool = false
    var exchange: Bool = false
    var credit: Bool = false
    var description: String = ""
    var city: String = "Минск"
    var sellerName: String = ""
    var phone: String = ""
    var hidePhone: Bool = false
}
