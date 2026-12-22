import SwiftUI

struct SkeletonCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("skeleton"))
                .frame(height: 200)
            
            RoundedRectangle(cornerRadius: 4).fill(Color("skeleton")).frame(width: 100, height: 24)
            RoundedRectangle(cornerRadius: 4).fill(Color("skeleton")).frame(width: 200, height: 16)
            RoundedRectangle(cornerRadius: 4).fill(Color("skeleton")).frame(width: 150, height: 16)
        }
        .padding()
        .background(Color("bgSurface"))
        .cornerRadius(20)
    }
}
