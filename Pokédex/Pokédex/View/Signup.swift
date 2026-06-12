//
//  Signup.swift
//  Pokédex
//
//  Created by Kush Patel on 3/24/26.
//


import SwiftUI

struct SignupView: View {
    
    @Environment(NetworkManager.self) private var networkManager
    @Environment(AuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showSingup = false
    
    var body: some View {
        ZStack{
            Color(.blue).opacity(0.05)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 20){
                
                Text("Create Account")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .foregroundColor(Color.black)
                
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
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 30)
                
                SecureField("Confirm Password", text: $confirmPassword)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 30)
                
                if !password.isEmpty && !confirmPassword.isEmpty && password != confirmPassword{
                    Text("Password don't match")
                        .font(.caption)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                
                Button(action: singup){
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
                                    Text("Singup")
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                        .padding(.horizontal, 30)
                }
                .disabled(isLoading || email.isEmpty || password.isEmpty || confirmPassword.isEmpty)
                
            }
            .alert("Error", isPresented: $showError){
                Button("OK") {showError = false}
            } message: {
                Text(errorMessage)
            }
            .sheet(isPresented: $showSingup) {
                SignupView()
            }
        }
    }
    
    private var isValidForm: Bool{
        !email.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty &&
        password == confirmPassword &&
        password.count >= 6
    }
        
    private func singup(){
        Task{
            do {
                _ = try await networkManager.signup(email: email, password: password)
                dismiss()
            } catch {
                print("error to signup")
            }
        }
    }

}




#Preview {
    SignupView()
        .environment(AuthManager())
        .environment(NetworkManager())
}

