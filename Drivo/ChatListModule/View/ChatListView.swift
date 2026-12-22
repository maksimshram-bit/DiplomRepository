import SwiftUI

struct ChatListView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color("brandPrimary").opacity(0.1))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "xmark")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Color("brandPrimary"))
                    }
                    
                    Text("Раздел временно недоступен")
                        .font(.exo(22))
                        .foregroundColor(Color("textPrimary"))
                    
                    Text("Извините, этот экран сейчас не работает по техническим причинам. Мы уже исправляем ситуацию.")
                        .font(.onestMedium(14))
                        .foregroundColor(Color("textSecondary"))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.horizontal, 40)
                }
            }
            .navigationTitle("Сообщения")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
