import SwiftUI

struct EmptyStateView: View {
    var onReset: () -> Void
    var onSaveSearch: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(Color("favoriteRed"))
        
            Text("Ничего не нашли")
                .font(.exo(22))
                .foregroundColor(Color("textPrimary"))
            
            Text("Попробуйте смягчить фильтры или сохраните поиск — сообщим, когда появятся новые")
                .font(.onestMedium(14))
                .foregroundColor(Color("textSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            Button(action: onReset) {
                Text("Сбросить фильтры")
                    .font(.onestBold(16))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color("brandPrimary"))
                    .cornerRadius(14)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            
            Button(action: onSaveSearch) {
                HStack {
                    Image(systemName: "bell")
                    Text("Сохранить поиск")
                }
                .font(.onestBold(16))
                .foregroundColor(Color("textPrimary"))
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color("bgSurface"))
                .cornerRadius(14)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color("separator"), lineWidth: 1.5))
            }
            .padding(.horizontal, 20)
            
            Spacer()
        }
    }
}
