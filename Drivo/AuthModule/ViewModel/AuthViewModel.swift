import SwiftUI
import UIKit
import Combine
import FirebaseAuth

class AuthViewModel: ObservableObject {
    
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var name = ""
    @Published var agreeToTerms = false
    
    @Published var nameError: String?
    @Published var errorMessage: String?
    @Published var emailError: String?
    @Published var passwordError: String?
    @Published var confirmPasswordError: String?
    @Published var generalError: String?
    
    @Published var isLoading = false
    @Published var showResetSuccess = false
    
    var hasMinLength: Bool { password.count >= 8 }
    var hasNumber: Bool { password.contains(where: { $0.isNumber }) }
    var hasUppercase: Bool { password.contains(where: { $0.isUppercase }) }
    
    private let authService: AuthServiceable
    private let networkMonitor = NetworkMonitor()
    private var cancellables = Set<AnyCancellable>()
    
    init(authService: AuthServiceable = AuthService.shared) {
        self.authService = authService
        $email
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] value in
                self?.validateEmail(value)
            }
            .store(in: &cancellables)
        
        $password
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] value in
                self?.validatePassword(value)
            }
            .store(in: &cancellables)
    }
    
    func login(completion: @escaping (Bool) -> Void) {
        emailError = nil
        passwordError = nil
        errorMessage = nil
        
        var isValid = true
        
        if email.trimmingCharacters(in: .whitespaces).isEmpty {
            emailError = "Введите email"
            isValid = false
        } else if !validateEmail(email) {
            isValid = false
        }
        
        if password.isEmpty {
            passwordError = "Введите пароль"
            isValid = false
        } else if password.count < 8 {
            passwordError = "Пароль слишком короткий (минимум 8 символов)"
            isValid = false
        }
        
        guard isValid else { return }
        
        isLoading = true
        
        authService.login(email: email, password: password) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success:
                    completion(true)
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                    completion(false)
                }
            }
        }
    }
    
    func register(completion: @escaping (Bool) -> Void) {
        nameError = nil
            emailError = nil
            passwordError = nil
            confirmPasswordError = nil
            generalError = nil
            
            var isValid = true
            
            if name.trimmingCharacters(in: .whitespaces).isEmpty {
                nameError = "Введите имя"
                isValid = false
            }
            if email.trimmingCharacters(in: .whitespaces).isEmpty {
                emailError = "Введите email"
                isValid = false
            } else if !validateEmail(email) {
                isValid = false
            }
            if password.isEmpty {
                passwordError = "Введите пароль"
                isValid = false
            } else if password.count < 8 {
                passwordError = "Пароль слишком короткий (минимум 8 символов)"
                isValid = false
            }
            if confirmPassword.isEmpty {
                confirmPasswordError = "Повторите пароль"
                isValid = false
            } else if password != confirmPassword {
                confirmPasswordError = "Пароли не совпадают"
                isValid = false
            }
            if !agreeToTerms {
                generalError = "Необходимо принять условия"
                isValid = false
            }
            
            guard isValid else { return }
            
            isLoading = true
            authService.register(name: name, email: email, password: password) { [weak self] result in
               DispatchQueue.main.async {
                   self?.isLoading = false
                   switch result {
                   case .success:
                       completion(true)
                   case .failure(let error):
                       self?.errorMessage = error.localizedDescription
                       completion(false)
                   }
               }
           }
       }
    
    func signInWithGoogle(presenting: UIViewController, completion: @escaping (Bool) -> Void) {
        isLoading = true
        authService.signInWithGoogle(presenting: presenting) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success: completion(true)
                case .failure(let error):
                    self?.errorMessage = error.localizedDescription
                    completion(false)
                }
            }
        }
    }
    
    func resetPassword(completion: @escaping (Bool) -> Void) {
        guard validateEmail(email) else { return }
        isLoading = true
        authService.sendPasswordReset(email: email) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                if case .success = result { completion(true) }
                else { self?.generalError = "Ошибка отправки. Проверьте email."; completion(false) }
            }
        }
    }
    
    @discardableResult
    private func validateEmail(_ value: String) -> Bool {
        if value.isEmpty {
            emailError = nil
            return false
        }
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{3,64}"
        let pred = NSPredicate(format: "SELF MATCHES %@", regex)
        if !pred.evaluate(with: value) {
            emailError = "Неверный формат email"
            return false
        } else {
            emailError = nil
            return true
        }
    }
    
    private func validatePassword(_ value: String) {
        if value.isEmpty {
            passwordError = nil
            return
        }
        if value.count < 8 {
            passwordError = "Пароль слишком короткий (минимум 8+ символов)"
        } else {
            passwordError = nil
        }
    }
    
    private func validateRegistration() -> Bool {
        var isValid = validateEmail(email)
        
        if password.isEmpty {
            passwordError = "Введите пароль"
            isValid = false
        } else if !hasMinLength || !hasNumber || !hasUppercase {
            passwordError = "Пароль слишком слабый"
            isValid = false
        } else {
            passwordError = nil
        }
        
        if confirmPassword.isEmpty {
            confirmPasswordError = "Повторите пароль"
            isValid = false
        } else if password != confirmPassword {
            confirmPasswordError = "Пароли не совпадают"
            isValid = false
        } else {
            confirmPasswordError = nil
        }
        
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            nameError = "Введите имя"
            isValid = false
        } else {
            nameError = nil
        }
        
        if !agreeToTerms {
            generalError = "Необходимо принять условия"
            isValid = false
        }
        
        return isValid
    }
    
    private func handleAuthError(_ error: Error) {
        let nsError = error as NSError
        if let errorCode = AuthErrorCode(rawValue: nsError.code) {
            switch errorCode {
            case .userNotFound: generalError = "Пользователь не найден"
            case .wrongPassword: generalError = "Неверный пароль"
            case .emailAlreadyInUse: generalError = "Этот email уже зарегистрирован"
            case .weakPassword: generalError = "Слишком слабый пароль"
            case .networkError: generalError = "Ошибка сети. Проверьте подключение"
            default: generalError = error.localizedDescription
            }
        } else {
            generalError = error.localizedDescription
        }
    }
}
