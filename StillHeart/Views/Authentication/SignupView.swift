//
//  SignupView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/11/26.
//
import SwiftUI

struct SignupView: View {
    @Environment(AuthenticationSession.self) private var authentication
    @Environment(\.dismiss) private var dismiss
    let onSuccess: () -> Void
    @State private var errorMessage = ""
    @State private var isSubmitting = false

    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var password: String = ""
    @State private var email: String = ""

    var body: some View {

        NavigationStack {


            ZStack {

                Backgrounds.gradient1.ignoresSafeArea()

                VStack {
                    // title
                    VStack {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 60, height:
                                    60)
                            .foregroundColor(Color(hex:"#FFBD07"))
                        Text("Sign Up")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(Color(hex:"#ffffff"))
                        Text("Create an account")
                            .font(.subheadline)
                            .foregroundStyle(Color(hex:"#D7D7D7"))

                    }
                    .padding(.bottom, 40)

                    // form
                    VStack(spacing: 20) {


                        // firstname
                        VStack(alignment: .leading) {
                            Text("First Name")
                                .font(Font.subheadline.bold())
                                .foregroundStyle(Color(hex:"#ffffff"))
                            TextField("Your Name", text: $firstName)
                                .textFieldStyle(.plain)
                                .padding()
                                .background(.white.opacity(0.8))
                                .cornerRadius(8)
                        }
                        // last name
                        VStack(alignment: .leading) {
                            TextField("Last Name", text: $lastName)
                                .textFieldStyle(.plain)
                                .padding()
                                .background(.white.opacity(0.8))
                                .cornerRadius(8)

                            Text("Email")
                                .font(Font.subheadline.bold())
                                .foregroundStyle(Color(hex:"#ffffff"))

                            TextField("Email", text: $email)
                                .textFieldStyle(.plain)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .padding()
                                .background(.white.opacity(0.8))
                                .cornerRadius(8)

                        }
                        // password
                        VStack(alignment: .leading) {
                            Text("Password")
                                .font(Font.subheadline.bold())
                                .foregroundStyle(Color(hex:"#ffffff"))
                            SecureField("Password", text: $password)
                                .textFieldStyle(.plain)
                                .padding()
                                .background(.white.opacity(0.8))
                                .cornerRadius(8)
                        }


                    } // form
                    .padding(.horizontal, 20)
                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                    HStack {
                        Button(action: performSignup){
                            Text("Sign Up")
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(hex:"#FE7743"))
                                .cornerRadius(10)
                            }
                        Button("Log In") { dismiss() }
                        .foregroundStyle(Color(hex:"#FE7743"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)

                    }
                    .disabled(isSubmitting)
                    .padding()
                    .padding(.horizontal, 20)
                    Spacer()
                }
                .padding(.top, 30)
            } // zstack
        }
    }
    private func performSignup() {
        let cleanedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let names = [firstName, lastName].map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard names.allSatisfy({ !$0.isEmpty }) else {
            errorMessage = "Enter your first and last names."
            return
        }
        guard cleanedEmail.contains("@"), password.count >= 6 else {
            errorMessage = "Enter a valid email and a password of at least six characters."
            return
        }

        isSubmitting = true
        errorMessage = ""
        Task {
            defer { isSubmitting = false }
            do {
                try await authentication.signUp(
                    email: cleanedEmail, password: password, displayName: names.joined(separator: " ")
                )
                password = ""
                onSuccess()
            } catch is AuthenticationSession.ProfileUpdateError {
                password = ""
                errorMessage = "Your account was created, but we couldn’t save your name."
            } catch {
                errorMessage = "Couldn’t create your account. Check your details and try again."
            }
        }
    }
}

#Preview {
    SignupView(onSuccess: {}).environment(AuthenticationSession())
}
