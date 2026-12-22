import SwiftUI

struct AuthView: View {
    @StateObject private var viewModel = AuthViewModel()
    @Environment(\.dismiss) var dismiss
    @Binding var isLoggedIn: Bool
    var onContinueAsGuest: () -> Void
    
    @State private var showRegister = false
    @State private var showReset = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        Image("logoMark")
                            .resizable().frame(width: 48, height: 48)
                            .padding(.top, 20)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Вход")
                                .font(.exo(30)).foregroundColor(Color("textPrimary"))
                            Text("Сохраняйте избранное, пишите продавцам и подавайте объявления")
                                .font(.onestMedium(16)).foregroundColor(Color("textSecondary"))
                        }
                        
                        VStack(alignment: .leading, spacing: 14) {
                            DRTextField(text: $viewModel.email, placeholder: "Email", icon: "envelope", error: viewModel.emailError)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                            
                            DRTextField(text: $viewModel.password, placeholder: "Пароль", icon: "lock", isSecure: true, error: viewModel.passwordError)
                            
                            HStack {
                                Spacer()
                                Button("Забыли пароль?") { showReset = true }
                                    .font(.onestSemibold(13)).foregroundColor(Color("brandPrimary"))
                            }
                        }
                        
                        if let error = viewModel.generalError {
                            Text(error).foregroundColor(Color("stateError")).font(.onestMedium(12))
                        }
                        
                        Button {
                            viewModel.login { success in
                                if success { isLoggedIn = true }
                            }
                        } label: {
                            if viewModel.isLoading { ProgressView().tint(.white) }
                            else { Text("Войти").font(.onestBold(16)) }
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(Color("brandPrimary")).foregroundColor(.white)
                        .cornerRadius(14)
                        .contentShape(Rectangle())
                        
                        HStack {
                            Rectangle().fill(Color("textTertiary").opacity(0.2)).frame(height: 1)
                            Text("или").font(.onestMedium(12)).foregroundColor(Color("textTertiary")).padding(.horizontal, 8)
                            Rectangle().fill(Color("textTertiary").opacity(0.2)).frame(height: 1)
                        }
                        
                        Button {
                            guard let vc = UIApplication.shared.windows.first?.rootViewController else { return }
                            viewModel.signInWithGoogle(presenting: vc) { success in
                                if success { isLoggedIn = true; dismiss() }
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Image("iconGoogle")
                                    .resizable().scaledToFit().frame(width: 20, height: 20)
                                Text("Войти с Google").font(.onestBold(16))
                            }
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(Color("bgSurface")).foregroundColor(Color("textPrimary"))
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color("textTertiary").opacity(0.2), lineWidth: 1.5))
                        }
                        
                        Spacer()
                        
                        Button("Продолжить без входа") {
                            onContinueAsGuest()
                        }
                        .font(.onestBold(16)).foregroundColor(Color("brandPrimary"))
                        .frame(maxWidth: .infinity)
                        
                        HStack {
                            Spacer()
                            Text("Нет аккаунта?").font(.onestMedium(14)).foregroundColor(Color("textSecondary"))
                            Button("Зарегистрироваться") { showRegister = true }
                                .font(.onestSemibold(14)).foregroundColor(Color("brandPrimary"))
                            Spacer()
                        }
                        .padding(.bottom, 20)
                    }
                    .padding(.horizontal, 24)
                }
            }
            .navigationDestination(isPresented: $showRegister) {
                RegisterView(onSuccess: { isLoggedIn = true })
            }
            .navigationDestination(isPresented: $showReset) {
                ResetPasswordView()
            }
        }
    }
}

import SwiftUI

struct DRTextField: View {
    @Binding var text: String
    var placeholder: String
    var icon: String
    var isSecure: Bool = false
    var error: String?
    var isValid: Bool = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: icon).foregroundColor(Color("textSecondary"))
                if isSecure {
                    SecureField(placeholder, text: $text)
                        .font(.onestMedium(16))
                        .foregroundColor(Color("textPrimary"))
                } else {
                    TextField(placeholder, text: $text)
                        .font(.onestMedium(16))
                        .foregroundColor(Color("textPrimary"))
                }
            }
            .padding()
            .background(Color("bgSurface"))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: 1.5)
            )
            
            if let error = error {
                Text(error).foregroundColor(Color("stateError")).font(.onestMedium(12))
            }
        }
    }
    
    private var borderColor: Color {
        if error != nil {
            return Color("stateError")
        }
        if !isValid {
            return Color("stateError")
        }
        if text.isEmpty {
            return Color("brandPrimary").opacity(0.3)
        }
        return Color("stateSuccess")
    }
}


