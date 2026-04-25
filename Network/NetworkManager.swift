import Foundation
import UIKit

class NetworkManager {
    
    static let shared = NetworkManager()
    private init() {}
    
    // URLSession that automatically stores and sends cookies
    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        config.httpCookieStorage = .shared
        return URLSession(configuration: config)
    }()
    
    func request<T: Decodable>(
        url: String,
        method: String = "GET",
        body: [String: Any]? = nil,
        requiresAuth: Bool = false,
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        guard let url = URL(string: url) else {
            completion(.failure(.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let body = body {
            request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }
        
        session.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("🔴 Network error: \(error.localizedDescription)")
                    completion(.failure(.unknown))
                    return
                }
                guard let data = data else {
                    completion(.failure(.noData))
                    return
                }
                if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode == 401 {
                        completion(.failure(.unauthorized))
                        return
                    }
                }
                if let jsonString = String(data: data, encoding: .utf8) {
                }
                do {
                    let decoded = try JSONDecoder().decode(T.self, from: data)
                    completion(.success(decoded))
                } catch {
                    print("❌ Decoding error: \(error)")
                    completion(.failure(.decodingFailed))
                }
            }
        }.resume()
    }
    func downloadAttachment(taskId: String, fileName: String, completion: @escaping (Result<Data, Error>) -> Void) {
        
        let encodedFileName = fileName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? fileName
        
        let urlString = "http://localhost:5000/api/getAttachment?taskid=\(taskId)&fileName=\(encodedFileName)"
        
        guard let url = URL(string: urlString) else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        // ✅ Add token (VERY IMPORTANT - based on your app)
        if let token = KeychainHelper.shared.getToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error downloading attachment: \(error)")
                completion(.failure(error))
                return
                
            }
            print("success downloading attachment")
            guard let data = data else { return }
            completion(.success(data))
            
        }.resume()
    }
    func uploadImage(
        url: String,
        image: UIImage,
        completion: @escaping (Result<ProfileImageResponse, Error>) -> Void
    ) {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else { return }
        
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"profile.jpg\"\r\n")
        body.append("Content-Type: image/jpeg\r\n\r\n")
        body.append(imageData)
        body.append("\r\n")
        body.append("--\(boundary)--\r\n")
        
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            print("📡 API CALLED:", url)
            if let error = error {
                print("❌ Network Error:", error)
                completion(.failure(error))
                return
            }
            
            guard let data = data else { return }
            
            print("📦 Raw Response:", String(data: data, encoding: .utf8) ?? "nil")
            do {
                let response = try JSONDecoder().decode(ProfileImageResponse.self, from: data)
                print("✅ Decoding success")
                completion(.success(response))
            } catch {
                print("❌ Decoding failed:", error)
                completion(.failure(error))
            }
        }.resume()
    }
    
    // MARK: - Download Image
    func downloadImage(url: String, completion: @escaping (UIImage?) -> Void) {
        guard let url = URL(string: url) else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            
            print("📡 DOWNLOAD API CALLED:", url)
            
            if let error = error {
                print("❌ Download error:", error)
                completion(nil)
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                print("📡 Status Code:", httpResponse.statusCode)
                print("📡 Content-Type:", httpResponse.value(forHTTPHeaderField: "Content-Type") ?? "nil")
            }
            
            guard let data = data else {
                print("❌ No data received")
                completion(nil)
                return
            }
            
            print("📦 Data size:", data.count)
            
            let image = UIImage(data: data)
            
            if image == nil {
                print("❌ Failed to convert data to UIImage")
                print("📦 Raw response:", String(data: data, encoding: .utf8) ?? "Not string")
            } else {
                print("✅ Image created successfully")
            }
            
            completion(image)
            
        }.resume()
    }
    
    // MARK: - Remove Image
    func deleteRequest(
        url: String,
        completion: @escaping (Result<ProfileImageResponse, Error>) -> Void
    ) {
        var request = URLRequest(url: URL(string: url)!)
        request.httpMethod = "POST"
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            print("📡 DELETE API CALLED:", url)
            
            if let error = error {
                print("❌ Network error:", error)
                completion(.failure(error))
                return
            }
            
            guard let data = data else { print("❌ No data received"); return }
            print("📦 Raw Response:", String(data: data, encoding: .utf8) ?? "nil")

            do {
                let response = try JSONDecoder().decode(ProfileImageResponse.self, from: data)
                print("✅ Decode success")
                completion(.success(response))
            } catch {
                print("❌ Decode error:", error)
                completion(.failure(error))
            }
            
        }.resume()
    }
    func multipartRequest<T: Decodable>(
        url: String,
        method: String = "POST",
        fields: [String: String],
        files: [(name: String, data: Data, mimeType: String)],
        completion: @escaping (Result<T, APIError>) -> Void
    ) {
        guard let url = URL(string: url) else {
            completion(.failure(.invalidURL))
            return
        }
        
        let boundary = "Boundary-\(UUID().uuidString)"
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Text fields
        for (key, value) in fields {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            body.append("\(value)\r\n")
        }
        
        // Files
        for file in files {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(file.name)\"\r\n")
            body.append("Content-Type: \(file.mimeType)\r\n\r\n")
            body.append(file.data)
            body.append("\r\n")
        }
        
        body.append("--\(boundary)--\r\n")
        request.httpBody = body
        
        session.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                
                if let error = error {
                    print("🔴 Network error:", error)
                    completion(.failure(.unknown))
                    return
                }
                
                guard let data = data else {
                    completion(.failure(.noData))
                    return
                }
                
                do {
                    let decoded = try JSONDecoder().decode(T.self, from: data)
                    completion(.success(decoded))
                } catch {
                    print("❌ Decoding error:", error)
                    completion(.failure(.decodingFailed))
                }
            }
        }.resume()
    }
}
extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
