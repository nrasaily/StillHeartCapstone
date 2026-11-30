//
//  StillHeartApp.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/11/26.
//

import FirebaseCore
import SwiftData
import SwiftUI

final class StillHeartAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct StillHeartApp: App {
    @UIApplicationDelegateAdaptor(StillHeartAppDelegate.self) private var appDelegate
    @State private var authentication = AuthenticationSession()
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            // register your swiftData models here
            User.self,
            CustomStillnessExercise.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create the modelContainer: \(error)")
        }
    }()
    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(authentication)
                .task { authentication.start() }
                .onDisappear { authentication.stop() }
                .alert("Couldn’t sign out", isPresented: $authentication.signOutFailed) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text("Please try again.")
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
