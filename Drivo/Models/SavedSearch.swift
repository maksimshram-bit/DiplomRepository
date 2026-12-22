import Foundation
import FirebaseFirestore

struct SavedSearch: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var query: String
    var notify: Bool = true
    var createdAt: Date = Date()
}
