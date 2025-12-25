//
//  MockThemeService.swift
//  Syver
//
//  Created by Wiktor Drab on 22/12/2025.
//

@testable import Syver

final class MockThemeService: ThemeServiceProtocol {
    // MARK: - Properties
    var storedScheme: String = "system"
}
