import Foundation

protocol CurrencyServiceable {
    func fetchRates(completion: @escaping (Result<CurrencyRates, Error>) -> Void)
}

class CurrencyService: CurrencyServiceable {
    static let shared = CurrencyService()
    
    func fetchRates(completion: @escaping (Result<CurrencyRates, Error>) -> Void) {
        let urlString = "https://api.nbrb.by/exrates/rates?periodicity=0"
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else { return }
            
            do {
                let rates = try JSONDecoder().decode([NBRBRate].self, from: data)
                
                let usdRate = rates.first(where: { $0.curAbbreviation == "USD" })?.curOfficialRate ?? 3.0
                let eurRate = rates.first(where: { $0.curAbbreviation == "EUR" })?.curOfficialRate ?? 3.2
                
                if let rubData = rates.first(where: { $0.curAbbreviation == "RUB" }) {
                    let rubRate = rubData.curOfficialRate / Double(rubData.curScale)
                    
                    let formatter = DateFormatter()
                    formatter.locale = Locale(identifier: "ru_RU")
                    formatter.dateFormat = "d MMMM, HH:mm"
                    let dateString = formatter.string(from: Date())
                    
                    let result = CurrencyRates(usd: usdRate, eur: eurRate, rub: rubRate, dateString: dateString)
                    completion(.success(result))
                } else {
                    completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "RUB not found"])))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
