//
//  Powerball.swift
//  Ticket
//
//  Created by Adam Rabiya on 6/4/2026.
//

import Foundation

struct Powerball {
    var draws: [PowerballDraw]
    
    init(draws: [PowerballDraw]) {
        self.draws = draws
    }
    
    public func calculateJackpotFrequency(_ jackpot: Int) -> Double {
        var count = 0
        for draw in draws {
            if draw.jackpot >= jackpot {
                count += 1
            }
        }
        
        if count == 0 {
            return 0
        }
        
        return Double(count) / Double(draws.count)
    }
    
    public func calculateJackpotWeeklyFrequency(_ jackpot: Int) -> String {
        let frequncy = calculateJackpotFrequency(jackpot)
        if frequncy == 0 {
            return "0.0"
        }
        let everyXWeeks = 1.0 / frequncy
        let value = String(format: "%.1f", everyXWeeks)
        print(value)
        return value
    }
    
    public mutating func updateLatestJackpot(_ jackpot: Int) {
        let latestDraw = PowerballDraw(Date.now, jackpot)
        draws.insert(latestDraw, at: 0)
    }
    
    public func getLatestJackpot() -> Int? {
        return draws.first?.jackpot
    }
}
