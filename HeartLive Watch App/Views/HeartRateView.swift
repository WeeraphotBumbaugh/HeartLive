//
//  HeartRateView.swift
//  HeartLive
//
//  Created by Weeraphot Bumbaugh on 10/20/25.
//
import SwiftUI

struct HeartRateView: View {
    @EnvironmentObject var vm: HeartRateVM

    var body: some View {
        VStack(spacing: 10) {
            Text("Heart")
                .font(.system(.caption, design: .rounded))
                .opacity(0.8)

            Text(vm.bpmText)
                .font(.system(.largeTitle, design: .rounded).weight(.semibold))
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)

            Text(vm.status)
                .font(.system(.footnote, design: .rounded))
                .opacity(0.7)

            if !vm.authorized && !vm.usingDemo {
                Button("Allow Health") { Task { await vm.requestAuth() } }
                    .buttonStyle(.borderedProminent)
            } else {
                HStack {
                    Button("Start") { vm.start() }
                    Button("Pause") { vm.pause() }
                    Button("End") { vm.end() }
                }
                .buttonStyle(.bordered)
                .font(.system(.footnote, design: .rounded))
            }
        }
        .padding(8)
        .task { vm.refreshAuthStatus(); if !vm.authorized { vm.start() } }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Heart rate")
        .accessibilityValue(vm.bpmText + " beats per minute")
        .accessibilityHint(vm.status)
    }
}
