//
//  LoginView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/12/26.
//
import SwiftUI
import SwiftData

struct LoginView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var users: [User]

    @State private var password: String = ""
    @State private var email: String = ""
    @State private var showSignup: Bool = false
    @State private var errorMessage: String = ""

    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @AppStorage("user") private var userID: String = ""
    var body: some View {
        NavigationStack {
            ZStack {
                Backgrounds.gradient2.ignoresSafeArea()


                VStack {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 60, height:
                                60)
                        .foregroundColor(Color(hex:"#FFBD07"))
                    Text("Log In")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(Color(hex:"#ffffff"))
                    VStack(alignment: .leading) {
                        Text("Enter your Email")
                            .font(Font.subheadline.bold())
                            .foregroundStyle(Color(hex:"#D7D7D7"))

                        TextField("Email", text: $email)
                            .textFieldStyle(.plain)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding()
                            .foregroundColor(.black)
                            .background(.white.opacity(0.8))
                            .cornerRadius(8)

                        Text("Enter your Password")
                            .font(Font.subheadline.bold())
                            .foregroundStyle(Color(hex:"#D7D7D7"))
                        SecureField("Password", text: $password)
                            .font(.subheadline)
                            .foregroundColor(.black)
                            .padding()
                            .background(.white.opacity(0.9))
                            .cornerRadius(8)
                        if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                    .padding()
                    HStack {
                        Button(action: {
                            // temporary demo login

                            let cleanedEmail = email.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)

                            if let existingUser = users.first(where: {
                                $0.email == cleanedEmail && $0.password == password
                            }) {
                                userID = existingUser.id.uuidString
                                isLoggedIn = true
                                errorMessage = ""
                                print("Logged in")
                            } else {
                                errorMessage = "Invalid email or password"
                            }
                        }) {
                            Text("Log In")
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(hex: "#FE7743"))
                                .cornerRadius(10)
                        }

                        Button(action: {
                            showSignup = true
                        }) {
                            Text("Sign Up")
                                .foregroundStyle(Color(hex:"#828282"))
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .cornerRadius(10)
                        }
                    }
                    .padding()

                }
                .padding(.horizontal, 40)

            } // Zstack end
            .navigationDestination(isPresented: $showSignup) {
                SignupView()
            }

        }

    }

}




#Preview {
    LoginView()
}
