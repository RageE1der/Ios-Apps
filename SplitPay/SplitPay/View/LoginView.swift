//
//  LoginView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/1/26.
//

import SwiftUI

struct LoginView:View {
    
    @Environment(AuthManager.self) private var authManager
    
    @State private var email = ""
    @State private var password = ""
    @State private var showError = false
    @State private var showSingup = false
    
    @State private var showEmailView = false
    
    var body: some View {
       
        
        ZStack(alignment: .top){
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            VStack{
                VStack(alignment: .center, spacing: 5){
                    Image(systemName: "receipt")
                        .font(.system(size: 75, weight: .medium))
                        .padding(.bottom, 7)
                    
                    Text("SplitPay")
                        .font(.title.bold())
                    
                    Text("Simplify your shared expenses")
                        .font(.subheadline)
                        .foregroundStyle(ConstantValues.subheaderColor)
                    
                }
                .padding(.top, 52)
                .padding(.bottom, 15)
                
                VStack(alignment: .leading, spacing: 15){
                    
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
                        HStack{
                            TextView(value: "Password")
                            
                            Spacer()
                            Button("Forgot Password?") {
                                showEmailView = true
                            }
                            .font(.footnote)
                            .foregroundStyle(.primary)
                            
                            
                        }
                        
                        
                        SecureField("Password", text: $password)
                            .textFieldStyle(.plain)
                            .padding()
                            .background(ConstantValues.whiteColor)
                            .cornerRadius(15)
                            .autocorrectionDisabled()
                        
                    }
                    .padding(.bottom , 20)
                    
                    
                    Button(action: {
                        Task{
                            await authManager.singin(email: email, password: password)
                            if authManager.errorMessage != nil {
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
                                        Text("Log in")
                                            .foregroundColor(ConstantValues.whiteColor)
                                            .fontWeight(.semibold)
                                    }
                                }
                            }
                    }
                    .disabled(authManager.isLoading || email.isEmpty || password.isEmpty)
                    
//                    AppeNGoogleButtonView()
                    
                    Button {
                       showSingup = true
                   } label: {
                       HStack(spacing: 4){
                           Text("Don't have an account?")
                               .font(.subheadline)
                               .kerning(0.3)
                           Text("Sign Up")
                               .font(.system(size: 16, weight: .bold, design: .rounded))
                               .kerning(0.5)
                       }
                       .foregroundColor(ConstantValues.textBlackColor)
                       .font(.system(size: 16, weight: .light, design: .rounded))
                       .frame(maxWidth: .infinity)
                   }
                    
                   
                }
                .padding(.horizontal, 35)
                
                
            }
        
        }
        .sheet(isPresented: $showSingup) {
            SignupView()
        }
        .sheet(isPresented: $showEmailView) {
            EmailView()
                
        }
        .alert("Login Failed", isPresented: $showError) {
            Button("Try Again", role: .cancel) {
                authManager.errorMessage = nil
            }
        } message: {
            Text("The email or password you entered is incorrect. Please try again.")
        }
    }
}

struct EmailView: View {
    
    @Environment(AuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss
 
    @State private var email = ""
    @State private var showEmailSentAlert = false
    @State private var showErrorAlert = false

    
    var body: some View {
        ZStack {
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 20){
                
                Text("Enter your email address and we'll send you a link to reset your password.")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(ConstantValues.textGrayColor)
                    .padding(.top, 8)
                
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
                Spacer()
                
                Button(action: {
                    Task {
                        await authManager.sendPasswordResetEmail(email: email)
                        if authManager.passwordResetError != nil {
                            showErrorAlert = true
                        } else {
                            showEmailSentAlert = true
                        }
                    }
                }) {
                    RectangleShapeView(heightValue: 50, fillValue: ConstantValues.textBlackColor)
                        .overlay {
                            Text("Send Reset Link")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(ConstantValues.whiteColor)
                        }
                }
                .disabled(email.isEmpty)
                .padding(.bottom, 20)
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 20)
            
            .alert("Check Your Email", isPresented: $showEmailSentAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text("We sent a password reset link to \(email). Tap the link to choose a new password.")
            }
            .alert("Failed to Send Email", isPresented: $showErrorAlert) {
                Button("Try Again", role: .cancel) {
                    authManager.passwordResetError = nil
                }
            } message: {
                Text(authManager.passwordResetError ?? "Something went wrong. Please try again.")
            }
            
        }
    }
}


#Preview{
    LoginView()
}




