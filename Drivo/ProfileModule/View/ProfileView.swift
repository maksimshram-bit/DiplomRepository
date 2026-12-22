import SwiftUI
import FirebaseAuth

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showSettings = false
    @State private var showMyAds = false
    @State private var showEditProfile = false
    @State private var showFavorites = false
    @State private var showSavedSearches = false
    @State private var showAuth = false
    
    @State private var showFavoritesSheet = false
    @State private var showSearchesSheet = false
    
    private var isGuest: Bool {
        Auth.auth().currentUser == nil
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Text("Профиль")
                                .font(.exo(28))
                                .foregroundColor(Color("textPrimary"))
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        
                        if isGuest {
                            guestCard
                        } else {
                            userCard
                            menuSections
                            logoutButton
                        }
                    }
                    .padding(.bottom, 100)
                }
            }
            .onAppear {
                viewModel.loadUserData()
                viewModel.fetchMyAds()
            }
            .sheet(isPresented: $showEditProfile, onDismiss: { viewModel.loadUserData() }) {
                EditProfileView(viewModel: viewModel)
            }
            .sheet(isPresented: $showMyAds) {
                MyAdsView()
            }
            .sheet(isPresented: $showFavoritesSheet) {
                FavoritesView(
                    selectedTab: .constant(0),
                    initialSegment: 0,
                    onGoToSearch: {
                        showFavoritesSheet = false // закрываем шторку
                        NotificationCenter.default.post(name: NSNotification.Name("SwitchToSearchTab"), object: nil)
                    }
                )
            }
            .sheet(isPresented: $showSearchesSheet) {
                FavoritesView(selectedTab: .constant(0), initialSegment: 1)
            }
            .fullScreenCover(isPresented: $showAuth) {
                AuthView(
                    isLoggedIn: Binding(
                        get: { Auth.auth().currentUser != nil },
                        set: { success in
                            if success {
                                showAuth = false
                                viewModel.loadUserData()
                                viewModel.fetchMyAds()
                            }
                        }
                    ),
                    onContinueAsGuest: {
                        showAuth = false
                    }
                )
            }
        }
    }
    
    private var guestCard: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color("brandPrimary").opacity(0.1))
                    .frame(width: 72, height: 72)
                Image(systemName: "person")
                    .font(.system(size: 30))
                    .foregroundColor(Color("brandPrimary"))
            }
            
            Text("Войдите в Drivo")
                .font(.onestBold(20))
                .foregroundColor(Color("textPrimary"))
            
            Text("Чтобы подавать объявления, писать продавцам и получать уведомления о снижении цены")
                .font(.onestMedium(14))
                .foregroundColor(Color("textSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
            
            Button {
                showAuth = true
            } label: {
                Text("Войти или зарегистрироваться")
                    .font(.onestBold(16))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color("brandPrimary"))
                    .cornerRadius(14)
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 28)
        .background(Color("bgSurface"))
        .cornerRadius(20)
        .padding(.horizontal, 20)
    }
    
    private var userCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                if let avatar = viewModel.avatarImage {
                    Image(uiImage: avatar)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 64, height: 64)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color("brandPrimary"))
                        .frame(width: 64, height: 64)
                        .overlay(
                            Text(String(viewModel.userName.prefix(1)).uppercased())
                                .font(.exo(26))
                                .foregroundColor(.white)
                        )
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.userName)
                        .font(.onestBold(18))
                        .foregroundColor(Color("textPrimary"))
                    Text(viewModel.userPhone.isEmpty ? "+375 XX XXX-XX-XX" : viewModel.userPhone)
                        .font(.onestMedium(14))
                        .foregroundColor(Color("textSecondary"))
                    
                    if !viewModel.userPhone.isEmpty {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 10))
                            Text("Телефон подтверждён")
                                .font(.onestMedium(10))
                        }
                        .foregroundColor(Color("stateSuccess"))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color("stateSuccess").opacity(0.1))
                        .cornerRadius(6)
                    }
                }
                
                Spacer()
                
                Button { showEditProfile = true } label: {
                    Image(systemName: "chevron.right")
                        .foregroundColor(Color("textTertiary"))
                }
            }
            .padding(16)
        }
        .background(Color("bgSurface"))
        .cornerRadius(20)
        .padding(.horizontal, 20)
    }
    
    private var menuSections: some View {
        VStack(spacing: 12) {
            menuRow(icon: "car", title: "Мои объявления") {
                showMyAds = true
            }
            
            menuRow(icon: "magnifyingglass", title: "Сохранённые поиски") {
                showSearchesSheet = true
            }
            menuRow(icon: "heart", title: "Избранное") {
                showFavoritesSheet = true
            }
        }
        .padding(.horizontal, 20)
    }
    
    private var logoutButton: some View {
        Button {
            viewModel.showLogoutAlert = true
        } label: {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .foregroundColor(Color("stateError"))
                Text("Выйти")
                    .font(.onestBold(16))
                    .foregroundColor(Color("stateError"))
                Spacer()
            }
            .padding(16)
            .background(Color("bgSurface"))
            .cornerRadius(16)
        }
        .padding(.horizontal, 20)
        .alert("Выйти из аккаунта?", isPresented: $viewModel.showLogoutAlert) {
            Button("Отмена", role: .cancel) {}
            Button("Выйти", role: .destructive) {
                viewModel.logout()
            }
        } message: {
            Text("Черновик объявления сохранится на этом устройстве")
        }
    }
    
    private func menuRow(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(Color("brandPrimary"))
                    .frame(width: 40, height: 40)
                    .background(Color("brandPrimary").opacity(0.1))
                    .clipShape(Circle())
                
                Text(title)
                    .font(.onestSemibold(16))
                    .foregroundColor(Color("textPrimary"))
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(Color("textTertiary"))
            }
            .padding(12)
            .background(Color("bgSurface"))
            .cornerRadius(16)
        }
    }
}
