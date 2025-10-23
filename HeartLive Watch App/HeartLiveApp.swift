//
//  HeartLiveApp.swift
//  HeartLive Watch App
//
//  Created by Weeraphot Bumbaugh on 10/20/25.
//
import SwiftUI

@main
struct HeartLiveApp: App {
    @StateObject private var vm = HeartRateVM()
    var body: some Scene {
        WindowGroup {
            HeartRateView()
                .environmentObject(vm)
        }
    }
}

