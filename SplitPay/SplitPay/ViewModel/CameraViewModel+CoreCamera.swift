//
//  AppViewModel+CoreCamera.swift
//  SplitPay
//
//  Created by Kush Patel on 4/2/26.
//

import AVFoundation

extension  CameraViewModel{
    
    var isAuthorized: Bool {
        get async {
            let status = AVCaptureDevice.authorizationStatus(for: .video)

            var isAuthorized = status == .authorized
            
            if status == .notDetermined {
                isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
            }
            
            return isAuthorized
        }
    }

    
}



