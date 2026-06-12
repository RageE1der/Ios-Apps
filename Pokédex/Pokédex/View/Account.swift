//
//  Account.swift
//  Pokédex
//
//  Created by Kush Patel on 3/24/26.
//

import SwiftUI

    

struct AccountView: View {
    @Environment(NetworkManager.self) private var networkManager
    @Environment(AuthManager.self) private var authManager
    
    var body: some View {
        ZStack{
            Color(.gray).opacity(0.10)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 20){
                Text("Account")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.horizontal)
                
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color.white)
                    .frame(maxWidth: .infinity)
                    .frame( height: 50)
                    .overlay{
                        HStack{
                            Text("Email")
                                .fontWeight(.semibold)
                            Spacer()
                            Text(authManager.accessEmail ??  "")
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 15)
                    }
                    .padding(.horizontal, 20)
                
                
                Button{
                    authManager.resetAuthState()
                } label: {
                    RoundedRectangle(cornerRadius: 30)
                        .fill(Color.white)
                        .frame(maxWidth: .infinity)
                        .frame( height: 50)
                        .overlay{
                            HStack(spacing: 10) {
                               Image(systemName: "rectangle.portrait.and.arrow.right")
                                   .foregroundColor(.red)
                               Text("Log Out")
                                   .foregroundColor(.red)
                               Spacer()
                           }
                            .padding(.horizontal, 15)
                        }
                        .padding(.horizontal, 20)
                }
                
                Spacer()
                
            }
            .padding(.top, 30)
            
        }
    }
}




#Preview {
    AccountView()
        .environment(AuthManager())
        .environment(NetworkManager())
}

