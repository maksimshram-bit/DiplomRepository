import Foundation
import FirebaseFirestore

struct Ad: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    
    var title: String?
    var titleLowercase: String?
    var description: String?
    var price: Double
    
    var category: String?
    var brand: String?
    var model: String?
    var generation: String?
    var year: Int?
    
    var mileageKm: Int?
    var bodyType: String?
    var engineType: String?
    var engineVolume: Double?
    var powerHp: Int?
    var transmission: String?
    var drive: String?
    var color: String?
    var condition: String?
    
    var vin: String?
    var vinChecked: Bool?
    var city: String?
    var phone: String?
    
    @ServerTimestamp var createdAt: Date?
    var imageURLs: [String]?
    var status: String?
    var userId: String?
    var searchKeywords: String?
}
