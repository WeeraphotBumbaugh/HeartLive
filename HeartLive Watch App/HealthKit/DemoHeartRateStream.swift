//
//  DemoHeartRateStream.swift
//  HeartLive
//
//  Created by Weeraphot Bumbaugh on 10/20/25.
//
import Foundation
import HealthKit

final class DemoHeartRateStream: ObservableObject {
    @Published var bpm: Int?
    @Published var state: HKWorkoutSessionState = .notStarted

    private var timer: Timer?
    private var t: Double = 0

    private func startTimer() {
        state = .running
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            t += 0.3
            let val = 88 + 24 * sin(t)   // ~64…112 bpm
            self.bpm = Int(val.rounded())
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}

extension DemoHeartRateStream: HeartRateStreaming {
    var bpmPublisher: Published<Int?>.Publisher { $bpm }
    var statePublisher: Published<HKWorkoutSessionState>.Publisher { $state }

    func start() throws { startTimer() }
    func pause()        { state = .paused; stopTimer() }
    func resume()       { startTimer() }
    func end()          { state = .ended; stopTimer(); bpm = nil }
}
