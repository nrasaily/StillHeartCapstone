//
//  SignupView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/11/26.
//
import SwiftUI
import SwiftData

struct SignupView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @AppStorage("user") private var userId: String = ""
    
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
                            Text("Last Name")
                                .font(Font.subheadline.bold())
                                .foregroundStyle(Color(hex:"#ffffff"))
                            TextField("Last Name", text: $lastName)
                                .textFieldStyle(.plain)
                    
                                .font(Font.subheadline.bold())
                                .foregroundStyle(Color(hex:"#ffffff"))
                            TextField("Email", text: $email)
                                .textFieldStyle(.plain)
                                .keyboardType(.emailAddress)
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
                    // button
                    HStack {
                        Button(action: performSignup){
                            Text("Sign Up")
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(hex:"#FE7743"))
                                .cornerRadius(10)
                            }
                        Button("Log In"){
                            
                        }
                        .foregroundStyle(Color(hex:"#FE7743"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)
                        
                    }
                    .padding()
                    .padding(.horizontal, 20)
                    Spacer()
                }
                .padding(.top, 30)
            } // zstack
        }
    }
    private func performSignup(){
        // validations
        guard !firstName.isEmpty, !lastName.isEmpty else{
            print("first and last name cannot be empty")
            return
        }
        guard !email.isEmpty, email.contains("@") else {
            print("invalid email")
            return
        }
        guard password.count >= 6 else {
            print("password must be at least 6 characters")
            return
        }
        // create a new user model
        let user = User(
            firstName: firstName,
            lastName: lastName,
            email: email,
            password: password)
        
        
        // save the model
        modelContext.insert(user)
        do {
            try modelContext.save()
            print("user saved")
            
            // send the user back
            userId = user.id.uuidString
            isLoggedIn = true
            
        } catch {
            print("Error saving user: \(error)")
        }
        
        // send the user back || login in the user
    }
    
}

    

#Preview {
    SignupView()
}
