import SwiftUI

struct NotificationsView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color("bgPrimary").ignoresSafeArea()
                
                VStack(spacing: 16) {
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .fill(Color("brandPrimary").opacity(0.1))
                            .frame(width: 110, height: 110)
                        
                        Image(systemName: "bell.slash")
                            .font(.system(size: 44, weight: .semibold))
                            .foregroundColor(Color("brandPrimary"))
                    }
                    
                    Text("Уведомлений пока нет")
                        .font(.exo(22))
                        .foregroundColor(Color("textPrimary"))
                    
                    Text("Здесь будут появляться сообщения о новых объявлениях по сохранённым поискам, снижении цены и статусе модерации.")
                        .font(.onestMedium(14))
                        .foregroundColor(Color("textSecondary"))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.horizontal, 40)
                    
                    Spacer()
                }
            }
            .navigationTitle("Уведомления")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Закрыть") { dismiss() }
                        .foregroundColor(Color("brandPrimary"))
                }
            }
        }
    }
}
