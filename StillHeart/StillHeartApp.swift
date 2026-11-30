//
//  StillHeartApp.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/11/26.
//

import SwiftUI
import SwiftData
@main
struct StillHeartApp: App {
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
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
            //HomeView()
            //LoginView()
            //StillnessExercisesView()
            //HomeView()
            //SignupView()
            if isLoggedIn {
               HomeView()
            } else {
                //LoginView()
                HomeView()
            }
        }
        .modelContainer(sharedModelContainer)
    }
}
