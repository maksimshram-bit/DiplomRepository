import SwiftUI
import Combine

class CurrencyConverterViewModel: ObservableObject {
    @Published var rates: CurrencyRates = CurrencyRates(usd: 3.0, eur: 3.2, rub: 0.036, dateString: "Загрузка...")
    @Published var isLoading = false
    
    private let priceInUSD: Double
    private let currencyService: CurrencyServiceable
    
    init(priceInUSD: Double, currencyService: CurrencyServiceable = CurrencyService.shared) {
        self.priceInUSD = priceInUSD
        self.currencyService = currencyService
        fetchRates()
    }
    
    var priceInBYN: Double {
        priceInUSD * rates.usd
    }
    
    var priceInEUR: Double {
        priceInBYN / rates.eur
    }
    
    var priceInRUB: Double {
        priceInBYN / rates.rub
    }
    
    var dateString: String {
        rates.dateString
    }
    
    func fetchRates() {
        isLoading = true
        currencyService.fetchRates { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                if case .success(let newRates) = result {
                    self?.rates = newRates
                }
            }
        }
    }
}
