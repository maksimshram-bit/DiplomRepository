import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import Combine

class PostAdViewModel: ObservableObject {
    
    @Published var draft = PostAdDraft()
    @Published var currentStep = 1
    @Published var isPublishing = false
    @Published var showSuccess = false
    @Published var showDraftSaved = false
    
    @Published var alertMessage = ""
    @Published var showAlert = false
    
    @Published var isUploadingPhoto = false
    @Published var photoError: String?
    
    @Published var selectedCategory = "Легковые"
    
    @Published var convertedPriceText: String = ""
    
    @Published var showModerationSuccess = false
    
    @Published var showPreview = false
    
    let categories = ["Легковые", "Мото", "Грузовые", "Автобусы", "Спецтехника", "Запчасти"]
    let bodyTypes = ["Седан", "Лифтбек", "Хэтчбек", "Универсал", "Внедорожник", "Купе", "Минивэн", "Пикап"]
    let engineTypes = ["Бензин", "Дизель", "Гибрид", "Электро", "Газ"]
    let transmissions = ["Автомат", "Механика", "Робот", "Вариатор"]
    let drives = ["Передний", "Задний", "Полный"]
    let colors = ["Белый", "Черный", "Серый", "Синий", "Красный", "Зеленый", "Коричневый", "Желтый"]
    let cities = ["Минск", "Гомель", "Брест", "Гродно", "Витебск", "Могилев"]
    
