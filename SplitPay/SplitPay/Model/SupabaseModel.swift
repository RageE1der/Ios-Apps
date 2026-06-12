//
//  SupabaseModel.swift
//  SplitPay
//
//  Created by Kush Patel on 4/3/26.
//


import Supabase
import Foundation

let client = SupabaseClient(
    supabaseURL: URL(string: "https://vzcirevtpjxlshcssujs.supabase.co")!,
    supabaseKey: "sb_publishable__mHoEbMhC_X3D5MTyKpNTg_nNWEi_3V",
    options: SupabaseClientOptions(
            auth: .init(
                emitLocalSessionAsInitialSession: true
            )
        )
    
)

