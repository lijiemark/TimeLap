//
//  Item.swift
//  TimeLap
//
//  Created by Lijie Xie on 12/26/25.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
