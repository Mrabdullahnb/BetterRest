//
//  ContentView.swift
//  BetterRest
//
//  Created by Abdullah Butt on 26/04/2026.
//

import SwiftUI
import CoreML

struct ContentView: View {
    @State private var sleepAmount = 8.0
    @State private var wakeUpTime = defaultWakeUpTime
    @State private var coffeeAmount = 1
    
    static var defaultWakeUpTime: Date {
        var components = DateComponents()
        components.hour = 7
        components.minute = 0
        return Calendar.current.date(from: components) ?? .now
    }
    
    // calculates automatically whenever anything changes ✅
    var calculatedBedtime: String {
        do {
            let config = MLModelConfiguration()
            let model = try SleepCalculator(configuration: config)
            let components = Calendar.current.dateComponents([.hour, .minute], from: wakeUpTime)
            let hour = (components.hour ?? 0) * 60 * 60
            let minute = (components.minute ?? 0) * 60
            let prediction = try model.prediction(wake: Double(hour + minute), estimatedSleep: sleepAmount, coffee: Double(coffeeAmount))
            let sleepTime = wakeUpTime - prediction.actualSleep
            return sleepTime.formatted(date: .omitted, time: .shortened)
        } catch {
            return "Error calculating bedtime"
        }
    }

    var body: some View {
        ZStack{
            Color.indigo.ignoresSafeArea()
            NavigationStack {
                Form {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("When do you want to Wake up?")
                            .font(.headline)
                        DatePicker("Please enter a time", selection: $wakeUpTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Desired Amount of Sleep")
                            .font(.headline)
                        Stepper("\(sleepAmount.formatted()) hours", value: $sleepAmount, in: 4...12, step: 0.25)
                    }
                    
                    VStack(alignment: .leading, spacing: 0) {
                        Text("How many cups of coffee do you drink?")
                            .font(.headline)
                        Picker("Number of Cups", selection: $coffeeAmount) {
                            ForEach(1..<21) { number in
                                Text("^[\(number) cups](inflect: true)")
                                    .tag(number)
                            }
                        }
                    }
                    
                   
                    Section("Your recommended bedtime") {
                        Text(calculatedBedtime)
                            .font(.largeTitle.bold())
                            .foregroundStyle(.indigo)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
                
                .navigationTitle("Better Rest")
            }
        }
    }
}

#Preview {
    ContentView()
}

