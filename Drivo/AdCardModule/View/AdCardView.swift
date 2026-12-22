
//MARK: Карточка объявлений (лента)

import SwiftUI
import Kingfisher

struct AdCardView: View {
    let ad: Ad
    var isFavorite: Bool = false
    var onFavoriteTap: (() -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            ZStack(alignment: .topLeading) {
                if let imageUrl = ad.imageURLs?.first, let url = URL(string: imageUrl) {
                    KFImage(url)
                        .placeholder { Color("bgInput") }
                        .resizable()
                        .scaledToFill()
                        .frame(height: 160)
                        .clipped()
                } else {
                    Color("bgInput").frame(height: 160)
                }
                
                HStack(spacing: 4) {
                    if ad.vinChecked == true {
                        Text("VIN ✓").font(.onestBold(10)).foregroundColor(Color("stateSuccess"))
                            .padding(.horizontal, 6).padding(.vertical, 3)
                            .background(Color("stateSuccess").opacity(0.1)).cornerRadius(4)
                    }
                }
                .padding(8)
                
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            onFavoriteTap?()
                        } label: {
                            Image(systemName: isFavorite ? "heart.fill" : "heart")
                                .foregroundColor(isFavorite ? .red : .white)
                                .padding(8)
                                .background(Color.black.opacity(0.4))
                                .clipShape(Circle())
                        }
                    }
                    Spacer()
                }
                .padding(8)
            }
            .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("\(Int(ad.price)) $").font(.exo(18)).foregroundColor(Color("textPrimary"))
                    Spacer()
                    Text("≈ \(Int(ad.price * 3.25)) р.").font(.onestMedium(12)).foregroundColor(Color("textTertiary"))
                }
                
                Text(ad.title ?? "\(ad.brand ?? "") \(ad.model ?? "")")
                    .font(.onestBold(14)).foregroundColor(Color("textPrimary")).lineLimit(1)
                
                Text("\(ad.engineVolume ?? 0.0, specifier: "%.1f") \(ad.engineType ?? "") · \(ad.powerHp ?? 0) л.с. · \(ad.mileageKm ?? 0) км")
                    .font(.onestMedium(11)).foregroundColor(Color("textSecondary")).lineLimit(1)
                
                HStack(spacing: 4) {
                    Image(systemName: "mappin.and.ellipse").font(.system(size: 10))
                    Text(ad.city ?? "").font(.onestMedium(10))
                }
                .foregroundColor(Color("textTertiary"))
            }
        }
        .padding(10)
        .background(Color("bgSurface"))
        .cornerRadius(16)
    }
}
