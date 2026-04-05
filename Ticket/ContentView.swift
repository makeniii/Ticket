//
//  ContentView.swift
//  Ticket
//
//  Created by Adam Rabiya on 5/4/2026.
//

internal import Combine
import SwiftUI

struct ContentView: View {
    let parser: HTMLParser

    @State var powerball: Powerball
    @State private var coolDownTimer: Int = 0
    @State private var jackpot: Int = 0
    @State private var submittedJackpot: Int = 0
    @State private var latestJackpot: Int = 0
    @State private var isFetchingLatest: Bool = false
    @State private var notifyMe: Bool = false
    @State private var jackpotText: String = ""
    @FocusState private var isJackpotFocused: Bool

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var frequencyWeeks: String {
        guard submittedJackpot > 0 else { return "0" }
        return powerball.calculateJackpotWeeklyFrequency(submittedJackpot)
    }

    private var jackpotValue: Int {
        Int(jackpotText.filter { $0.isNumber }) ?? 0
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 24) {

                // Section 1: Live & Target Jackpot
                VStack(spacing: 12) {
                    // Latest Jackpot
                    HStack(spacing: 12) {
                        Image(systemName: "network")
                            .imageScale(.large)
                            .foregroundStyle(.blue)
                            .frame(width: 32)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Latest Jackpot")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(
                                powerball.getLatestJackpot().map {
                                    $0.moneyFormatted
                                } ?? "Unknown"
                            )
                            .font(.body.bold())
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            if coolDownTimer > 0 {
                                Text("\(coolDownTimer)s")
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary)
                            }

                            Button {
                                isFetchingLatest = true
                                DispatchQueue.global().async {
                                    let latest = parser.getLatestJackpot()
                                    DispatchQueue.main.async {
                                        powerball.updateLatestJackpot(latest)
                                        coolDownTimer = 60
                                        isFetchingLatest = false
                                    }
                                }
                            } label: {
                                if isFetchingLatest {
                                    ProgressView()
                                } else {
                                    Image(systemName: "arrow.clockwise")
                                        .foregroundStyle(
                                            coolDownTimer > 0 ? .gray : .blue
                                        )
                                }
                            }
                            .disabled(coolDownTimer > 0 || isFetchingLatest)
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)

                    // Target Jackpot Input
                    HStack(spacing: 12) {
                        Image(systemName: "dollarsign.arrow.circlepath")
                            .imageScale(.large)
                            .foregroundStyle(.blue)
                            .frame(width: 32)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Target Jackpot")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            HStack(spacing: 2) {
                                Text("$")
                                    .font(.body.bold())
                                    .foregroundStyle(.primary)
                                TextField("30,000,000", text: $jackpotText)
                                    .keyboardType(.numberPad)
                                    .autocorrectionDisabled(true)
                                    .font(.body.bold())
                                    .focused($isJackpotFocused)
                                    .onChange(of: jackpotText) { _, newValue in
                                        let digits = newValue.filter { $0.isNumber }
                                        if let number = Int(digits) {
                                            let formatter = NumberFormatter()
                                            formatter.numberStyle = .decimal
                                            jackpotText = formatter.string(from: NSNumber(value: number)) ?? digits
                                        } else {
                                            jackpotText = digits
                                        }
                                    }
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                }

                Divider()

                // Section 2: Calculate Frequency
                VStack(spacing: 12) {
                    Text("Frequency Calculator")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // Submit Button
                    Button {
                        submittedJackpot = jackpotValue
                        isJackpotFocused = false
                    } label: {
                        Text("Calculate Frequency")
                            .font(.body.bold())
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                jackpotValue > 0 ? Color.blue : Color.gray
                            )
                            .cornerRadius(16)
                    }
                    .disabled(jackpotValue <= 0)

                    // Frequency Result
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.2.circlepath.circle")
                            .imageScale(.large)
                            .foregroundStyle(
                                submittedJackpot > 0 ? .blue : .gray
                            )
                            .frame(width: 32)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Jackpot Frequency")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(
                                submittedJackpot > 0
                                    ? "Every \(frequencyWeeks) weeks for \(submittedJackpot.moneyFormatted)+"
                                    : "Press calculate to see frequency"
                            )
                            .font(.body.bold())
                            .foregroundStyle(
                                submittedJackpot > 0 ? .primary : .secondary
                            )
                        }

                        Spacer()
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                }

                Divider()

                // Section 3: Notifications
                VStack(spacing: 12) {
                    Text("Notifications")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 12) {
                        Image(systemName: notifyMe ? "bell.fill" : "bell")
                            .imageScale(.large)
                            .foregroundStyle(notifyMe ? .blue : .gray)
                            .frame(width: 32)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Notify Me")
                                .font(.body.bold())
                            Text(
                                notifyMe
                                    ? "You'll be notified when the jackpot is hit"
                                    : "Get notified when the jackpot is reached"
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Toggle("", isOn: $notifyMe)
                            .labelsHidden()
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                }

                Spacer()
            }
            .padding()
            .onReceive(timer) { _ in
                if coolDownTimer > 0 {
                    coolDownTimer -= 1
                }
            }
        }
    }
}

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

#Preview {
    let parser = HTMLParser()
    let years = parser.parse()
    let draws = parser.getPowerballDraws(years: years)
    let powerball = Powerball(draws: draws)

    ContentView(parser: parser, powerball: powerball)
}
