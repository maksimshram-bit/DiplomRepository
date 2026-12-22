import SwiftUI

struct ResetPasswordView: View {
    @StateObject private var viewModel = AuthViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var isSuccess = false
    
    var body: some View {
        ZStack {
            Color("bgPrimary").ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 20) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .padding(10).background(Color("bgInput")).clipShape(Circle()).foregroundColor(Color("textPrimary"))
                }
                
                Image(systemName: "lock.fill")
                    .font(.title).foregroundColor(Color("brandPrimary"))
                    .padding(16).background(Color("brandPrimary").opacity(0.1)).cornerRadius(20)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Сброс пароля").font(.exo(30)).foregroundColor(Color("textPrimary"))
                    Text("Укажите email — пришлём ссылку для создания нового пароля")
                        .font(.onestMedium(16)).foregroundColor(Color("textSecondary"))
                }
                
                DRTextField(text: $viewModel.email, placeholder: "Email", icon: "envelope", error: viewModel.emailError)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                
                Button {
                    viewModel.resetPassword { success in
                        if success { isSuccess = true }
                    }
                } label: {
                    if viewModel.isLoading { ProgressView().tint(.white) }
                    else { Text("Отправить ссылку").font(.onestBold(16)) }
                }
                .frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(Color("brandPrimary")).foregroundColor(.white).cornerRadius(14)
                
                if isSuccess {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark").foregroundColor(Color("stateSuccess"))
                        Text("Письмо отправлено на \(viewModel.email). Проверьте папку «Спам», если его нет во входящих.")
                            .font(.onestMedium(14)).foregroundColor(Color("stateSuccess"))
                    }
                    .padding()
                    .background(Color("stateSuccess").opacity(0.1))
                    .cornerRadius(14)
                }
                
                Spacer()
            }
            .padding(24)
        }
        .navigationBarHidden(true)
    }
}
