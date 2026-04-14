//
//  LoginView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/12/26.
//
import SwiftUI
 
struct LoginView: View {
    @State private var password: String = ""
    @State private var email: String = ""
    @State private var showSignup: Bool = false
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
                            .padding()
                            .foregroundStyle(Color(hex:"#ffffff"))
                            .background(.white.opacity(0.8))
                            .cornerRadius(8)
                            .autocapitalization(.none)
                        
                        Text("Enter your Password")
                            .font(Font.subheadline.bold())
                            .foregroundStyle(Color(hex:"#D7D7D7"))
                        SecureField("Password", text: $password)
                            .font(.subheadline)
                            .foregroundStyle(Color(hex:"#D7D7D7"))
                            .padding()
                            .background(.white.opacity(0.9))
                            .cornerRadius(8)
                    }
                    .padding()
                    HStack {
                        Button(action: { showSignup = true}){
                            Text("Log In")
                                .foregroundStyle(Color.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(hex: "#FE7743"))
                                .cornerRadius(10)
                                
                            
                            
                        }
                        
                        Button("Sign Up"){}
                            //Text("Create an Account")
                                .foregroundStyle(Color(hex:"#828282"))
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .cornerRadius(10)
                                
                        
                        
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
