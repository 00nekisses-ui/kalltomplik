import SwiftUI

@main
struct CalcApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var display = "0"
    @State private var firstValue: Double?
    @State private var currentOp: String?
    @State private var shouldReset = false

    private let rows = [
        ["C", "±", "⌫", "/"],
        ["7", "8", "9", "*"],
        ["4", "5", "6", "-"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]

    var body: some View {
        VStack(spacing: 12) {
            Text("сделано ярошем артемом")
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 8)

            Spacer()

            Text(display)
                .font(.system(size: 56, weight: .light))
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 8)
                .padding(.bottom, 8)

            ForEach(rows, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { key in
                        Button {
                            handleTap(key)
                        } label: {
                            Text(key)
                                .font(.title2.weight(.medium))
                                .frame(maxWidth: .infinity, minHeight: 68)
                                .background(buttonColor(for: key))
                                .foregroundStyle(textColor(for: key))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }

    private func buttonColor(for key: String) -> Color {
        if ["/", "*", "-", "+", "="].contains(key) {
            return .orange
        }
        if ["C", "±", "⌫"].contains(key) {
            return Color(.systemGray4)
        }
        return Color(.systemGray6)
    }

    private func textColor(for key: String) -> Color {
        ["/", "*", "-", "+", "="].contains(key) ? .white : .primary
    }

    private func handleTap(_ key: String) {
        switch key {
        case "0"..."9":
            if shouldReset || display == "0" {
                display = key
                shouldReset = false
            } else {
                display += key
            }

        case ".":
            if shouldReset {
                display = "0."
                shouldReset = false
            } else if !display.contains(".") && display != "Ошибка" {
                display += "."
            }

        case "C":
            display = "0"
            firstValue = nil
            currentOp = nil
            shouldReset = false

        case "±":
            if let value = Double(display), value != 0 {
                display = format(-value)
            }

        case "⌫":
            if shouldReset || display == "Ошибка" {
                display = "0"
                shouldReset = false
            } else if display.count > 1 {
                display.removeLast()
                if display == "-" { display = "0" }
            } else {
                display = "0"
            }

        case "=":
            guard let a = firstValue,
                  let b = Double(display),
                  let op = currentOp else { return }
            display = calculate(a, b, op)
            firstValue = nil
            currentOp = nil
            shouldReset = true

        default:
            if let value = Double(display) {
                if let a = firstValue, let op = currentOp, !shouldReset {
                    let intermediate = calculate(a, value, op)
                    display = intermediate
                    firstValue = Double(intermediate)
                } else {
                    firstValue = value
                }
                currentOp = key
                shouldReset = true
            }
        }
    }

    private func calculate(_ a: Double, _ b: Double, _ op: String) -> String {
        let result: Double
        switch op {
        case "+":
            result = a + b
        case "-":
            result = a - b
        case "*":
            result = a * b
        case "/":
            if b == 0 { return "Ошибка" }
            result = a / b
        default:
            return format(b)
        }
        return format(result)
    }

    private func format(_ value: Double) -> String {
        if value.isNaN || value.isInfinite {
            return "Ошибка"
        }
        if value.truncatingRemainder(dividingBy: 1) == 0,
           abs(value) < Double(Int.max) {
            return String(Int(value))
        }
        return String(format: "%.8g", value)
    }
}
