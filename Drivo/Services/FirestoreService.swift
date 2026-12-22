import Foundation
import FirebaseFirestore
import FirebaseFirestore
import FirebaseAuth

protocol FirestoreServiceable {
    func publishAd(ad: Ad, completion: @escaping (Error?) -> Void)
    func toggleFavorite(adId: String, isFavorite: Bool, completion: @escaping (Error?) -> Void)
    func fetchFavorites(completion: @escaping ([String]) -> Void)
    func fetchMyAds(completion: @escaping ([Ad]) -> Void)
    func deleteAd(adId: String, completion: @escaping (Error?) -> Void)
}

class FirestoreService: FirestoreServiceable {
    static let shared = FirestoreService()
    private let db = Firestore.firestore()
    
    func publishAd(ad: Ad, completion: @escaping (Error?) -> Void) {
        do {
            var newAd = ad
            newAd.status = "active"
            
            _ = try db.collection("ads").addDocument(from: newAd) { error in
                if let error = error {
                    print("❌ Ошибка публикации: \(error.localizedDescription)")
                } else {
                    print("✅ Объявление успешно опубликовано!")
                }
                completion(error)
            }
        } catch {
            print("❌ Ошибка кодирования модели: \(error.localizedDescription)")
            completion(error)
        }
    }
    
    func toggleFavorite(adId: String, isFavorite: Bool, completion: @escaping (Error?) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("⚠️ Не авторизован для избранного")
            return
        }
        
        let ref = db.collection("users").document(uid).collection("favorites").document(adId)
        
        if isFavorite {
            ref.setData(["addedAt": FieldValue.serverTimestamp()]) { error in
                completion(error)
            }
        } else {
            ref.delete { error in
                completion(error)
            }
        }
    }
    
    func fetchFavorites(completion: @escaping ([String]) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            completion([])
            return
        }
        
        db.collection("users").document(uid).collection("favorites").getDocuments { snapshot, error in
            if let error = error {
                print("❌ Ошибка получения избранного: \(error.localizedDescription)")
                completion([])
                return
            }
            let ids = snapshot?.documents.map { $0.documentID } ?? []
            print("📥 Загружено ID избранных: \(ids.count)")
            completion(ids)
        }
    }
    
    func fetchMyAds(completion: @escaping ([Ad]) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            print("⚠️ Не авторизован для моих объявлений")
            completion([])
            return
        }
        
        db.collection("ads")
            .whereField("userId", isEqualTo: uid)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("❌ Ошибка получения моих объявлений: \(error.localizedDescription)")
                    completion([])
                    return
                }
                
                guard let docs = snapshot?.documents else {
                    completion([])
                    return
                }
                
                let ads = docs.compactMap { doc -> Ad? in
                    do {
                        return try doc.data(as: Ad.self)
                    } catch {
                        print("❌ Ошибка парсинга моего объявления \(doc.documentID): \(error.localizedDescription)")
                        return nil
                    }
                }
                
                print("📥 Загружено моих объявлений: \(ads.count)")
                completion(ads)
            }
    }
    
    func deleteAd(adId: String, completion: @escaping (Error?) -> Void) {
        db.collection("ads").document(adId).delete { error in
            completion(error)
        }
    }
}
