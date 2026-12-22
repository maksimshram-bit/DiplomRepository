import SwiftUI
import MapKit
import FirebaseAuth
import FirebaseFirestore
import Combine
import CoreData

struct PriceHistoryItem: Identifiable {
    let id = UUID()
    let date: Date
    let price: Double
    let diff: Double
    let isStart: Bool
}

class AdDetailViewModel: ObservableObject {
    
    @Published var priceHistory: [PriceHistoryItem] = []
    
    @Published var isFavorite: Bool = false
    @Published var showAuthSheet: Bool = false
    @Published var showCurrencyConverter = false
    @Published var showFullDescription = false
    @Published var showPhoneSheet = false
    
    @Published var showCreditCalculator = false
    
    @Published var creditDownPayment: Double = 0
    @Published var creditTermMonths: Double = 48
    @Published var creditInterestRate: String = "14,0"
    @Published var creditCurrency: String = "BYN"
    @Published var creditMonthlyPayment: Double = 0
    
    @Published var showFullMap = false
    @Published var mapCity: String = ""
    @Published var cityCoordinate = CLLocationCoordinate2D(latitude: 53.9045, longitude: 27.5615)
    
    @Published var similarAds: [Ad] = []
    
    @Published var showReportSheet = false
    
    @Published var showChat = false

    let cityCoordinates: [String: CLLocationCoordinate2D] = [
        "Минск": CLLocationCoordinate2D(latitude: 53.9045, longitude: 27.5615),
        "Гомель": CLLocationCoordinate2D(latitude: 52.4345, longitude: 30.9754),
        "Брест": CLLocationCoordinate2D(latitude: 52.0976, longitude: 23.7341),
        "Гродно": CLLocationCoordinate2D(latitude: 53.6667, longitude: 23.8333),
        "Витебск": CLLocationCoordinate2D(latitude: 55.1904, longitude: 30.2049),
        "Могилев": CLLocationCoordinate2D(latitude: 53.9006, longitude: 30.3319)
    ]

    private let firestore = FirestoreService.shared
    private let currencyService = CurrencyService.shared
    
    @Published var priceInBYN: Double?
    
    func setup(ad: Ad) {
        checkFavoriteStatus(for: ad.id ?? "")
        fetchBYNPrice(usdPrice: ad.price)
        calculateCredit(ad: ad)
        loadPriceHistory(ad: ad)
        self.mapCity = ad.city ?? "Минск"
        self.cityCoordinate = cityCoordinates[self.mapCity] ?? CLLocationCoordinate2D(latitude: 53.9045, longitude: 27.5615)
        fetchSimilarAds(currentAd: ad)
    
    }
    
    func checkFavoriteStatus(for adId: String) {
        let favorites = PersistenceController.shared.fetchAllFavorites()
        isFavorite = favorites.contains(where: { $0.id == adId })
    }
    
    func toggleFavorite(ad: Ad) {
//        guard Auth.auth().currentUser != nil else { showAuthSheet = true; return }
        guard let id = ad.id else { return }
        isFavorite.toggle()
        firestore.toggleFavorite(adId: id, isFavorite: isFavorite) { _ in }
        if isFavorite { PersistenceController.shared.saveFavorite(ad) }
        else { PersistenceController.shared.removeFavorite(id: id) }
    }
    
    func fetchBYNPrice(usdPrice: Double) {
        currencyService.fetchRates { [weak self] result in
            DispatchQueue.main.async {
                if case .success(let rates) = result {
                    let usdRate = rates.usd
                    self?.priceInBYN = usdPrice * usdRate
                }
            }
        }
    }
    
    func calculateCredit(ad: Ad) {
        if creditDownPayment == 0 {
            creditDownPayment = ad.price * 0.3
        }
        
        let principal = ad.price - creditDownPayment
        guard principal > 0 else {
            creditMonthlyPayment = 0
            return
        }
        
        let rateString = creditInterestRate.replacingOccurrences(of: ",", with: ".")
        let annualRate = (Double(rateString) ?? 14.0) / 100.0
        let monthlyRate = annualRate / 12.0
        
        let payment = principal * (monthlyRate * pow(1 + monthlyRate, creditTermMonths)) / (pow(1 + monthlyRate, creditTermMonths) - 1)
        
        if creditCurrency == "BYN" {
            creditMonthlyPayment = payment * 3.25
        } else {
            creditMonthlyPayment = payment
        }
    }

    private func loadPriceHistory(ad: Ad) {
        guard let adId = ad.id else { return }
        
        let savedHistory = PriceHistoryService.shared.fetchHistory(for: adId)
        
        if savedHistory.isEmpty {
            self.priceHistory = PriceHistoryService.shared.generateAndSaveHistory(ad: ad)
        } else {
            self.priceHistory = savedHistory
        }
    }
    
    func fetchSimilarAds(currentAd: Ad) {
          Firestore.firestore().collection("ads")
              .whereField("brand", isEqualTo: currentAd.brand ?? "")
              .limit(to: 10)
              .getDocuments { [weak self] snapshot, _ in
                  guard let docs = snapshot?.documents else { return }
                  let ads = docs.compactMap { try? $0.data(as: Ad.self) }
                  DispatchQueue.main.async {
                      self?.similarAds = ads.filter { $0.id != currentAd.id }
                  }
              }
      }
}
