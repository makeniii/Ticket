//
//  TicketApp.swift
//  Ticket
//
//  Created by Adam Rabiya on 5/4/2026.
//

import SwiftUI
import SwiftSoup

@main
struct TicketApp: App {
    let powerball: Powerball
    let parser: HTMLParser
    
    init() {
        let parser = HTMLParser()
        let years = parser.parse()
        let draws = parser.getPowerballDraws(years: years)
        self.parser = parser
        self.powerball = Powerball(draws: draws)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(parser: parser, powerball: powerball)
        }
    }
}
