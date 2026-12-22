import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    let container: NSPersistentContainer
    
    init() {
        container = NSPersistentContainer(name: "DrivoAppClone")
        
        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Ошибка загрузки Core Data: \(error)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    func saveFavorite(_ ad: Ad) {
        let context = container.viewContext
        
        if isFavorite(id: ad.id ?? "") { return }
        
        let fav = FavoriteAd(context: context)
        fav.id = ad.id
        fav.title = ad.title ?? "\(ad.brand ?? "") \(ad.model ?? "")"
        fav.price = ad.price
        fav.city = ad.city ?? ""
        fav.desc = ad.description ?? ""
        fav.imageURL = ad.imageURLs?.first
        fav.year = Int64(ad.year ?? 0)
        fav.category = ad.category ?? ""
        fav.brand = ad.brand ?? ""
        fav.engineVolume = ad.engineVolume ?? 0
        fav.engineType = ad.engineType
        fav.transmission = ad.transmission
        fav.mileageKm = Int64(ad.mileageKm ?? 0)
        fav.bodyType = ad.bodyType
        fav.powerHp = Int64(ad.powerHp ?? 0)
        fav.drive = ad.drive
        fav.color = ad.color
        fav.addedAt = Date()
    
        do {
            try context.save()
            print("✅ Сохранено в избранное: \(fav.title ?? "")")
        } catch {
            print("❌ Ошибка сохранения: \(error.localizedDescription)")
        }
    }
    
    func removeFavorite(id: String) {
        let context = container.viewContext
        let request: NSFetchRequest<FavoriteAd> = FavoriteAd.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        
        do {
            let result = try context.fetch(request)
            for object in result {
                context.delete(object)
            }
            try context.save()
            print("✅ Объявление удалено из Core Data")
        } catch {
            print("❌ Ошибка удаления: \(error.localizedDescription)")
        }
    }
    
    func fetchAllFavorites() -> [FavoriteAd] {
        let context = container.viewContext
        let request: NSFetchRequest<FavoriteAd> = FavoriteAd.fetchRequest()
        
        do {
            return try context.fetch(request)
        } catch {
            print("❌ Ошибка загрузки: \(error.localizedDescription)")
            return []
        }
    }
    
    func isFavorite(id: String) -> Bool {
        let favorites = fetchAllFavorites()
        return favorites.contains(where: { $0.id == id })
    }
}
