import SwiftUI
import Kingfisher

struct ModerationSuccessView: View {
    @ObservedObject var viewModel: PostAdViewModel
    var onGoToMyAds: () -> Void
    var onGoHome: () -> Void
    
    var draft: PostAdDraft { viewModel.draft }
    
    var body: some View {
        ZStack {
            Color("bgPrimary").ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer().frame(height: 60)
                
                ZStack {
                    Circle()
                        .fill(Color("stateSuccess").opacity(0.12))
                        .frame(width: 120, height: 120)
                    
                    Circle()
                        .fill(Color("stateSuccess"))
                        .frame(width: 72, height: 72)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.bottom, 24)
                
                Text("Отправлено\nна модерацию")
                    .font(.exo(30))
                    .foregroundColor(Color("textPrimary"))
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.bottom, 12)
                
                Text("Обычно проверка занимает до часа.\nПришлём уведомление, когда\nобъявление появится в поиске")
                    .font(.onestMedium(15))
                    .foregroundColor(Color("textSecondary"))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.bottom, 30)
                
                HStack(spacing: 12) {
                    if let firstImage = draft.photos.first, let url = URL(string: firstImage) {
                        KFImage(url)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 60)
                            .cornerRadius(10)
                            .clipped()
                    } else {
                        Color("bgInput")
                            .frame(width: 80, height: 60)
                            .cornerRadius(10)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(draft.brand) \(draft.model), \(draft.year)")
                            .font(.onestSemibold(15))
                            .foregroundColor(Color("textPrimary"))
                            .lineLimit(1)
                        
                        Text("\(formattedPrice(draft.price)) \(draft.currency == "BYN" ? "р." : "$")")
                            .font(.exo(18))
                            .foregroundColor(Color("textPrimary"))
                        
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 10))
                            Text("На модерации")
                                .font(.onestSemibold(11))
                        }
                        .foregroundColor(Color("stateWarning"))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color("stateWarningSoft"))
                        .cornerRadius(6)
                    }
                    Spacer()
                }
                .padding(12)
                .background(Color("bgSurface"))
                .cornerRadius(18)
                .padding(.horizontal, 20)
                
                Spacer()
                
                VStack(spacing: 10) {
                    Button {
                        onGoToMyAds()
                    } label: {
                        Text("Мои объявления")
                            .font(.onestBold(16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color("brandPrimary"))
                            .cornerRadius(14)
                    }
                    
                    Button {
                        onGoHome()
                    } label: {
                        Text("На главную")
                            .font(.onestBold(16))
                            .foregroundColor(Color("textPrimary"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color("bgSurface"))
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color("separator"), lineWidth: 1))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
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
}
