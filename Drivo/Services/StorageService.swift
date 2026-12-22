import Foundation
import Cloudinary

class StorageService {
    static let shared = StorageService()
    
    private let cloudName = "kjfx0olm"
    private let uploadPreset = "drivo_unsigned"
    
    private var cloudinary: CLDCloudinary!
    
    init() {
        let config = CLDConfiguration(cloudName: cloudName, secure: true)
        cloudinary = CLDCloudinary(configuration: config)
    }
    
    func uploadPhoto(data: Data, completion: @escaping (Result<String, Error>) -> Void) {
        cloudinary.createUploader().upload(
            data: data,
            uploadPreset: uploadPreset
        ) { response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let url = response?.secureUrl else {
                completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Не удалось получить URL"])))
                return
            }
            
            completion(.success(url))
        }
    }
}
