//
//  HomeView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/11/26.
//

import SwiftUI

struct HomeView: View {
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    @State private var showCards = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Backgrounds.gradient1
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Spacer().frame(height: 20)
                    
                    VStack(spacing: 8) {
                        Text("StillHeart")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        
                        Text("Choose a practice for your peace today")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white.opacity(0.9))
                        Text("Take a breath. You are safe in this moment.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding(.bottom, 20)
                    
                    VStack(spacing: 16) {
                        NavigationLink {
                            StillnessExercisesView()
                        } label: {
                            HomeCardView(
                                title: "Stillness",
                                subtitle: "Pause, breathe, and find calm",
                                systemImage: "leaf.fill",
                                cardColor: .green.opacity(0.25)
                            )
                        }
                        
                        NavigationLink {
                            AffirmationView()
                        } label: {
                            HomeCardView(
                                title: "Affirmation",
                                subtitle: "Speak peace and confidence into your heart",
                                systemImage: "sparkles",
                                cardColor: .purple.opacity(0.25)
                            )
                        }
                        
                        NavigationLink {
                            ForgivenessView()
                        } label: {
                            HomeCardView(
                                title: "Forgiveness",
                                subtitle: "Release hurt and make space for healing",
                                systemImage: "hands.sparkles.fill",
                                cardColor: .blue.opacity(0.25)
                            )
                        }
                        NavigationLink {
                            MettaView()
                        } label: {
                            HomeCardView(
                                title: "Metta",
                                subtitle: "Send kindness to yourself and others",
                                systemImage: "heart.fill",
                                cardColor: .pink.opacity(0.25)
                            )
                        }
                    }
                    .padding(.horizontal)
                    .opacity(showCards ? 1 : 0)
                    .offset(y: showCards ? 0 : 20)
                    .animation(.easeOut(duration: 0.8), value: showCards)
                    
                    Spacer()
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isLoggedIn = false
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundStyle(.white)
                    }
                }
            }
            .onAppear {
                showCards = true
            }
        }
    }
}

struct HomeCardView: View {
    let title: String
    let subtitle: String
    let systemImage: String
    let cardColor: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.25))
                    .frame(width: 54, height: 54)
                
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundStyle(.white)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundStyle(.white.opacity(0.8))
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 24)
            .fill(cardColor)
            .background(.ultraThinMaterial))
        //.background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(radius: 4)
    }
}

#Preview {
    HomeView()
}
