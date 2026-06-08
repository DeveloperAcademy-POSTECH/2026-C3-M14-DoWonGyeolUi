//
//  GatherUpApp.swift
//  GatherUp
//
//  Created by 채유성 on 5/28/26.
//

import SwiftUI

@main
struct GatherUpApp: App {
    @UIApplicationDelegateAdaptor(AppOrientationDelegate.self)
    var appDelegate
    
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
