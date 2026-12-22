

import SwiftUI
import Combine
import FirebaseFirestore
import Combine

class FeedViewModel: ObservableObject {
    
    enum SortOption: String, CaseIterable, Identifiable {
        case newFirst = "Сначала новые"
        case cheapFirst = "Сначала дешёвые"
        case expensiveFirst = "Сначала дорогие"
        case yearNewer = "Год: новее"
        case mileageLess = "Пробег: меньше"
        var id: String { self.rawValue }
    }
    
    enum FlowType {
        case filters
        case search
    }
    
    @Published var ads: [Ad] = []
    @Published var isLoading = false
    @Published var isEndReached = false
    @Published var isFilterActive = false
    @Published var favoriteIds: Set<String> = []
    @Published var savedSearches: [SavedSearchItem] = []
    
    @Published var searchText = ""
    @Published var isSearchActive = false
    
    @Published var activeFlow: FlowType? = nil
    @Published var shouldOpenBrandPicker = false
    
    @Published var selectedCondition: String = ""
    
    @Published var filterCategory: String? = nil
    @Published var filterBrand: String? = nil
    @Published var filterModels: Set<String> = []
    @Published var filterMinPrice: Int? = nil
    @Published var filterMaxPrice: Int? = nil
    @Published var filterMinYear: Int? = nil
    @Published var filterMaxYear: Int? = nil
    @Published var filterMinMileage: Int? = nil
    @Published var filterMaxMileage: Int? = nil
    @Published var filterEngineTypes: Set<String> = []
    @Published var filterMinEngine: Double? = nil
    @Published var filterMaxEngine: Double? = nil
    @Published var filterBodyTypes: Set<String> = []
    @Published var filterTransmissions: Set<String> = []
    @Published var filterDrives: Set<String> = []
    @Published var filterColors: Set<String> = []
    @Published var filterCity: String? = nil
    @Published var filterOnlyWithPhoto = false
    @Published var filterVinChecked = false
    @Published var filterGeneration: String? = nil

    @Published var currentSort: SortOption = .newFirst
    
    private var lastDocument: DocumentSnapshot?
    private let pageSize = 20
    private let firestore = Firestore.firestore()
    private var cancellables = Set<AnyCancellable>()
    
    var activeFiltersCount: Int {
        var count = 0
        if let cat = filterCategory, !cat.isEmpty { count += 1 }
        if let brand = filterBrand, !brand.isEmpty { count += 1 }
        if !filterModels.isEmpty { count += 1 }
        if let minP = filterMinPrice, minP > 0 { count += 1 }
        if let maxP = filterMaxPrice, maxP > 0 { count += 1 }
        if let minY = filterMinYear, minY > 0 { count += 1 }
        if let maxY = filterMaxYear, maxY > 0 { count += 1 }
        if let minM = filterMinMileage, minM > 0 { count += 1 }
        if let maxM = filterMaxMileage, maxM > 0 { count += 1 }
        if !filterBodyTypes.isEmpty { count += 1 }
        if !filterTransmissions.isEmpty { count += 1 }
        if !filterDrives.isEmpty { count += 1 }
        if !filterColors.isEmpty { count += 1 }
        if let city = filterCity, !city.isEmpty { count += 1 }
        return count
    }
    
