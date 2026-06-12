//
//  Lion_SpellApp.swift
//  Lion Spell
//
//  Created by Kush Patel on 1/23/26.
//

import SwiftUI

@main
struct Lion_SpellApp: App {
    @State var manager : GameViewModel = GameViewModel()
    var body: some Scene {
        WindowGroup {
            MainView()
                .environment(manager)
        }
    }
}
