

import SwiftUI
import Kingfisher

struct PreviewAdView: View {
    @ObservedObject var viewModel: PostAdViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var currentImageIndex = 0
    @State private var showGallery = false
    
    var draft: PostAdDraft { viewModel.draft }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Color("textPrimary"))
                                .frame(width: 36, height: 36)
                                .background(Color("bgInput"))
                                .clipShape(Circle())
                        }
                        Spacer()
                        Text("Предпросмотр")
                            .font(.exo(20))
                            .foregroundColor(Color("textPrimary"))
                        Spacer()
                        Color.clear.frame(width: 36, height: 36)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 12)
                    
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 16) {
                            
                            HStack(spacing: 8) {
                                Image(systemName: "eye")
                                    .foregroundColor(Color("brandPrimary"))
                                Text("Так объявление увидят покупатели в поиске")
                                    .font(.onestMedium(13))
                                    .foregroundColor(Color("brandPrimary"))
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color("brandPrimary").opacity(0.1))
                            .cornerRadius(12)
                            .padding(.horizontal, 16)
                            
                            previewCard
                                .padding(.horizontal, 16)
                            
                            Text("Проверьте перед публикацией")
                                .font(.exo(18))
                                .foregroundColor(Color("textPrimary"))
                                .padding(.horizontal, 16)
                                .padding(.top, 8)
                            
                            VStack(spacing: 0) {
                                checklistRow(
                                    icon: "photo",
                                    title: draft.photos.isEmpty ? "Нет фото" : "\(draft.photos.count) фото",
                                    subtitle: draft.photos.isEmpty ? "Можно опубликовать без фото" : "Обложка — вид спереди"
                                )
                                Divider().padding(.leading, 56)
                                
                                checklistRow(
                                    icon: "doc.text",
                                    title: "Характеристики заполнены",
                                    subtitle: characteristicsCountText
                                )
                                Divider().padding(.leading, 56)
                                
                                checklistRow(
                                    icon: "checkmark.shield",
                                    title: draft.vin.isEmpty ? "VIN не указан" : "VIN указан",
                                    subtitle: draft.vin.isEmpty ? "Можно добавить позже" : "Покажем бейдж «VIN проверен» после"
                                )
                            }
                            .background(Color("bgSurface"))
                            .cornerRadius(16)
                            .padding(.horizontal, 16)
                            
                            Spacer().frame(height: 100)
                        }
                        .padding(.top, 8)
                    }
                    
                    VStack(spacing: 10) {
                        Button {
                            viewModel.publish()
                        } label: {
                            if viewModel.isPublishing {
                                ProgressView().tint(.white)
                            } else {
                                Text("Опубликовать")
                                    .font(.onestBold(16))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color("brandPrimary"))
                                    .cornerRadius(14)
                            }
                        }
                        .disabled(viewModel.isPublishing)
                        
                        Button {
                            viewModel.showPreview = false
                        } label: {
                            Text("Редактировать")
                                .font(.onestBold(16))
                                .foregroundColor(Color("brandPrimary"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
                }
            }
            .navigationBarHidden(true)
            .fullScreenCover(isPresented: $viewModel.showModerationSuccess) {
                ModerationSuccessView(
                    viewModel: viewModel,
                    onGoToMyAds: {
                        viewModel.showModerationSuccess = false
                        viewModel.showPreview = false
                        viewModel.clearDraft()
                        NotificationCenter.default.post(name: NSNotification.Name("GoToProfile"), object: nil)
                    },
                    onGoHome: {
                        viewModel.showModerationSuccess = false
                        viewModel.showPreview = false
                        viewModel.clearDraft()
                        NotificationCenter.default.post(name: NSNotification.Name("GoToFeed"), object: nil)
                    }
                )
            }
        }
    }
    
    private var previewCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottomTrailing) {
                if !draft.photos.isEmpty {
                    TabView(selection: $currentImageIndex) {
                        ForEach(Array(draft.photos.enumerated()), id: \.offset) { index, urlStr in
                            KFImage(URL(string: urlStr))
                                .placeholder { Color("bgInput") }
                                .resizable()
                                .scaledToFill()
                                .frame(height: 200)
                                .clipped()
                                .tag(index)
                                .onTapGesture {
                                    showGallery = true
                                }
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .frame(height: 200)
                    .cornerRadius(16)
                    .overlay(
                        HStack(spacing: 5) {
                            ForEach(0..<draft.photos.count, id: \.self) { index in
                                Circle()
                                    .fill(currentImageIndex == index ? Color.white : Color.white.opacity(0.5))
                                    .frame(width: 6, height: 6)
                            }
                        }
                        .padding(.bottom, 10),
                        alignment: .bottom
                    )
                    .overlay(
                        HStack(spacing: 4) {
                            Image(systemName: "photo")
                            Text("\(draft.photos.count)")
                        }
                        .font(.onestMedium(11))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.6))
                        .cornerRadius(8)
                        .padding(8),
                        alignment: .bottomTrailing
                    )
                } else {
                    Color("bgInput")
                        .frame(height: 200)
                        .cornerRadius(16)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundColor(Color("textTertiary"))
                        )
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("\(formattedPrice(draft.price)) \(draft.currency == "BYN" ? "р." : "$")")
                        .font(.exo(22))
                        .foregroundColor(Color("textPrimary"))
                    Spacer()
                    if let converted = convertedPriceString {
                        Text(converted)
                            .font(.onestMedium(13))
                            .foregroundColor(Color("textTertiary"))
                    }
                }
                
                Text("\(draft.brand) \(draft.model), \(draft.year)")
                    .font(.onestBold(16))
                    .foregroundColor(Color("textPrimary"))
                
                Text("\(draft.engineVolume) \(draft.engineType) · \(draft.transmission) · \(draft.mileageKm) км · \(draft.bodyType)")
                    .font(.onestMedium(13))
                    .foregroundColor(Color("textSecondary"))
                    .lineLimit(1)
                
                HStack(spacing: 4) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 11))
                    Text("\(draft.city) · только что")
                        .font(.onestMedium(11))
                }
                .foregroundColor(Color("textTertiary"))
            }
            .padding(12)
        }
        .background(Color("bgSurface"))
        .cornerRadius(18)
        .fullScreenCover(isPresented: $showGallery) {
            FullScreenGalleryView(images: draft.photos, initialIndex: currentImageIndex)
        }
    }
    
    private func checklistRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(Color("stateSuccess"))
                .frame(width: 32, height: 32)
                .background(Color("stateSuccess").opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.onestSemibold(14))
                    .foregroundColor(Color("textPrimary"))
                Text(subtitle)
                    .font(.onestMedium(12))
                    .foregroundColor(Color("textSecondary"))
            }
            Spacer()
        }
        .padding(12)
    }
    
    private var characteristicsCountText: String {
        var count = 0
        if !draft.mileageKm.isEmpty { count += 1 }
        if !draft.bodyType.isEmpty { count += 1 }
        if !draft.engineType.isEmpty { count += 1 }
        if !draft.engineVolume.isEmpty { count += 1 }
        if !draft.transmission.isEmpty { count += 1 }
        if !draft.drive.isEmpty { count += 1 }
        if !draft.color.isEmpty { count += 1 }
        return "\(count) из 7 полей"
    }
    
    private func formattedPrice(_ price: String) -> String {
        let clean = price.replacingOccurrences(of: " ", with: "")
        if let num = Int(clean) {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.groupingSeparator = " "
            return formatter.string(from: NSNumber(value: num)) ?? price
        }
        return price
    }
    
    private var convertedPriceString: String? {
        let clean = draft.price.replacingOccurrences(of: " ", with: "")
        guard let num = Double(clean) else { return nil }
        let rate = 3.25
        if draft.currency == "USD" {
            return "≈ \(Int(num * rate)) р."
        } else {
            return "≈ \(Int(num / rate)) $"
        }
    }
}
