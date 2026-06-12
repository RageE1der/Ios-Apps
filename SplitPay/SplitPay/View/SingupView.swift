//
//  Singup.swift
//  SplitPay
//
//  Created by Kush Patel on 4/1/26.
//

import SwiftUI

struct SignupView: View {
   
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthManager.self) private var authManager
    
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showError = false
    @State private var userName = ""
    @State private var verificationAlert = false
    
    
    var body: some View {
        ZStack{
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            
            VStack(alignment: .leading, spacing: 20){
                               
                VStack(alignment: .center, spacing: 5){
                    Text("Create Account")
                        .font(.system(.largeTitle, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .foregroundColor(ConstantValues.textBlackColor)
                    
                    Text("Join SplitPay and simplify shared expenses")
                        .font(.subheadline)
                        .foregroundStyle(ConstantValues.subheaderColor)
                    
                }
                .padding(.top, 52)
                .padding(.bottom, 15)
                
                VStack(alignment: .leading, spacing: 10){
                    TextView(value: "Full Name")
                        
                    TextField("John Doe", text: $userName)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(ConstantValues.whiteColor)
                        .cornerRadius(15)
                        .textInputAutocapitalization(.words)
                        .keyboardType(.default)
                        .autocorrectionDisabled()
                    
                }
                
                
                VStack(alignment: .leading, spacing: 10){
                    TextView(value: "Email")
                        
                    TextField("Email", text: $email)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(ConstantValues.whiteColor)
                        .cornerRadius(15)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                    
                }
                
                VStack(alignment: .leading, spacing: 10){
                    
                    TextView(value: "Password")

                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(ConstantValues.whiteColor)
                        .cornerRadius(15)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                
                    
                    TextView(value: "Confirm Password")
                    
                    SecureField("Confirm Password", text: $confirmPassword)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(ConstantValues.whiteColor)
                        .cornerRadius(15)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                }
                
                if !password.isEmpty && !confirmPassword.isEmpty {
                    PasswordRequirementsView(
                        password: password,
                        confirmPassword: confirmPassword,
                        passwordRequirmentLabels: authManager.passwordRequirmentLabels,
                        regexPattern: authManager.regexPattern,
                    )
                }
                
               
                
                Button(action: {
                    Task{
                        await authManager.singup(email: email, password: password, name: userName)
                        if authManager.errorMessage == nil {
                            email = ""
                            password = ""
                            confirmPassword = ""
                            userName = ""
                            verificationAlert = true
                        }
                        else if authManager.errorMessage != nil {
                            showError = true
                        }
                    }
                })
                {

                    RectangleShapeView(heightValue: 50, fillValue: ConstantValues.textBlackColor)
                        .overlay{
                            HStack{
                                if authManager.isLoading{
                                    ProgressView()
                                    //.tint()
                                } else{
                                    Text("Singup")
                                        .foregroundColor(ConstantValues.whiteColor)
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                        
                }
                .disabled(authManager.isLoading || email.isEmpty || userName.isEmpty ||
                          password.isEmpty || confirmPassword.isEmpty ||
                          password != confirmPassword || !authManager.ValidatePassword(password) ||  !authManager.ValidatePassword(confirmPassword))
                
//                AppeNGoogleButtonView()
            }
            .padding(.horizontal, 30)
           
            
        }
        .alert("Verift your Email", isPresented: $verificationAlert){
            Button("OK"){
                dismiss()
            }
        }message: {
            Text("A verification link has been sent to your email. Please check your inbox, spam, and junk folders to verify your account before signing in.")
        }
        .alert("Signup Failed", isPresented: $showError) {
            Button("Try Again", role: .cancel) {
                authManager.errorMessage = nil
            }
        } message: {
            Text("The email or password you entered is incorrect. Please try again.")
        }
        
    }
    
    

}


 


#Preview {
    SignupView()
        
}