    let brands = ["Toyota", "BMW", "Audi", "Volkswagen", "Mercedes-Benz", "Kia", "Hyundai", "Lada", "Renault", "Ford"]
    let modelsByBrand: [String: [String]] = [
        "Toyota": ["RAV4", "Camry", "Corolla", "Land Cruiser", "Highlander"],
        "BMW": ["3 серия", "5 серия", "7 серия", "X1", "X3", "X5", "X6"],
        "Audi": ["A4", "A6", "Q5", "Q7", "A3"],
        "Volkswagen": ["Polo", "Golf", "Passat", "Tiguan", "Touareg"],
        "Mercedes-Benz": ["C-класс", "E-класс", "S-класс", "GLC", "GLE"],
        "Kia": ["Rio", "Sportage", "K5", "Sorento"],
        "Hyundai": ["Solaris", "Creta", "Tucson", "Santa Fe"],
        "Lada": ["Vesta", "Granta", "Niva"],
        "Renault": ["Logan", "Duster", "Arkana", "Kaptur"],
        "Ford": ["Focus", "Mondeo", "Kuga", "Explorer"]
    ]
    let years = (2000...2026).map { String($0) }
    let generationsByModel: [String: [String]] = [
        "RAV4": ["XA20 (2000–2005)", "XA30 (2005–2012)", "XA40 (2013–2018)", "XA50 (2018–2026)"],
        "Camry": ["XV30 (2001–2006)", "XV40 (2006–2011)", "XV50 (2011–2018)", "XV70 (2018–2026)"],
        "Corolla": ["E120 (2001–2006)", "E140 (2006–2013)", "E170 (2013–2019)", "E210 (2019–2026)"],
        "Land Cruiser": ["J100 (1998–2007)", "J200 (2007–2021)", "J300 (2021–2026)"],
        "Highlander": ["XU40 (2007–2013)", "XU50 (2013–2019)", "XU70 (2019–2026)"],
        
        "3 серия": ["E46 (1998–2006)", "E90 (2005–2012)", "F30 (2011–2019)", "G20 (2019–2026)"],
        "5 серия": ["E39 (1995–2003)", "E60 (2003–2010)", "F10 (2010–2017)", "G30 (2017–2024)"],
        "7 серия": ["E65 (2001–2008)", "F01 (2008–2015)", "G11 (2015–2022)", "G70 (2022–2026)"],
        "X1": ["E84 (2009–2015)", "F48 (2015–2022)", "U11 (2022–2026)"],
        "X3": ["E83 (2003–2010)", "F25 (2010–2017)", "G01 (2017–2026)"],
        "X5": ["E53 (1999–2006)", "E70 (2006–2013)", "F15 (2013–2018)", "G05 (2018–2026)"],
        "X6": ["E71 (2008–2014)", "F16 (2014–2019)", "G06 (2019–2026)"],
        
        "A4": ["B6 (2000–2005)", "B7 (2004–2008)", "B8 (2008–2016)", "B9 (2016–2026)"],
        "A6": ["C5 (1997–2004)", "C6 (2004–2011)", "C7 (2011–2018)", "C8 (2018–2026)"],
        "Q5": ["8R (2008–2017)", "FY (2017–2026)"],
        "Q7": ["4L (2005–2015)", "4M (2015–2026)"],
        "A3": ["8P (2003–2012)", "8V (2012–2020)", "8Y (2020–2026)"],
        
        "Polo": ["9N (2001–2009)", "6R (2009–2017)", "AW (2017–2026)"],
        "Golf": ["Mk4 (1997–2003)", "Mk5 (2003–2008)", "Mk6 (2008–2012)", "Mk7 (2012–2020)", "Mk8 (2019–2026)"],
        "Passat": ["B5 (1996–2005)", "B6 (2005–2010)", "B7 (2010–2015)", "B8 (2015–2023)"],
        "Tiguan": ["5N (2007–2016)", "AD (2016–2023)", "CT (2023–2026)"],
        "Touareg": ["7L (2002–2010)", "7P (2010–2018)", "CR (2018–2026)"],
        
        "C-класс": ["W203 (2000–2007)", "W204 (2007–2014)", "W205 (2014–2021)", "W206 (2021–2026)"],
        "E-класс": ["W210 (1995–2002)", "W211 (2002–2009)", "W212 (2009–2016)", "W213 (2016–2023)", "W214 (2023–2026)"],
        "S-класс": ["W220 (1998–2005)", "W221 (2005–2013)", "W222 (2013–2020)", "W223 (2020–2026)"],
        "GLC": ["X253 (2015–2022)", "X254 (2022–2026)"],
        "GLE": ["W166 (2015–2019)", "V167 (2019–2026)"],
        
        "Rio": ["JB (2005–2011)", "QB (2011–2017)", "FB (2017–2026)"],
        "Sportage": ["JE (2004–2010)", "SL (2010–2015)", "QL (2015–2021)", "NQ5 (2021–2026)"],
        "K5": ["TF (2010–2015)", "JF (2015–2019)", "DL3 (2019–2026)"],
        "Sorento": ["BL (2002–2009)", "XM (2009–2014)", "UM (2014–2020)", "MQ4 (2020–2026)"],
        
        "Solaris": ["RB (2010–2017)", "HC (2017–2022)"],
        "Creta": ["GS (2016–2021)", "SU2 (2021–2026)"],
        "Tucson": ["JM (2004–2010)", "LM (2009–2015)", "TL (2015–2020)", "NX4 (2020–2026)"],
        "Santa Fe": ["SM (2000–2006)", "CM (2006–2012)", "DM (2012–2018)", "TM (2018–2023)", "MX5 (2023–2026)"],
        
        "Vesta": ["2180 (2015–2022)", "NG (2022–2026)"],
        "Granta": ["2190 (2011–2018)", "FL (2018–2026)"],
        "Niva": ["2121 (1977–2026)", "Travel (2016–2026)", "Legend (2020–2026)"],
        
        "Logan": ["L90 (2004–2014)", "L52 (2014–2022)"],
        "Duster": ["HS (2010–2017)", "HM (2017–2021)", "HM2 (2021–2026)"],
        "Arkana": ["RJL (2019–2026)"],
        "Kaptur": ["HA (2016–2026)"],
        
        "Focus": ["Mk1 (1998–2004)", "Mk2 (2004–2011)", "Mk3 (2011–2018)", "Mk4 (2018–2026)"],
        "Mondeo": ["Mk3 (2000–2007)", "Mk4 (2007–2014)", "Mk5 (2014–2022)"],
        "Kuga": ["Mk1 (2008–2012)", "Mk2 (2012–2019)", "Mk3 (2019–2026)"],
        "Explorer": ["U251 (2001–2010)", "U502 (2010–2019)", "U625 (2019–2026)"]
    ]
    let modificationsByGeneration: [String: [String]] = [
        "XA50 (2018–2026)": ["2.0 CVT, 149 л.с.", "2.5 AT, 199 л.с."],
        "XV70 (2018–2026)": ["2.5 AT, 200 л.с.", "3.5 AT, 249 л.с."],
        "E70 (2006–2013)": ["3.0 AT, 235 л.с.", "4.8 AT, 355 л.с."],
        "F15 (2013–2018)": ["3.0 AT, 258 л.с.", "4.4 AT, 450 л.с."],
        "G05 (2018–2026)": ["3.0 AT, 340 л.с.", "4.4 AT, 530 л.с."],
        "C7 (2011–2018)": ["2.0 CVT, 180 л.с.", "3.0 AT, 310 л.с."],
        "C8 (2018–2026)": ["2.0 R-Tronic, 245 л.с.", "3.0 AT, 340 л.с."],
        "B8 (2015–2023)": ["1.4 DSG, 150 л.с.", "2.0 DSG, 220 л.с."],
        "G20 (2019–2026)": ["2.0 AT, 184 л.с.", "3.0 AT, 374 л.с."],
        "G30 (2017–2024)": ["2.0 AT, 249 л.с.", "3.0 AT, 340 л.с."],
        "W213 (2016–2023)": ["2.0 AT, 245 л.с.", "3.0 AT, 333 л.с."],
        "W214 (2023–2026)": ["2.0 AT, 258 л.с.", "3.0 AT, 381 л.с."],
        "QL (2015–2021)": ["2.0 AT, 150 л.с.", "2.4 AT, 184 л.с."],
        "NQ5 (2021–2026)": ["1.6 AT, 150 л.с.", "2.0 AT, 186 л.с."],
        "RG3 (2010–2016)": ["2.0 AT, 150 л.с.", "2.4 AT, 175 л.с."],
        "Mk8 (2019–2026)": ["1.4 DSG, 150 л.с.", "2.0 DSG, 245 л.с."]
    ]
    
