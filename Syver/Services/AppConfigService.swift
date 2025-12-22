//
//  AppConfigService.swift
//  Syver
//
//  Created by Wiktor Drab on 21/12/2025.
//

import Foundation

protocol AppConfigServiceProtocol {
    func fetchMinVersion() async throws -> String
}

final class AppConfigService: AppConfigServiceProtocol {
    private let apiClient: APIClient
    private let baseURL: URL
    
    init(apiClient: APIClient, baseURL: URL = URL(string: "https://backendsyver-production.up.railway.app")!) {
        self.apiClient = apiClient
        self.baseURL = baseURL
    }
    
    func fetchMinVersion() async throws -> String {
        let url = baseURL.appendingPathComponent("config").appendingPathComponent("ios-min-version")
        let dto = try await apiClient.get(url, as: AppConfigDTO.self)
        
        return dto.minVersion
    }
}
