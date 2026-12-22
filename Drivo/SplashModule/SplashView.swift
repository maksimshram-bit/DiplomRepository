import SwiftUI

struct SplashView: View {
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            Image("bgSplash")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                Spacer()
                
                Image("logoMarkWhite")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                
                Text("Drivo")
                    .font(.exo(40))
                    .foregroundColor(.white)
                
                Text("Автомобили с пробегом и новые\nпо всей Беларуси")
                    .font(.onestMedium(16))
                    .foregroundColor(.white.opacity(0.86))
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
                
                Spacer()
                
                Circle()
                    .trim(from: 0, to: 0.3)
                    .stroke(Color("bgSurface"), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: 20, height: 20) 
                    .rotationEffect(Angle(degrees: isAnimating ? 360 : 0))
                    .onAppear {
                        withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                            isAnimating = true
                        }
                    }
                
                Text("Загружаем курсы валют...")
                    .font(.onestMedium(13))
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.bottom, 80)
            }
        }
    }
}