    init() {
        draft.sellerName = UserDefaults.standard.string(forKey: "userName") ?? ""
        draft.phone = UserDefaults.standard.string(forKey: "userPhone") ?? "+375"
        loadDraft()
        updateCurrencyConversion()
    }
    
    func nextStep() {
        if currentStep < 4 {
            currentStep += 1
        }
    }
    
    func prevStep() {
        if currentStep > 1 {
            currentStep -= 1
        }
    }
    
    func availableModels(for brand: String) -> [String] {
        modelsByBrand[brand] ?? []
    }
    
    func availableGenerations(for model: String) -> [String] {
        generationsByModel[model] ?? []
    }
    
    func availableModifications(for generation: String) -> [String] {
        modificationsByGeneration[generation] ?? []
    }
    
    func setBrand(_ brand: String) {
        draft.brand = brand
        draft.model = ""
        draft.generation = ""
        draft.modification = ""
    }
    
    func setModel(_ model: String) {
        draft.model = model
        draft.generation = ""
        draft.modification = ""
    }
    
    func setGeneration(_ generation: String) {
        draft.generation = generation
        draft.modification = ""
    }
    
    var isVinValid: Bool {
        let vin = draft.vin.uppercased()
        guard vin.count == 17 else { return false }
        let forbidden: Set<Character> = ["I", "O", "Q"]
        return !vin.contains(where: { forbidden.contains($0) })
    }
    
    var isStep1Valid: Bool {
        !draft.category.isEmpty && !draft.brand.isEmpty && !draft.model.isEmpty && !draft.year.isEmpty
    }
    
    var isStep2Valid: Bool {
        !draft.mileageKm.isEmpty &&
        !draft.bodyType.isEmpty &&
        !draft.engineType.isEmpty &&
        !draft.engineVolume.isEmpty &&
        !draft.transmission.isEmpty &&
        !draft.drive.isEmpty &&
        !draft.color.isEmpty
    }
    
    var isStep3Valid: Bool {
        true
    }
    
    var isStep4Valid: Bool {
        !draft.price.isEmpty &&
        (Double(draft.price.replacingOccurrences(of: " ", with: "")) ?? 0) > 0 &&
        !draft.description.isEmpty &&
        draft.description.count >= 20 &&
        !draft.city.isEmpty &&
        !draft.phone.isEmpty
    }
    
    
    func uploadPhoto(data: Data, completion: @escaping (String?) -> Void) {
        isUploadingPhoto = true
        photoError = nil
        
        StorageService.shared.uploadPhoto(data: data) { [weak self] result in
            DispatchQueue.main.async {
                self?.isUploadingPhoto = false
                switch result {
                case .success(let url):
                    completion(url)
                case .failure(let error):
                    self?.photoError = error.localizedDescription
                    completion(nil)
                }
            }
        }
    }
    
    func addPhoto(url: String) {
        let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, draft.photos.count < 30 else { return }
        draft.photos.append(trimmed)
    }
    
    func addPhotoURL(_ url: String) {
        guard draft.photos.count < 30 else { return }
        draft.photos.append(url)
    }
    
    func removePhoto(at index: Int) {
        guard draft.photos.indices.contains(index) else { return }
        draft.photos.remove(at: index)
    }
    
