import Foundation
import CoreData

struct PriceHistoryService {
    static let shared = PriceHistoryService()
    
    func fetchHistory(for adId: String) -> [PriceHistoryItem] {
        let context = PersistenceController.shared.container.viewContext
        let request: NSFetchRequest<PriceHistoryEntity> = PriceHistoryEntity.fetchRequest()
        request.predicate = NSPredicate(format: "adId == %@", adId)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \PriceHistoryEntity.date, ascending: false)]
        
        guard let result = try? context.fetch(request) else { return [] }
        
        return result.map {
            PriceHistoryItem(
                date: $0.date ?? Date(),
                price: $0.price,
                diff: $0.diff,
                isStart: $0.isStart
            )
        }
    }
    
    func generateAndSaveHistory(ad: Ad) -> [PriceHistoryItem] {
        let context = PersistenceController.shared.container.viewContext
        let adId = ad.id ?? ""
        
        var history: [PriceHistoryItem] = []
        var tempPrice = ad.price
        let now = Date()
        let calendar = Calendar.current
        
        history.append(PriceHistoryItem(date: now, price: tempPrice, diff: 0, isStart: false))
        
        let diff1 = Double(Int.random(in: 5...20) * 100)
        tempPrice += diff1
        let date1 = calendar.date(byAdding: .day, value: -14, to: now) ?? now
        history.append(PriceHistoryItem(date: date1, price: tempPrice, diff: -diff1, isStart: false))
        
        let diff2 = Double(Int.random(in: 3...15) * 100)
        tempPrice += diff2
        let date2 = calendar.date(byAdding: .day, value: -30, to: now) ?? now
        history.append(PriceHistoryItem(date: date2, price: tempPrice, diff: -diff2, isStart: true))
        
        for item in history {
            let entity = PriceHistoryEntity(context: context)
            entity.id = item.id.uuidString
            entity.adId = adId
            entity.date = item.date
            entity.price = item.price
            entity.diff = item.diff
            entity.isStart = item.isStart
        }
        try? context.save()
        
        return history
    }
}
