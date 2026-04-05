//
//  PowerballDraw.swift
//  GoldenTicketApp
//
//  Created by Adam Rabiya on 5/4/2026.
//


import Foundation
import SwiftSoup

struct PowerballDraw {
    let drawDate: Date
    let jackpot: Int
    
    init(_ drawDate: Date, _ jackpot: Int) {
        self.drawDate = drawDate
        self.jackpot = jackpot
    }
}
