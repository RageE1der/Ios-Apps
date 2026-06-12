//
//  Login.swift
//  Pokédex
//
//  Created by Kush Patel on 3/24/26.
//

import SwiftUI

struct LoginView: View {
    
    @Environment(NetworkManager.self) private var networkManager
    @Environment(AuthManager.self) private var authManager
    
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showSingup = false
    
    var body: some View {
        ZStack{
            Color(.blue).opacity(0.05)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 20){
                Image("PokemonBall")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                    .frame(maxWidth: .infinity)

                Text("Pokédex")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .frame(maxWidth: .infinity)
                
                
                Text("Sign in to continue")
                    .font(.system(size: 16, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .foregroundColor(Color.gray)
                
                TextField("Email", text: $email)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 30)
                
                SecureField("Password", text: $password)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
                    //.textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 30)
                
                
                Button(action: login){
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.gray.opacity(0.25))
                        .frame(maxWidth: .infinity)
                        .frame( height: 50)
                        .overlay{
                            HStack{
                                if isLoading{
                                    ProgressView()
                                    //.tint()
                                } else{
                                    Text("Log in")
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                        .padding(.horizontal, 30)
                }
                .disabled(isLoading || email.isEmpty || password.isEmpty)
                
                Button {
                    showSingup = true
                } label: {
                    HStack(spacing: 4){
                        Text("Don't have an account?")
                        Text("Sign Up")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.blue)
                    .font(.system(size: 16, weight: .light, design: .rounded))
                    .frame(maxWidth: .infinity)
                }
            }
            .alert("Error", isPresented: $showError){
                Button("OK") {showError = false}
            } message: {
                Text(errorMessage)
            }
            .sheet(isPresented: $showSingup) {
                SignupView()
            }
            .padding(.bottom, 250)

            
        }
    }
        
    private func login(){
        Task{
            do {
                let response = try await networkManager.login(email: email, password: password)
                authManager.setUser(email: email, response.accessToken)
            } catch {
                print("error login")
            }
        }
    }

}




#Preview {
    LoginView()
        .environment(AuthManager())
        .environment(NetworkManager())
}

