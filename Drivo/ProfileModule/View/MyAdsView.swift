import SwiftUI

struct MyAdsView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                if viewModel.myAds.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "car")
                            .font(.system(size: 50))
                            .foregroundColor(Color("textTertiary"))
                        Text("У вас нет объявлений")
                            .font(.exo(20))
                            .foregroundColor(Color("textPrimary"))
                        Text("Подайте первое объявление — его увидят тысячи покупателей")
                            .font(.onestMedium(14))
                            .foregroundColor(Color("textSecondary"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(viewModel.myAds) { ad in
                                NavigationLink(destination: AdDetailView(ad: ad, onDismiss: {})) {
                                    HStack(spacing: 12) {
                                        if let imageUrl = ad.imageURLs?.first, let url = URL(string: imageUrl) {
                                            AsyncImage(url: url) { image in
                                                image.resizable().scaledToFill()
                                            } placeholder: {
                                                Color("bgInput")
                                            }
                                            .frame(width: 100, height: 80)
                                            .cornerRadius(12)
                                            .clipped()
                                        } else {
                                            Color("bgInput").frame(width: 100, height: 80).cornerRadius(12)
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(ad.title ?? "\(ad.brand ?? "") \(ad.model ?? "")")
                                                .font(.onestSemibold(15))
                                                .foregroundColor(Color("textPrimary"))
                                                .lineLimit(1)
                                            
                                            Text("\(Int(ad.price)) $")
                                                .font(.exo(18))
                                                .foregroundColor(Color("textPrimary"))
                                            
                                            HStack(spacing: 4) {
                                                Image(systemName: "checkmark")
                                                    .font(.system(size: 10))
                                                Text(ad.status == "active" ? "Опубликовано" : "На проверке")
                                                    .font(.onestMedium(10))
                                            }
                                            .foregroundColor(ad.status == "active" ? Color("stateSuccess") : .orange)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 3)
                                            .background((ad.status == "active" ? Color("stateSuccess") : .orange).opacity(0.1))
                                            .cornerRadius(6)
                                        }
                                        Spacer()
                                    }
                                    .padding(12)
                                    .background(Color("bgSurface"))
                                    .cornerRadius(16)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .navigationTitle("Мои объявления")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left").foregroundColor(Color("textPrimary"))
                    }
                }
            }
            .onAppear {
                viewModel.fetchMyAds()
            }
        }
    }
}
