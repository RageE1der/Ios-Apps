//
//  PasswordResetSheetView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/22/26.
//
import SwiftUI

struct PasswordResetView: View {
    
    var onCancel: (() -> Void)? = nil
    
    @Environment(AuthManager.self) private var authManager
    @Environment(\.dismiss) private var dismiss

    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var showError = false

    private var isValid: Bool {
        !newPassword.isEmpty &&
        newPassword == confirmPassword &&
        authManager.ValidatePassword(newPassword)
    }

    var body: some View {
        ZStack {
            Color(ConstantValues.pageBackgroundColor)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {
                Text("Choose a new password for your account.")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(ConstantValues.textGrayColor)
                    .padding(.top, 8)

                VStack(alignment: .leading, spacing: 10) {
                    TextView(value: "New Password")
                    SecureField("New password", text: $newPassword)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(ConstantValues.whiteColor)
                        .cornerRadius(15)
                        .autocorrectionDisabled()
                }

                VStack(alignment: .leading, spacing: 10) {
                    TextView(value: "Confirm Password")
                    SecureField("Re-enter new password", text: $confirmPassword)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(ConstantValues.whiteColor)
                        .cornerRadius(15)
                        .autocorrectionDisabled()
                }

                if !newPassword.isEmpty && !confirmPassword.isEmpty {
                    PasswordRequirementsView(
                        password: newPassword,
                        confirmPassword: confirmPassword,
                        passwordRequirmentLabels: authManager.passwordRequirmentLabels,
                        regexPattern: authManager.regexPattern
                    )
                }

                Spacer()

                Button(action: {
                    Task {
                        await authManager.updatePassword(newPassword)
                        if authManager.passwordResetError != nil {
                            showError = true
                        } else {
                            dismiss()
                        }
                    }
                }) {
                    RectangleShapeView(heightValue: 50, fillValue: ConstantValues.textBlackColor)
                        .overlay {
                            Group {
                                if authManager.isUpdatingPassword {
                                    ProgressView()
                                        .tint(ConstantValues.whiteColor)
                                } else {
                                    Text("Update Password")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(ConstantValues.whiteColor)
                                }
                            }
                        }
                }
                .disabled(!isValid || authManager.isUpdatingPassword)
                .padding(.bottom, 20)
            }
            .padding(.horizontal, 24)
        }
        .navigationTitle("Reset Password")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
        if let onCancel {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { onCancel() }
                    .foregroundStyle(ConstantValues.primaryColor)
                }
            }
        }
        .alert("Update Failed", isPresented: $showError) {
            Button("Try Again", role: .cancel) {
                authManager.passwordResetError = nil
            }
        } message: {
            Text(authManager.passwordResetError ?? "Something went wrong. Please try again.")
        }
    }
}

