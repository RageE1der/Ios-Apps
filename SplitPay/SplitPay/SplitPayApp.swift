//
//  SplitPayApp.swift
//  SplitPay
//
//  Created by Kush Patel on 4/1/26.
//

import SwiftUI

//import FirebaseCore
//
//
//class AppDelegate: NSObject, UIApplicationDelegate {
//
//  func application(_ application: UIApplication,
//
//                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
//
//    FirebaseApp.configure()
//
//    return true
//
//  }
//
//}


import SwiftUI

@main
struct SplitPayApp: App {
   
//    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @State var authManager = AuthManager()
    @State var navigationManager = NavigationManager()
    @State var receiptManager = ReceiptVerificationManager()
   
    
    var body: some Scene {
        WindowGroup {
            Group{
                if authManager.isLoadingApp{
                    LoadingScreenView()
                        .environment(authManager)
                        .environment(navigationManager)
                        .environment(receiptManager)
                    
                } else {
                    ContentView()
                        .preferredColorScheme(.light)
                        .environment(authManager)
                        .environment(navigationManager)
                        .environment(receiptManager)
                }
            }
            .onOpenURL{ url in
                Task {
                    print("Deep link URL: \(url)")
                    await authManager.PasswordResetDeepLink(url: url)
                    
                }
            }
        }
    }
}
