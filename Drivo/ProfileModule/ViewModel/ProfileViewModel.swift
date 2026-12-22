import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import Combine

class ProfileViewModel: ObservableObject {
    @Published var userName: String = ""
    @Published var userPhone: String = ""
    @Published var userEmail: String = ""
    @Published var userCity: String = "Минск"
    
    @Published var myAds: [Ad] = []
    @Published var isLoading = false
    @Published var showLogoutAlert = false
    
    @Published var avatarImage: UIImage?
    
    private let auth = AuthService.shared
    private let firestore = FirestoreService.shared
    private let db = Firestore.firestore()
    
    private var avatarKey: String {
        let uid = Auth.auth().currentUser?.uid ?? "guest"
        return "userAvatar_\(uid)"
    }
    
    init() {
        loadUserData()
        fetchMyAds()
    }
    
    func loadUserData() {
        self.userName = UserDefaults.standard.string(forKey: "userName") ?? "Пользователь"
        self.userEmail = UserDefaults.standard.string(forKey: "userEmail") ?? Auth.auth().currentUser?.email ?? ""
        if let data = UserDefaults.standard.data(forKey: avatarKey),
           let img = UIImage(data: data) {
            self.avatarImage = img
        } else {
            self.avatarImage = nil
        }
    
        guard let uid = Auth.auth().currentUser?.uid else { return }
        db.collection("users").document(uid).getDocument { [weak self] snapshot, _ in
            guard let data = snapshot?.data() else { return }
            DispatchQueue.main.async {
                self?.userName = data["name"] as? String ?? self?.userName ?? ""
                self?.userPhone = data["phone"] as? String ?? ""
                self?.userCity = data["city"] as? String ?? "Минск"
                
            }
        }
    }
    
    func fetchMyAds() {
        isLoading = true
        firestore.fetchMyAds { [weak self] ads in
            DispatchQueue.main.async {
                self?.myAds = ads
                self?.isLoading = false
            }
        }
    }
    
    func logout() {
        try? auth.logout()
        NotificationCenter.default.post(name: NSNotification.Name("UserLoggedOut"), object: nil)
    }
    
    func saveProfile(name: String, phone: String, city: String) {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        db.collection("users").document(uid).updateData([
            "name": name,
            "phone": phone,
            "city": city
        ]) { error in
            if let error = error { print("❌ Ошибка: \(error.localizedDescription)") }
            else { print("✅ Профиль обновлён") }
        }
        UserDefaults.standard.set(name, forKey: "userName")
        UserDefaults.standard.set(phone, forKey: "userPhone")
    }
    
    func saveAvatar(_ image: UIImage) {
        self.avatarImage = image
        if let data = image.jpegData(compressionQuality: 0.7) {
            UserDefaults.standard.set(data, forKey: avatarKey)
        }
    }
    
    func deleteAccount(completion: @escaping (Bool) -> Void) {
        AuthService.shared.deleteAccount { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.logout() 
                    completion(true)
                case .failure(let error):
                    print("❌ Ошибка удаления: \(error.localizedDescription)")
                    completion(false)
                }
            }
        }
    }
}