    func setCover(at index: Int) {
        guard draft.photos.indices.contains(index), index != 0 else { return }
        let item = draft.photos.remove(at: index)
        draft.photos.insert(item, at: 0)
    }
    
    func updateCurrencyConversion() {
        let cleaned = draft.price.replacingOccurrences(of: " ", with: "")
        guard let priceNum = Double(cleaned) else {
            convertedPriceText = ""
            return
        }
        let rate = 3.25
        if draft.currency == "USD" {
            convertedPriceText = "≈ \(Int(priceNum * rate)) р."
        } else {
            convertedPriceText = "≈ \(Int(priceNum / rate)) $"
        }
    }
    
    func saveDraft() {
        let dict: [String: Any] = [
            "category": draft.category,
            "brand": draft.brand,
            "model": draft.model,
            "year": draft.year,
            "mileageKm": draft.mileageKm,
            "bodyType": draft.bodyType,
            "engineType": draft.engineType,
            "engineVolume": draft.engineVolume,
            "transmission": draft.transmission,
            "drive": draft.drive,
            "color": draft.color,
            "vin": draft.vin,
            "price": draft.price,
            "currency": draft.currency,
            "description": draft.description,
            "city": draft.city,
            "phone": draft.phone
        ]
        UserDefaults.standard.set(dict, forKey: "adDraft")
        UserDefaults.standard.set(true, forKey: "hasDraft")
        alertMessage = "Черновик сохранён"
        showAlert = true
    }
    
    func loadDraft() {
        guard let dict = UserDefaults.standard.dictionary(forKey: "adDraft") else { return }
        draft.category = dict["category"] as? String ?? ""
        draft.brand = dict["brand"] as? String ?? ""
        draft.model = dict["model"] as? String ?? ""
        draft.year = dict["year"] as? String ?? ""
        draft.mileageKm = dict["mileageKm"] as? String ?? ""
        draft.bodyType = dict["bodyType"] as? String ?? ""
        draft.engineType = dict["engineType"] as? String ?? ""
        draft.engineVolume = dict["engineVolume"] as? String ?? ""
        draft.transmission = dict["transmission"] as? String ?? ""
        draft.drive = dict["drive"] as? String ?? ""
        draft.color = dict["color"] as? String ?? ""
        draft.vin = dict["vin"] as? String ?? ""
        draft.price = dict["price"] as? String ?? ""
        draft.currency = dict["currency"] as? String ?? "USD"
        draft.description = dict["description"] as? String ?? ""
        draft.city = dict["city"] as? String ?? "Минск"
        draft.phone = dict["phone"] as? String ?? ""
    }
    
    func clearDraft() {
        UserDefaults.standard.removeObject(forKey: "adDraft")
        UserDefaults.standard.set(false, forKey: "hasDraft")
    }
    
    func publish() {
        
        if isPublishing { return }
        
        let uid = Auth.auth().currentUser?.uid ?? "guest"
        
        guard let priceDouble = Double(draft.price.replacingOccurrences(of: " ", with: "")) else { return }
        
        isPublishing = true
        
        let priceInUSD = draft.currency == "BYN" ? priceDouble / 3.25 : priceDouble
        
        let ad = Ad(
            id: nil,
            title: "\(draft.brand) \(draft.model), \(draft.year)",
            titleLowercase: "\(draft.brand) \(draft.model)".lowercased(),
            description: draft.description,
            price: Double(draft.price) ?? 0,
            category: draft.category,
            brand: draft.brand,
            model: draft.model,
            year: Int(draft.year),
            mileageKm: Int(draft.mileageKm),
            bodyType: draft.bodyType,
            engineType: draft.engineType, engineVolume: Double(draft.engineVolume), powerHp: Int(draft.powerHp), transmission: draft.transmission,
            drive: draft.drive, color: draft.color, vin: draft.vin.isEmpty ? nil : draft.vin,
            vinChecked: isVinValid,
            city: draft.city,
            phone: draft.phone, imageURLs: draft.photos,
            status: "moderation",
            userId: uid
        )
        
        FirestoreService.shared.publishAd(ad: ad) { [weak self] error in
            DispatchQueue.main.async {
                self?.isPublishing = false
                if let error = error {
                    self?.alertMessage = "Ошибка: \(error.localizedDescription)"
                    self?.showAlert = true
                } else {
                    self?.showPreview = false
                    self?.showModerationSuccess = true
                }
            }
        }
    }
}

