//
//  CloudAvailabilityService.swift
//  Syver
//
//  Created by Wiktor Drab on 13/12/2025.
//

import CloudKit

@MainActor
protocol CloudAvailabilityServiceProtocol: AnyObject { // protocol will always be implemented by class
    var isAvailable: Bool { get }
    func refresh() async
}

@MainActor
final class CloudAvailabilityService: ObservableObject, CloudAvailabilityServiceProtocol {
    @Published private(set) var isAvailable: Bool = true
    
    func refresh() async {
        do {
            let status = try await CKContainer(identifier: "iCloud.com.drab.syver").accountStatus()
            isAvailable = (status == .available)
        } catch { isAvailable = false } // in case of an error, assume no iCloud
    }
}
