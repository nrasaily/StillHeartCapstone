//
//  LoginView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/12/26.
//
import SwiftUI

struct LoginView: View {
    @Environment(AuthenticationSession.self) private var authentication
    @Environment(\.dismiss) private var dismiss
    @State private var password = ""
    @State private var email = ""
    @State private var showSignup = false
    @State private var errorMessage = ""
    @State private var isSubmitting = false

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
                        Button(action: signIn) {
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
                    .disabled(isSubmitting)

                }
                .padding(.horizontal, 40)

            } // Zstack end
            .navigationDestination(isPresented: $showSignup) {
                SignupView(onSuccess: { dismiss() })
            }

        }

    }

    private func signIn() {
        let cleanedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Enter your email and password."
            return
        }

        isSubmitting = true
        errorMessage = ""
        Task {
            defer { isSubmitting = false }
            do {
                try await authentication.signIn(email: cleanedEmail, password: password)
                password = ""
                dismiss()
            } catch {
                errorMessage = "Couldn’t sign in. Check your email and password and try again."
            }
        }
    }

}




#Preview {
    LoginView().environment(AuthenticationSession())
}
