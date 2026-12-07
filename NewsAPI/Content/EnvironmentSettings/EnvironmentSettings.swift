//
//  EnvironmentSettings.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-06.
//

import SwiftUI

@MainActor
struct EnvironmentSettings: View {
    @Environment(AppEnvironment.self) private var env
    @Environment(\.dismiss) private var dismiss

    @State private var vm: EnvironmentSettingsVM

    init(isFixture: Bool, isAPIKeyPresent: Bool) {
        let vm = EnvironmentSettingsVM(
            toggleEnabled: isAPIKeyPresent,
            fixtureIsOn: isFixture
        )
        _vm = State(initialValue: vm)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle(vm.toggleText, isOn: $vm.fixtureIsOn)
                        .disabled(!vm.toggleEnabled)
                        .onChange(of: vm.fixtureIsOn) { _, isOn in
                            env.setEnvironment(isFixture: isOn)
                        }
                } header: {
                    
                } footer: {
                    Text(vm.footer)
                }
            }
            .navigationTitle(Text(LocalKey.environment))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    ToolbarButton.close {
                        dismiss()
                    }
                }
            }
        }
    }
}

@Observable
final class EnvironmentSettingsVM {
    var toggleEnabled: Bool
    var fixtureIsOn: Bool

    var toggleText: String {
        String(
            localized: fixtureIsOn ?
            LocalKey.fixture :
            LocalKey.live
        )
    }

    var toggleFooterText: LocalizedStringResource {
        fixtureIsOn ?
        LocalKey.environmentToggleToLive :
        LocalKey.environmentToggleToFixture
    }

    var footer: LocalizedStringResource {
        toggleEnabled ?
        toggleFooterText :
        LocalKey.environmentMissingKey
    }

    init(toggleEnabled: Bool, fixtureIsOn: Bool) {
        self.toggleEnabled = toggleEnabled
        self.fixtureIsOn = fixtureIsOn
    }
}

#Preview {
    EnvironmentSettings(isFixture: true, isAPIKeyPresent: false)
        .environment(AppEnvironment(isFixture: true))
}
