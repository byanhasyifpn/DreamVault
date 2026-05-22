//
//  HapticService.swift
//  DreamVault
//
//  Created by Byan Hasyif on 22/05/26.
//

import UIKit

final class HapticService {

    static func notifySuccess() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

