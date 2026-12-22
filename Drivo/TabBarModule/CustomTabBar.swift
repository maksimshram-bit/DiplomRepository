import SwiftUI

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    var onPlusTap: () -> Void
    
    let tabs: [(icon: String, title: String)] = [
        ("magnifyingglass", "Поиск"),
        ("heart.fill", "Избранное"),
        ("plus", ""),
        ("bubble.left.and.bubble.right.fill", "Сообщения"),
        ("person.fill", "Профиль")
    ]
    
    var body: some View {
        ZStack {
            Color("bgSurface")
                .ignoresSafeArea(edges: .bottom)
            
            HStack(spacing: 0) {
                ForEach(0..<tabs.count, id: \.self) { index in
                    if index == 2 {
                        
                        Button {
                            selectedTab = 2
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(Color("brandPrimary"))
                                    .frame(width: 48, height: 48)
                                    .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
                                
                                Image(systemName: "plus")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .offset(y: -4)
                        }
                        .frame(maxWidth: .infinity)
                        
                    } else {
                        Button {
                            selectedTab = index
                        } label: {
                            VStack(spacing: 3) {
                                Image(systemName: tabs[index].icon)
                                    .font(.system(size: 20)) // Уменьшили с 20
                                    .foregroundColor(selectedTab == index ? Color("brandPrimary") : Color("textSecondary"))
                                
                                Text(tabs[index].title)
                                    .font(.onestMedium(9)) // Уменьшили с 10
                                    .foregroundColor(selectedTab == index ? Color("brandPrimary") : Color("textSecondary"))
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 6)
            .padding(.bottom, 2)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 35)
    }
}
