import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseFirestore
import GoogleSignIn
import UIKit
import FirebaseCore

protocol AuthServiceable {
    var currentUserId: String? { get }
    func login(email: String, password: String, completion: @escaping (Result<Void, Error>) -> Void)
    func register(name: String, email: String, password: String, completion: @escaping (Result<Void, Error>) -> Void)
    func signInWithGoogle(presenting: UIViewController, completion: @escaping (Result<Void, Error>) -> Void)
    func sendPasswordReset(email: String, completion: @escaping (Result<Void, Error>) -> Void)
    func deleteAccount(completion: @escaping (Result<Void, Error>) -> Void)
    func logout() throws
}

class AuthService: AuthServiceable {
    static let shared = AuthService()
    private let db = Firestore.firestore()
    private var currentNonce: String?
    
    var currentUserId: String? { Auth.auth().currentUser?.uid }
    
    func login(email: String, password: String, completion: @escaping (Result<Void, Error>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { _, error in
            if let error = error { completion(.failure(error)) }
            else { completion(.success(())) }
        }
    }
    
    func register(name: String, email: String, password: String, completion: @escaping (Result<Void, Error>) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error { completion(.failure(error)); return }
            guard let uid = result?.user.uid else { return }
            
            let user = AppUser(id: uid, name: name, email: email)
            
            do {
                try self.db.collection("users").document(uid).setData(from: user) { error in
                    if let error = error { completion(.failure(error)) }
                    else {
                        UserDefaults.standard.set(name, forKey: "userName")
                        UserDefaults.standard.set(email, forKey: "userEmail")
                        completion(.success(()))
                    }
                }
            } catch {
                completion(.failure(error))
            }
        }
    }
    
    func signInWithGoogle(presenting: UIViewController, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        GIDSignIn.sharedInstance.signIn(withPresenting: presenting) { result, error in
            if let error = error { completion(.failure(error)); return }
            guard let user = result?.user, let idToken = user.idToken?.tokenString else { return }
            
            let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: user.accessToken.tokenString)
            Auth.auth().signIn(with: credential) { authResult, error in
                if let error = error { completion(.failure(error)); return }
                guard let uid = authResult?.user.uid else { return }
                
                let name = user.profile?.name ?? "Google User"
                let email = user.profile?.email ?? ""
                let appUser = AppUser(id: uid, name: name, email: email)
                try? self.db.collection("users").document(uid).setData(from: appUser, merge: true)
                
                UserDefaults.standard.set(name, forKey: "userName")
                UserDefaults.standard.set(email, forKey: "userEmail")
                completion(.success(()))
            }
        }
    }
    
    func sendPasswordReset(email: String, completion: @escaping (Result<Void, Error>) -> Void) {
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            if let error = error { completion(.failure(error)) }
            else { completion(.success(())) }
        }
    }
    
    func deleteAccount(completion: @escaping (Result<Void, Error>) -> Void) {
        guard let user = Auth.auth().currentUser else { return }
        
        db.collection("ads").whereField("userId", isEqualTo: user.uid).getDocuments { snapshot, error in
            let batch = self.db.batch()
            
            snapshot?.documents.forEach { batch.deleteDocument($0.reference) }
            
            batch.commit { _ in
                user.delete { error in
                    if let error = error { completion(.failure(error)) }
                    else { completion(.success(())) }
                }
            }
        }
    }
    
    func logout() throws {
        try Auth.auth().signOut()
        GIDSignIn.sharedInstance.signOut()
        UserDefaults.standard.removeObject(forKey: "userName")
        UserDefaults.standard.removeObject(forKey: "userEmail")
    }
}



