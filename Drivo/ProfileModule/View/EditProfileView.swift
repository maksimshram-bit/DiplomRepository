import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var name: String = ""
    @State private var phone: String = ""
    @State private var city: String = "Минск"
    @State private var showDeleteAlert = false
    
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        VStack(spacing: 8) {
                            ZStack {
                                if let image = selectedImage {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 100, height: 100)
                                        .clipShape(Circle())
                                } else if let avatar = viewModel.avatarImage {
                                    Image(uiImage: avatar)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 100, height: 100)
                                        .clipShape(Circle())
                                } else {
                                    Circle()
                                        .fill(Color("brandPrimary"))
                                        .frame(width: 100, height: 100)
                                        .overlay(Text(String(name.prefix(1)).uppercased()).font(.exo(40)).foregroundColor(.white))
                                }
                                
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(Color("brandPrimary"))
                                    .clipShape(Circle())
                                    .offset(x: 35, y: 35)
                            }
                            
                            PhotosPicker(selection: $selectedItem, matching: .images) {
                                Text("Изменить фото")
                                    .font(.onestMedium(14))
                                    .foregroundColor(Color("brandPrimary"))
                            }
                            .onChange(of: selectedItem) { newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                                       let uiImage = UIImage(data: data) {
                                        selectedImage = uiImage
                                    }
                                }
                            }
                        }
                        .padding(.top, 20)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            inputField(title: "Имя", text: $name)
                            inputField(title: "Телефон", text: $phone, keyboard: .phonePad)
                            inputField(title: "Email", text: .constant(viewModel.userEmail), disabled: true)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Город")
                                    .font(.onestMedium(12))
                                    .foregroundColor(Color("textSecondary"))
                                
                                Menu {
                                    ForEach(["Минск", "Гомель", "Брест", "Гродно", "Витебск", "Могилев"], id: \.self) { c in
                                        Button(c) { city = c }
                                    }
                                } label: {
                                    HStack {
                                        Text(city)
                                            .font(.onestMedium(16))
                                            .foregroundColor(Color("textPrimary"))
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(Color("textTertiary"))
                                    }
                                    .padding()
                                    .background(Color("bgSurface"))
                                    .cornerRadius(14)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Button {
                            showDeleteAlert = true
                            viewModel.deleteAccount { success in
                                if success {
                                    dismiss()
                                    NotificationCenter.default.post(name: NSNotification.Name("UserLoggedOut"), object: nil)
                                }
                            }
                        } label: {
                            HStack {
                                Image(systemName: "trash")
                                Text("Удалить аккаунт")
                            }
                            .font(.onestBold(16))
                            .foregroundColor(Color("stateError"))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color("stateError").opacity(0.1))
                            .cornerRadius(14)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                }
            }
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left").foregroundColor(Color("textPrimary"))
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") {
                        if let image = selectedImage {
                            viewModel.saveAvatar(image)
                        }
                        viewModel.saveProfile(name: name, phone: phone, city: city)
                        dismiss()
                    }
                    .foregroundColor(Color("brandPrimary"))
                }
            }
            .onAppear {
                name = viewModel.userName
                phone = viewModel.userPhone
                city = viewModel.userCity
            }
            .alert("Удалить аккаунт?", isPresented: $showDeleteAlert) {
                Button("Отмена", role: .cancel) {}
                Button("Удалить", role: .destructive) {
                }
            } message: {
                Text("Объявления снимутся с продажи, переписка и избранное удалятся. Это действие нельзя отменить.")
            }
        }
    }
    
    private func inputField(title: String, text: Binding<String>, keyboard: UIKeyboardType = .default, disabled: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.onestMedium(12))
                .foregroundColor(Color("textSecondary"))
            
            TextField("", text: text)
                .font(.onestMedium(16))
                .foregroundColor(Color("textPrimary"))
                .keyboardType(keyboard)
                .padding()
                .background(Color("bgSurface"))
                .cornerRadius(14)
                .disabled(disabled)
                .opacity(disabled ? 0.6 : 1)
        }
    }
}
