//
//  ResusableView.swift
//  SplitPay
//
//  Created by Kush Patel on 4/4/26.
//


import SwiftUI


struct TextView: View {
    let value: String
    var body: some View {
        Text(value)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(ConstantValues.textBlackColor)
            .kerning(0.5)
    }
}


struct RectangleShapeView<Fill: ShapeStyle>: View {
    let heightValue: CGFloat
    let fillValue: Fill
    var horizonatalPadding: CGFloat = 20
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(fillValue)
           .frame(maxWidth: .infinity)
           .frame(height: heightValue)
           .shadow(color: Color.black.opacity(0.10), radius: 20, x: 0, y: 4)
           .padding(.horizontal, horizonatalPadding)
           
        
    }
}

struct CapsuleShapeView: View {
    let titleText: String
    let iconName: String
    
    var body: some View{
        Capsule()
            .foregroundStyle(ConstantValues.primaryColor)
            .frame(height: 55)
            .overlay{
                HStack {
                    Text(titleText)
                        .font(.system(size: 22, weight: .bold))
                    Image(systemName: iconName)
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundStyle(ConstantValues.whiteColor)
                .frame(maxWidth: .infinity)
            }
    }
    
}


struct AppeNGoogleButtonView: View {
    
    var body: some View {
        HStack(spacing: 12) {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(ConstantValues.subheaderColor)
            Text("OR CONTINUE WITH")
                .font(.caption)
                .foregroundStyle(ConstantValues.subheaderColor)
                .fixedSize()
                .kerning(0.5)
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(ConstantValues.subheaderColor)
        }
        .padding(.top, 28)


        HStack(spacing: 12){
            Button { }
            label: {
                Image("ios_light_rd_na")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 65, height: 65)

            }

            Button { }
            label: {
                Image("appleid_button")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 65, height: 65)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.bottom, 20)
    }
}


struct DetailItemRowView: View {
    let item: ReceiptItems
    let assignedItem: AssignedItem?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(ConstantValues.textBlackColor)

                    if let quantity = item.quantity {
                        Text("Qty: \(String(format: "%.2f", quantity))")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(ConstantValues.textGrayColor)
                    }
                }

                Spacer()

                Text("$\(String(format: "%.2f", item.totalprice ?? item.price ?? 0))")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(ConstantValues.textBlackColor)
            }

            if let assigned = assignedItem, !assigned.assignees.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(assigned.assignees) { user in
                            Text(user.display_name.uppercased())
                                .font(.system(size: 13, weight: .semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .foregroundStyle(ConstantValues.whiteColor)
                                .background(ConstantValues.primaryColor)
                                .clipShape(Capsule())
                        }
                    }
                }

                if let perPerson = assigned.perPerson, assigned.assignees.count > 1 {
                    Text("$\(String(format: "%.2f", perPerson)) each")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(ConstantValues.textGreenColor)
                }
            } else {
                Text("Unassigned")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(ConstantValues.textGrayColor)
            }
        }
        .padding(16)
        .background(ConstantValues.whiteColor)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct ErrorView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 40))
                .foregroundStyle(ConstantValues.errorColor)
            
            Text("Failed to load receipts")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(ConstantValues.textBlackColor)
            
            
        }
    }
}


struct ReceiptRowView: View {
    let receipt: Transaction
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(receipt.merchantName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(ConstantValues.textBlackColor)
                
                if let category = receipt.category {
                    Text(category)
                        .font(.system(size: 14))
                        .foregroundColor(ConstantValues.subheaderColor)
                }
                
                Text(receipt.formatDate)
                    .font(.system(size: 12))
                    .foregroundColor(ConstantValues.subheaderColor)
            }
            
            Spacer()
            
            Text("$\(receipt.totalAmount ?? 0.0, specifier: "%.2f")")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(ConstantValues.textBlackColor)
        }
        .padding(.horizontal, 20)
    }
}


struct StatRowView: View {
    let statValueOne: String
    let statValueTwo: String
    let statValueThree: String
    var scansLabel: String
    var totalLabel: String
    var avgLabel: String
    var headerTitle: String
    var headerSubtitle: String
    var headerIcon: String?
  
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                HStack(spacing: 8) {
                    if let icon = headerIcon {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(ConstantValues.primaryColor.opacity(0.15))
                            .frame(width: 28, height: 28)
                            .overlay {
                                Image(systemName: icon)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(ConstantValues.primaryColor)
                            }
                    }
                    Text(headerTitle)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(ConstantValues.textBlackColor)
                }
                Spacer()
                Text(headerSubtitle)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(ConstantValues.textGrayColor)
            }
            .padding(.horizontal, 20)
            HStack(spacing: 0) {
                MonthStatView(value: statValueOne, label: scansLabel)
                Divider().frame(height: 40)
                MonthStatView(value: statValueTwo, label: totalLabel)
                Divider().frame(height: 40)
                MonthStatView(value: statValueThree, label: avgLabel)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}
struct MonthStatView: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .bold))
            Text(label)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(ConstantValues.textGrayColor)
        }
        .frame(maxWidth: .infinity)
    }
}


struct PasswordRequirementsView: View {
    let password: String
    let confirmPassword: String
    let passwordRequirmentLabels: [String]
    let regexPattern: [(label: String, pattern: String)]

   var body: some View {
       VStack(alignment: .leading, spacing: 4) {
           ForEach(0..<passwordRequirmentLabels.count, id: \.self) { i in
               let verifiedPassword = (try? NSRegularExpression(pattern: regexPattern[i].pattern))
                   .map { $0.firstMatch(in: confirmPassword, range: NSRange(confirmPassword.startIndex..., in: confirmPassword)) != nil } ?? false
               HStack(spacing: 6) {
                   Image(systemName: verifiedPassword ? "checkmark.circle.fill" : "circle")
                       .font(.caption)
                       .foregroundStyle(verifiedPassword ? ConstantValues.textBlackColor : ConstantValues.subheaderColor)
                   Text(passwordRequirmentLabels[i])
                       .font(.caption)
                       .foregroundStyle(verifiedPassword ? ConstantValues.textBlackColor : ConstantValues.subheaderColor)
               }
           }
           
           if !confirmPassword.isEmpty {
               let matches = password == confirmPassword
               HStack(spacing: 6) {
                   Image(systemName: matches ? "checkmark.circle.fill" : "circle")
                       .font(.caption)
                       .foregroundStyle(matches ? ConstantValues.textBlackColor : ConstantValues.errorColor)
                   Text("Passwords match")
                       .font(.caption)
                       .foregroundStyle(matches ? ConstantValues.textBlackColor : ConstantValues.errorColor)
               }
           }
       }
       .padding(.horizontal, 4)
       .padding(.bottom, 4)
       .animation(.easeInOut(duration: 0.15), value: password)
   }
}
