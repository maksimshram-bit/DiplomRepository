import SwiftUI

struct OnboardingView: View {
    var onFinish: () -> Void
    @State private var currentPage = 0
    
    let onboardingImages = ["onboardingSearch", "onboardingCheck", "onboardingSell"]
    let titles = ["Найдите своё\nавто", "Покупайте\nуверенно", "Продайте\nза 5 минут"]
    let subtitles = [
        "Более 40 000 объявлений по всей Беларуси. Фильтры по марке, цене, пробегу и кузову.",
        "Проверенный VIN, оценка цены относительно рынка и история изменения цены.",
        "Сфотографируйте машину и укажите цену — объявление увидят тысячи покупателей."
    ]
    
    var body: some View {
        VStack {
            HStack {
                Image("logoWordmark")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 20)
                Spacer()
                Button("Пропустить") { onFinish() }
                    .font(.onestMedium(14))
                    .foregroundColor(Color("brandPrimary"))
            }
            .padding()
            
            TabView(selection: $currentPage) {
                ForEach(0..<3) { index in
                    VStack(alignment: .leading, spacing: 20) {
                        Spacer()
                        
                        Image(onboardingImages[index])
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .frame(height: 280)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text(titles[index])
                                .font(.exo(34))
                                .foregroundColor(Color("textPrimary"))
                                .lineSpacing(4)
                            
                            Text(subtitles[index])
                                .font(.onestMedium(16))
                                .foregroundColor(Color("textSecondary"))
                                .lineSpacing(3)
                        }
                        .padding(.horizontal, 24)
                        
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            HStack {
                HStack(spacing: 6) {
                    ForEach(0..<3) { i in
                        Capsule()
                            .fill(currentPage == i ? Color("brandPrimary") : Color("textTertiary").opacity(0.4))
                            .frame(width: currentPage == i ? 24 : 8, height: 8)
                    }
                }
                Spacer()
                Button {
                    if currentPage < 2 { withAnimation { currentPage += 1 } }
                    else { onFinish() }
                } label: {
                    HStack {
                        Text(currentPage < 2 ? "Далее" : "Начать").font(.onestBold(16))
                        Image(systemName: "chevron.right")
                    }
                    .padding(.horizontal, 24).padding(.vertical, 14)
                    .background(Color("brandPrimary")).foregroundColor(.white).cornerRadius(14)
                }
            }
            .padding(24)
        }
        .background(Color("bgPrimary").ignoresSafeArea())
    }
}
