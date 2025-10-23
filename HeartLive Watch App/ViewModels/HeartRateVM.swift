//
//  HeartRateVM.swift
//  HeartLive
//
//  Created by Weeraphot Bumbaugh on 10/20/25.
//
import Foundation
import HealthKit
import Combine

protocol HeartRateStreaming: AnyObject {
    var bpm: Int? { get set }
    var state: HKWorkoutSessionState { get set }
    var bpmPublisher: Published<Int?>.Publisher { get }
    var statePublisher: Published<HKWorkoutSessionState>.Publisher { get }
    func start() throws
    func pause()
    func resume()
    func end()
}

@MainActor
final class HeartRateVM: ObservableObject {
    @Published var bpmText: String = "--"
    @Published var status: String = "Not started"
    @Published var authorized: Bool = false
    @Published var usingDemo: Bool = false

    private let hk = HealthKitService()
    private var stream: HeartRateStreaming?
    private var cancellables: Set<AnyCancellable> = []

    func refreshAuthStatus() {
        // On launch, we don’t know read-authorization yet. Default to demo until user taps Allow.
        authorized = false
        usingDemo = true
        status = "Not authorized"
    }

    func requestAuth() async {
        do {
            let ok = try await hk.requestReadAuthorization()
            #if targetEnvironment(simulator)
            authorized = true      // hide the button on Simulator
            usingDemo = true       // still use Demo data
            status = "Authorized"
            #else
            authorized = ok
            usingDemo = !ok
            status = ok ? "Authorized" : "Not authorized"
            #endif
            start()
        } catch {
            authorized = false
            usingDemo = true       // fallback to Demo if HK unavailable/denied
            status = "Health unavailable"
            start()
        }
    }

    func start() {
        cancellables.removeAll()

        // choose source based on flags (sim handled in requestAuth)
        if authorized {
            stream = HeartRateStream(store: hk.store)
        } else {
            stream = DemoHeartRateStream()
        }

        stream?.bpmPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] v in self?.bpmText = v.map(String.init) ?? "--" }
            .store(in: &cancellables)

        stream?.statePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] st in self?.status = vmStatusText(st) }
            .store(in: &cancellables)

        do { try stream?.start() } catch {
            status = "Start failed"
            bpmText = "--"
        }
    }

    func pause()  { stream?.pause() }
    func resume() { stream?.resume() }
    func end()    { stream?.end() }
}

private func vmStatusText(_ st: HKWorkoutSessionState) -> String {
    switch st {
    case .running: return "Live"
    case .paused:  return "Paused"
    case .ended:   return "Ended"
    default:       return "Not started"
    }
}
