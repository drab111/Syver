//
//  APIClient.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import Foundation

enum APIError: Error {
    case invalidURL
    case httpError(statusCode: Int, data: Data?)
    case decodingError(Error)
    case requestFailed(Error)
}

final class APIClient {
    private let session: URLSession
    private let apiKey: String?
    
    init(session: URLSession = .shared, apiKey: String? = nil) {
        self.session = session
        self.apiKey = apiKey // for the future
    }
    
    // GET generic
    func get<T: Decodable>(_ url: URL, as type: T.Type, timeout: TimeInterval = 30) async throws -> T {
        var req = URLRequest(url: url, timeoutInterval: timeout)
        req.httpMethod = "GET"
        if let key = apiKey { req.addValue(key, forHTTPHeaderField: "Authorization") }
        
        do {
            let (data, resp) = try await session.data(for: req)
            if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw APIError.httpError(statusCode: http.statusCode, data: data)
            }
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch { throw APIError.decodingError(error) }
        } catch { throw APIError.requestFailed(error) }
    }
    
    // POST generic (no body or with Encodable body)
    func post<T: Decodable, Body: Encodable>(_ url: URL, body: Body? = nil, as type: T.Type, timeout: TimeInterval = 30) async throws -> T {
        var req = URLRequest(url: url, timeoutInterval: timeout)
        req.httpMethod = "POST"
        req.addValue("application/json", forHTTPHeaderField: "Content-Type")
        if let key = apiKey { req.addValue(key, forHTTPHeaderField: "Authorization") }
        
        if let body = body {
            do {
                req.httpBody = try JSONEncoder().encode(body)
            } catch { throw APIError.requestFailed(error) }
        }
        
        do {
            let (data, resp) = try await session.data(for: req)
            if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw APIError.httpError(statusCode: http.statusCode, data: data)
            }
            do {
                return try JSONDecoder().decode(T.self, from: data)
            } catch { throw APIError.decodingError(error) }
        } catch { throw APIError.requestFailed(error) }
    }
    
    // POST without JSON response (returns HTTPStatus equivalent)
    func postNoResponse<Body: Encodable>(_ url: URL, body: Body? = nil, timeout: TimeInterval = 30) async throws {
        var req = URLRequest(url: url, timeoutInterval: timeout)
        req.httpMethod = "POST"
        req.addValue("application/json", forHTTPHeaderField: "Content-Type")
        if let key = apiKey { req.addValue(key, forHTTPHeaderField: "Authorization") }
        if let body = body {
            do {
                req.httpBody = try JSONEncoder().encode(body)
            } catch { throw APIError.requestFailed(error) }
        }
        
        do {
            let (_, resp) = try await session.data(for: req)
            if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw APIError.httpError(statusCode: http.statusCode, data: nil)
            }
        } catch { throw APIError.requestFailed(error) }
    }
}
