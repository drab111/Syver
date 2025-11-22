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
        return try await apiClient.get(url, as: [AIModelDTO].self)
    }
}
