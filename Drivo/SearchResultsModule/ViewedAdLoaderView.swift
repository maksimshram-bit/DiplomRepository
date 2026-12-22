import SwiftUI
import FirebaseFirestore
import FirebaseFirestore

struct ViewedAdLoaderView: View {
    let adId: String
    @State private var loadedAd: Ad?
    @State private var isLoading = true
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color("bgPrimary").ignoresSafeArea()
            
            if isLoading {
                ProgressView()
                    .tint(Color("brandPrimary"))
            } else if let ad = loadedAd {
                AdDetailView(ad: ad, onDismiss: {
                    dismiss()
                })
            } else {
                Text("Объявление не найдено")
                    .font(.onestMedium(16))
                    .foregroundColor(Color("textSecondary"))
            }
        }
        .onAppear {
            loadAd()
        }
    }
    
    private func loadAd() {
        Firestore.firestore().collection("ads").document(adId).getDocument { snapshot, error in
            DispatchQueue.main.async {
                isLoading = false
                if let snapshot = snapshot, let ad = try? snapshot.data(as: Ad.self) {
                    loadedAd = ad
                }
            }
        }
    }
}
