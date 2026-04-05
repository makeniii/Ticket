//
//  HTMLParser.swift
//  Ticket
//
//  Created by Adam Rabiya on 6/4/2026.
//

import Foundation
import SwiftSoup

struct HTMLParser {
    let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func getDocument(year: String) -> Document? {
        guard let fileURL = bundle.url(forResource: year, withExtension: "html")
        else {
            print("❌ Could not find file: \(year).html")
            return nil
        }

        guard let html = try? String(contentsOf: fileURL, encoding: .utf8),
            let document = try? SwiftSoup.parse(html)
        else {
            print("❌ Could not load file")
            return nil
        }
        return document
    }

    func getDrawRows(document: Document) -> Elements? {
        return try? document.getElementsByClass("archive-list")
    }

    func parse() -> [Elements] {
        guard
            let urls = bundle.urls(
                forResourcesWithExtension: "html",
                subdirectory: nil
            )
        else {
            print("❌ No HTML files found in bundle")
            return []
        }

        return
            urls
            .sorted { $0.lastPathComponent > $1.lastPathComponent }  // newest first
            .compactMap { url in
                guard let html = try? String(contentsOf: url, encoding: .utf8),
                    let document = try? SwiftSoup.parse(html)
                else { return nil }
                return document
            }
            .compactMap { getDrawRows(document: $0) }
    }

    func getPowerballDraws(years: [Elements]) -> [PowerballDraw] {
        var allDraws: [PowerballDraw] = []
        for year in years {
            for draw in year {
                let date =
                    (try? draw.getElementsByClass("date").last()?.text())
                    ?? "N/A"
                let rawJackpot =
                    (try? draw.getElementsByClass("jackpot").first()?.select(
                        "span"
                    )[0].text()) ?? "N/A"
                let cleaned = rawJackpot.replacingOccurrences(
                    of: "AU$",
                    with: ""
                )
                .replacingOccurrences(of: ",", with: "")
                let jackpot = Int(cleaned)!

                let powerballDraw = PowerballDraw(date.parsedDate!, jackpot)
                allDraws.append(powerballDraw)
            }
        }

        return allDraws
    }

    func getLatestDraw() -> Document? {
        guard let fileURL = URL(string: "https://www.ozlotteries.com/powerball")
        else {
            return nil
        }

        guard let html = try? String(contentsOf: fileURL, encoding: .utf8),
            let document = try? SwiftSoup.parse(html)
        else {
            print("❌ Could not load file")
            return nil
        }
        return document
    }

    func getLatestJackpot() -> Int {
        let document = getLatestDraw()!
        let jackpotText =
            (try? document.getElementsByClass("et7203u0").last()?.text()) ?? "0"
        let cleaned = jackpotText.filter { $0.isNumber }
        let jackpot = Int(cleaned)!
        print(jackpot)
        return jackpot
    }
}
