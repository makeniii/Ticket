//
//  Helpers.swift
//  Ticket
//
//  Created by Adam Rabiya on 6/4/2026.
//

import Foundation

class CustomDateFormatter {
    let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter
    }()
}

extension Int {
    var moneyFormatted: String {
        return "$" + self.formatted(
            .number
                .grouping(.automatic)
        )
    }
}

extension String {
    var parsedDate: Date? {
        let cleaned = self.replacing(#/(\d+)(st|nd|rd|th)/#) { match in
            String(match.output.1)
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE MMMM d yyyy"
        return formatter.date(from: cleaned)
    }
}
