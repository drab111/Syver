//
//  AIModelService.swift
//  Syver
//
//  Created by Wiktor Drab on 22/11/2025.
//

import Foundation

protocol AIModelServiceProtocol {
    var baseURL: URL { get }
    func fetchModels(forceRefresh: Bool) async throws -> [AIModelDTO]
}

final class AIModelService: AIModelServiceProtocol {
    let apiClient: APIClient
    let baseURL: URL
    
    init(apiClient: APIClient, baseURL: URL = URL(string: "https://backendsyver-production.up.railway.app")!) {
        self.apiClient = apiClient
        self.baseURL = baseURL
    }
    
    func fetchModels(forceRefresh: Bool = false) async throws -> [AIModelDTO] {
        var components = URLComponents(url: baseURL.appendingPathComponent("/models"), resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "refresh", value: forceRefresh ? "true" : "false")]
        guard let url = components?.url else { throw APIError.invalidURL }
        
        let maxAttempts = 3
        for attempt in 1...maxAttempts {
            if Task.isCancelled { throw CancellationError() }
            
            do { // try once and return on success
                return try await apiClient.get(url, as: [AIModelDTO].self)
            } catch {
                // if last attempt -> rethrow
                if attempt == maxAttempts { throw error }
                
                // otherwise wait a bit before retrying
                let baseDelay: Double = 0.5 // seconds
                let delay = baseDelay * Double(attempt)
                // optional tiny jitter to avoid thundering herd
                let jitter = Double.random(in: -0.15...0.15) * delay
                let sleepNanos = UInt64(max(0, delay + jitter) * 1_000_000_000)
                try? await Task.sleep(nanoseconds: sleepNanos)
            }
        }
        
        throw APIError.requestFailed(NSError(domain: "Unknown", code: -1))
    }
}
