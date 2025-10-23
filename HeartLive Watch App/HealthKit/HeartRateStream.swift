//
//  HeartRateStream.swift
//  HeartLive
//
//  Created by Weeraphot Bumbaugh on 10/20/25.
//
// HeartRateStream.swift
import HealthKit
import Combine

final class HeartRateStream: NSObject, ObservableObject, HKLiveWorkoutBuilderDelegate, HKWorkoutSessionDelegate {
    @Published var bpm: Int?
    @Published var state: HKWorkoutSessionState = .notStarted

    private let store: HKHealthStore
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?

    init(store: HKHealthStore) { self.store = store }

    func start() throws {
        // Clean up any previous (failed or ended) session/builder before starting fresh
        session = nil
        builder = nil
        bpm = nil
        state = .notStarted

        let config = HKWorkoutConfiguration()
        config.activityType = .other
        config.locationType = .unknown

        // Create a new session + builder every start
        let sess = try HKWorkoutSession(healthStore: store, configuration: config)
        let bld = sess.associatedWorkoutBuilder()

        // Wire delegates and data source
        sess.delegate = self
        bld.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: config)
        bld.delegate = self

        // Keep strong references only after everything is wired
        session = sess
        builder = bld

        let now = Date()
        sess.startActivity(with: now)
        bld.beginCollection(withStart: now) { _, _ in }

        state = .running
    }

    func pause()  { session?.pause();  state = .paused }
    func resume() { session?.resume(); state = .running }

    func end() {
        session?.end()
        builder?.endCollection(withEnd: Date()) { _, _ in
            self.builder?.finishWorkout { _, _ in }
        }
        state = .ended
        DispatchQueue.main.async { self.bpm = nil }
    }

    // MARK: HKWorkoutSessionDelegate
    func workoutSession(_ workoutSession: HKWorkoutSession,
                        didChangeTo toState: HKWorkoutSessionState,
                        from fromState: HKWorkoutSessionState,
                        date: Date) {
        DispatchQueue.main.async { self.state = toState }
    }

    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
    }

    // MARK: HKLiveWorkoutBuilderDelegate
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf types: Set<HKSampleType>) {
        guard types.contains(HKObjectType.quantityType(forIdentifier: .heartRate)!) else { return }
        let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
        if let stats = workoutBuilder.statistics(for: hrType),
           let q = stats.mostRecentQuantity() {
            let unit = HKUnit.count().unitDivided(by: .minute())
            let val = q.doubleValue(for: unit)
            DispatchQueue.main.async { self.bpm = Int(val.rounded()) }
        }
    }
}

extension HeartRateStream: HeartRateStreaming {
    var bpmPublisher: Published<Int?>.Publisher { $bpm }
    var statePublisher: Published<HKWorkoutSessionState>.Publisher { $state }
}

