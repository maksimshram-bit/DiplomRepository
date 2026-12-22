import SwiftUI
import FirebaseAuth
import Combine

struct SavedSearchItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var query: String
    var notify: Bool = true
}

import SwiftUI
import FirebaseAuth

class FavoritesViewModel: ObservableObject {
    @Published var favoriteAds: [Ad] = []
    @Published var savedSearches: [SavedSearchItem] = []
    @Published var selectedSegment = 0
    @Published var sortByDate: Bool = true
    
    enum SortType { case date, priceAsc, priceDesc }
    @Published var sortType: SortType = .date
    
    init() {
        loadFavorites()
        loadSearches()
    }
    
    func loadFavorites() {
        let localFavs = PersistenceController.shared.fetchAllFavorites()
        let sorted = localFavs.sorted { a, b in
            if sortByDate {
                return (a.addedAt ?? Date()) > (b.addedAt ?? Date())
            } else {
                return (a.addedAt ?? Date()) < (b.addedAt ?? Date())
            }
        }
        favoriteAds = sorted.map { fav in
            Ad(
                id: fav.id,
                title: fav.title,
                titleLowercase: (fav.title ?? "").lowercased(),
                description: fav.desc ?? "",
                price: fav.price,
                category: fav.category ?? "",
                brand: fav.brand ?? "",
                model: "",
                year: Int(fav.year),
                mileageKm: Int(fav.mileageKm),
                bodyType: fav.bodyType ?? "",
                engineType: fav.engineType ?? "", engineVolume: fav.engineVolume, transmission: fav.transmission ?? "",
                city: fav.city ?? "",
                imageURLs: [fav.imageURL ?? ""],
                status: "active"
            )
        }
    }
    
    func removeFavorite(ad: Ad) {
        guard let id = ad.id else { return }
        PersistenceController.shared.removeFavorite(id: id)
        favoriteAds.removeAll { $0.id == id }
    }
    
    func loadSearches() {
        if let data = UserDefaults.standard.data(forKey: "savedSearches"),
           let decoded = try? JSONDecoder().decode([SavedSearchItem].self, from: data) {
            savedSearches = decoded
        }
    }
    
    func saveSearches() {
        if let data = try? JSONEncoder().encode(savedSearches) {
            UserDefaults.standard.set(data, forKey: "savedSearches")
        }
    }
    
    func toggleSearchNotification(_ search: SavedSearchItem) {
        if let idx = savedSearches.firstIndex(where: { $0.id == search.id }) {
            savedSearches[idx].notify.toggle()
            saveSearches()
        }
    }
    
    func removeSearch(_ search: SavedSearchItem) {
        savedSearches.removeAll { $0.id == search.id }
        saveSearches()
    }
    
    func priceDiff(for adId: String) -> Double? {
        let history = PriceHistoryService.shared.fetchHistory(for: adId)
        guard history.count >= 2 else { return nil }
        let current = history[0].price
        let previous = history[1].price
        return current - previous 
    }
    
    func toggleSortByDate() {
        sortByDate.toggle()
        loadFavorites()
    }
}
