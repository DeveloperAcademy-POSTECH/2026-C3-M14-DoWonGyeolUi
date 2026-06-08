//
//  AppOrientationDelegate.swift
//  GatherUp
//
//  Created by Junbeom Kim on 6/8/26.
//

import UIKit


final class AppOrientationDelegate: NSObject, UIApplicationDelegate {
    
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        OrientationManager.supportedOrientations
    }
}

enum OrientationManager {
    static var supportedOrientations: UIInterfaceOrientationMask = .portrait
}
    
