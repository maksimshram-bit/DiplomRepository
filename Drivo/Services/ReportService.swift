
import Foundation
import FirebaseFirestore
import FirebaseAuth

class ReportService {
    static let shared = ReportService()
    private let db = Firestore.firestore()
    
    func submitReport(adId: String, reason: String, comment: String, completion: @escaping (Error?) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            completion(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Пользователь не авторизован"]))
            return
        }
        
        let data: [String: Any] = [
            "adId": adId,
            "reporterId": uid,
            "reason": reason,
            "comment": comment,
            "createdAt": FieldValue.serverTimestamp()
        ]
        
        db.collection("reports").addDocument(data: data) { error in
            completion(error)
        }
    }
}
