import SwiftUI

struct RegisterView: View {
    var onSuccess: () -> Void
    @StateObject private var viewModel = AuthViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color("bgPrimary").ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .padding(10).background(Color("bgInput")).clipShape(Circle()).foregroundColor(Color("textPrimary"))
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Регистрация").font(.exo(30)).foregroundColor(Color("textPrimary"))
                        Text("Займёт меньше минуты").font(.onestMedium(16)).foregroundColor(Color("textSecondary"))
                    }
                    
                    DRTextField(text: $viewModel.name, placeholder: "Имя", icon: "person", error: viewModel.nameError)
                    DRTextField(text: $viewModel.email, placeholder: "Email", icon: "envelope", error: viewModel.emailError)
                        .keyboardType(.emailAddress)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        DRTextField(text: $viewModel.password, placeholder: "Пароль", icon: "lock", isSecure: true, error: viewModel.passwordError)
                        
                        HStack(spacing: 12) {
                            ValidationIndicator(title: "8+ символов", isValid: viewModel.hasMinLength)
                            ValidationIndicator(title: "цифра", isValid: viewModel.hasNumber)
                            ValidationIndicator(title: "заглавная", isValid: viewModel.hasUppercase)
                        }
                    }
                    
                    DRTextField(text: $viewModel.confirmPassword, placeholder: "Повторите пароль", icon: "lock", isSecure: true, error: viewModel.confirmPasswordError)
                    
                    Button {
                        viewModel.agreeToTerms.toggle()
                    } label: {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: viewModel.agreeToTerms ? "checkmark.square.fill" : "square")
                                .foregroundColor(viewModel.agreeToTerms ? Color("brandPrimary") : Color("textSecondary"))
                                .font(.title3)
                            
                            Text("Принимаю условия и политику")
                                .font(.onestMedium(14)).foregroundColor(Color("textPrimary"))
                        }
                    }
                    
                    if let error = viewModel.generalError {
                        Text(error).foregroundColor(Color("stateError")).font(.onestMedium(12))
                    }
                    
                    Button {
                        viewModel.register { success in
                            if success { onSuccess() }
                        }
                    } label: {
                        if viewModel.isLoading { ProgressView().tint(.white) }
                        else { Text("Зарегистрироваться").font(.onestBold(16)) }
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(Color("brandPrimary")).foregroundColor(.white).cornerRadius(14)
                    
                    HStack {
                        Spacer()
                        Text("Уже есть аккаунт?").font(.onestMedium(14)).foregroundColor(Color("textSecondary"))
                        Button("Войти") { dismiss() }
                            .font(.onestSemibold(14)).foregroundColor(Color("brandPrimary"))
                        Spacer()
                    }.padding(.top, 10)
                }
                .padding(24)
            }
        }
        .navigationBarHidden(true)
    }
}

struct ValidationIndicator: View {
    let title: String
    let isValid: Bool
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: isValid ? "checkmark" : "xmark")
            Text(title)
        }
        .font(.onestMedium(12))
        .foregroundColor(isValid ? Color("stateSuccess") : Color("textTertiary"))
    }
}
