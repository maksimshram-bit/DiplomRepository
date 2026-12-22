import SwiftUI

struct FilterData {
    static let bodyTypes = [
        "Седан", "Хэтчбек", "Универсал", "Внедорожник",
        "Купе", "Минивэн", "Пикап", "Лифтбек"
    ]
    
    static let transmissions = [
        "Автомат", "Механика", "Робот", "Вариатор"
    ]
    
    static let engineTypes = [
        "Бензин", "Дизель", "Гибрид", "Электро", "Газ"
    ]
    
    static let drives = [
        "Передний", "Задний", "Полный"
    ]
    
    static let carColors: [(name: String, color: Color)] = [
        ("Белый", Color.white),
        ("Черный", Color.black),
        ("Серебристый", Color(red: 0.75, green: 0.75, blue: 0.75)),
        ("Серый", Color.gray),
        ("Синий", Color.blue),
        ("Голубой", Color.cyan),
        ("Красный", Color.red),
        ("Зеленый", Color.green),
        ("Коричневый", Color.brown),
        ("Желтый", Color.yellow)
    ]
    
    static let popularBrands = ["BMW", "Volkswagen", "Audi", "Toyota", "Mercedes", "Renault", "Opel", "Ford"]
}

extension FilterData {
    static func bodyImageName(for title: String) -> String {
        switch title {
        case "Седан": return "bodySedan"
        case "Хэтчбек": return "bodyHatchback"
        case "Универсал": return "bodyWagon"
        case "Внедорожник": return "bodySuv"
        case "Купе": return "bodyCoupe"
        case "Минивэн": return "bodyMinivan"
        case "Пикап": return "bodyPickup"
        case "Лифтбек": return "bodyLiftback"
        default: return "bodySedan"
        }
    }
    
    static func categoryImageName(for title: String) -> String {
        switch title {
        case "Легковые": return "categoryCars"
        case "Мото": return "categoryMoto"
        case "Грузовые": return "categoryTrucks"
        case "Автобусы": return "categoryBuses"
        case "Спецтехника": return "categorySpecial"
        case "Запчасти": return "categoryParts"
        default: return "categoryCars"
        }
    }
}
