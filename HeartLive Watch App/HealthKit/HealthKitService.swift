//
//  HealthKitService.swift
//  HeartLive
//
//  Created by Weeraphot Bumbaugh on 10/20/25.
//
import HealthKit

enum HKError: Error { case notAvailable, notAuthorized }

@MainActor
final class HealthKitService: ObservableObject {
    let store = HKHealthStore()
    private let heartType = HKQuantityType.quantityType(forIdentifier: .heartRate)!

    func isAvailable() -> Bool { HKHealthStore.isHealthDataAvailable() }

    func requestReadAuthorization() async throws -> Bool {
        guard isAvailable() else { throw HKError.notAvailable }
        let toShare: Set<HKSampleType> = [HKObjectType.workoutType()]
        let toRead: Set<HKObjectType> = [heartType]
        try await store.requestAuthorization(toShare: toShare, read: toRead)
        return true
    }
}
