//
//  LoadingScreenView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/23/26.
//

import SwiftUI

struct LoadingScreenView: View {
    
    @Environment(AuthManager.self) private var authManager
    
    @State private var displayedProgress: Double = 0.0
    
    var body: some View {
        ZStack {
            ConstantValues.primaryColor
                .ignoresSafeArea()
            VStack(spacing: 0){
                Spacer()
                
                VStack(spacing: 16) {
                    
                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 100, height: 100)
                        .overlay {
                            Image(systemName: "receipt.fill")
                                .font(.system(size: 44, weight: .semibold))
                                .foregroundStyle(Color.white)
                        }
                    
                    Text("SplitSnap")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white)
                    
                    Text("Split bills, not friendships")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.75))
                }
                
                Spacer()
                VStack(spacing: 14) {
                    Text(authManager.launchStatus)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.85))
                        .animation(.easeInOut(duration: 0.3), value: authManager.launchStatus)
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.25))
                                .frame(height: 5)
                            
                            Capsule()
                                .fill(Color.white)
                                .frame(width: geo.size.width * displayedProgress, height: 5)
                                .animation(.spring(response: 0.45, dampingFraction: 0.8), value: displayedProgress)
                        }
                    }
                    .frame(height: 6)
                }
                .padding(.horizontal, 44)
                .padding(.bottom, 60)
            }
        }
        .onChange(of: authManager.launchProgress) { _, newValue in
            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                displayedProgress = newValue
            }
        }
        .onAppear {
            displayedProgress = authManager.launchProgress
        }
    }
}