    init() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] _ in self?.search()
            }
            .store(in: &cancellables)
        loadSavedSearches()
        search()
    }
    
    func search() {
        ads = []
        lastDocument = nil
        isEndReached = false
        loadPage()
    }
    
    func refresh() {
        search()
    }
    
    func loadNextPage() {
        guard !isLoading, !isEndReached else { return }
        loadPage()
    }
    
    private func loadPage() {
        isLoading = true
        
        var query: Query = firestore.collection("ads")
        
        switch currentSort {
        case .newFirst: query = query.order(by: "createdAt", descending: true)
        case .cheapFirst: query = query.order(by: "price", descending: false)
        case .expensiveFirst: query = query.order(by: "price", descending: true)
        case .yearNewer: query = query.order(by: "year", descending: true)
        case .mileageLess: query = query.order(by: "mileageKm", descending: false)
        }
        
        query = query.limit(to: pageSize)
        if let lastDoc = lastDocument { query = query.start(afterDocument: lastDoc) }
        
        query.getDocuments { [weak self] snapshot, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                
                if let error = error { print("❌ Ошибка: \(error.localizedDescription)"); return }
                guard let docs = snapshot?.documents else { return }
                
                if docs.isEmpty { self.isEndReached = true; return }
                
                let newAds = docs.compactMap { try? $0.data(as: Ad.self) }
                var filteredAds = newAds
                
                if self.selectedCondition == "С пробегом" {
                    filteredAds = filteredAds.filter { ($0.mileageKm ?? 0) > 0 }
                } else if self.selectedCondition == "Новые" {
                    filteredAds = filteredAds.filter { ($0.mileageKm ?? 0) == 0 }
                }
                
                if let cat = self.filterCategory, !cat.isEmpty {
                    filteredAds = filteredAds.filter { ($0.category?.lowercased() ?? "").contains(cat.lowercased()) }
                }
                
                if let brand = self.filterBrand, !brand.isEmpty {
                    filteredAds = filteredAds.filter { $0.brand?.lowercased() == brand.lowercased() }
                }
                
                if !self.filterModels.isEmpty {
                    filteredAds = filteredAds.filter { ad in
                        guard let model = ad.model?.lowercased() else { return false }
                        return self.filterModels.contains(where: { $0.lowercased() == model })
                    }
                }
                
                if let minP = self.filterMinPrice, minP > 0 {
                    filteredAds = filteredAds.filter { $0.price >= Double(minP) }
                }
                if let maxP = self.filterMaxPrice, maxP > 0 {
                    filteredAds = filteredAds.filter { $0.price <= Double(maxP) }
                }
                
                if let minY = self.filterMinYear, minY > 0 {
                    filteredAds = filteredAds.filter { ($0.year ?? 0) >= minY }
                }
                if let maxY = self.filterMaxYear, maxY > 0 {
                    filteredAds = filteredAds.filter { ($0.year ?? 9999) <= maxY }
                }
                
                if let minM = self.filterMinMileage, minM > 0 {
                    filteredAds = filteredAds.filter { ($0.mileageKm ?? 0) >= minM }
                }
                if let maxM = self.filterMaxMileage, maxM > 0 {
                    filteredAds = filteredAds.filter { ($0.mileageKm ?? 9999999) <= maxM }
                }
                
                if !self.filterEngineTypes.isEmpty {
                    filteredAds = filteredAds.filter { ad in
                        guard let engine = ad.engineType?.lowercased() else { return false }
                        return self.filterEngineTypes.contains(where: { $0.lowercased() == engine })
                    }
                }
                
                if let minE = self.filterMinEngine, minE > 0 {
                    filteredAds = filteredAds.filter { ($0.engineVolume ?? 0) >= minE }
                }
                if let maxE = self.filterMaxEngine, maxE > 0 {
                    filteredAds = filteredAds.filter { ($0.engineVolume ?? 999) <= maxE }
                }
                
                if !self.filterBodyTypes.isEmpty {
                    filteredAds = filteredAds.filter { ad in
                        guard let body = ad.bodyType?.lowercased() else { return false }
                        return self.filterBodyTypes.contains(where: { $0.lowercased() == body })
                    }
                }
                
                if !self.filterTransmissions.isEmpty {
                    filteredAds = filteredAds.filter { ad in
                        guard let trans = ad.transmission?.lowercased() else { return false }
                        return self.filterTransmissions.contains(where: { $0.lowercased() == trans })
                    }
                }
                
                if !self.filterDrives.isEmpty {
                    filteredAds = filteredAds.filter { ad in
                        guard let drive = ad.drive?.lowercased() else { return false }
                        return self.filterDrives.contains(where: { $0.lowercased() == drive })
                    }
                }
                
                if !self.filterColors.isEmpty {
                    filteredAds = filteredAds.filter { ad in
                        guard let color = ad.color?.lowercased() else { return false }
                        return self.filterColors.contains(where: { $0.lowercased() == color })
                    }
                }
                
                if let city = self.filterCity, !city.isEmpty {
                    filteredAds = filteredAds.filter { ($0.city?.lowercased() ?? "") == city.lowercased() }
                }
                
                if !self.searchText.isEmpty {
                    let lowerSearch = self.searchText.lowercased()
                    filteredAds = filteredAds.filter { ad in
                        let titleMatch = ad.title?.lowercased().contains(lowerSearch) ?? false
                        let brandMatch = ad.brand?.lowercased().contains(lowerSearch) ?? false
                        let modelMatch = ad.model?.lowercased().contains(lowerSearch) ?? false
                        return titleMatch || brandMatch || modelMatch
                    }
                }
                
                let uniqueAds = filteredAds.filter { newAd in
                    !self.ads.contains(where: { $0.id == newAd.id })
                }
                
                self.ads.append(contentsOf: uniqueAds)
                self.lastDocument = docs.last
            }
        }
    }
    
    func resetAllFilters() {
        filterCategory = nil
        filterBrand = nil
        filterMinPrice = nil
        filterMaxPrice = nil
        filterMinYear = nil
        filterMaxYear = nil
        filterMinMileage = nil
        filterMaxMileage = nil
        filterMinEngine = nil
        filterMaxEngine = nil
        filterBodyTypes = []
        filterTransmissions = []
        filterDrives = []
        filterColors = []
        filterModels = []
        filterCity = nil
        selectedCondition = "Все"
        searchText = ""
        
        search()
    }
    
    func isFavorite(ad: Ad) -> Bool {
        favoriteIds.contains(ad.id ?? "")
    }
    
    func toggleFavorite(ad: Ad) {
        guard let id = ad.id else { return }
        if favoriteIds.contains(id) {
            favoriteIds.remove(id)
            PersistenceController.shared.removeFavorite(id: id)
        } else {
            favoriteIds.insert(id)
            PersistenceController.shared.saveFavorite(ad)
        }
    }
    
    func loadFavoriteIds() {
        let favs = PersistenceController.shared.fetchAllFavorites()
        favoriteIds = Set(favs.compactMap { $0.id })
    }
    
    func loadSavedSearches() {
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
    
    func saveCurrentSearch() {
        let title = searchText.isEmpty ? "Мой поиск" : searchText
        
        var queryParts: [String] = []
        if let brand = filterBrand { queryParts.append(brand) }
        if let cat = filterCategory { queryParts.append(cat) }
        if let minP = filterMinPrice { queryParts.append("от \(minP) $") }
        if let maxP = filterMaxPrice { queryParts.append("до \(maxP) $") }
        if let minY = filterMinYear { queryParts.append("от \(minY) г.") }
        if let maxY = filterMaxYear { queryParts.append("до \(maxY) г.") }
        if let city = filterCity { queryParts.append(city) }
        if !filterTransmissions.isEmpty { queryParts.append(contentsOf: filterTransmissions) }
        
        let query = queryParts.joined(separator: " · ")
        
        let newSearch = SavedSearchItem(title: title, query: query)
        savedSearches.insert(newSearch, at: 0)
        
        if let data = try? JSONEncoder().encode(savedSearches) {
            UserDefaults.standard.set(data, forKey: "savedSearches")
        }
    }
}

