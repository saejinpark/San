//
//  CalculatorViewModel.swift
//  CrownCalc
//
//  Created by 박세진 on 4/26/26.
//

import Combine
import SwiftUI

@MainActor
final class CalculatorViewModel: ObservableObject {
    @Published private(set) var engine = CalculatorEngine()
    @Published var crownValue: Double = 0
    @Published var showOpPicker = false
    @Published var selectedDigit: Int = 3  // 기본값 천 자리
    private var isSelectingDigit = false
    private var lastCrownValue: Double = 0

    let digitCount = 4

    // MARK: - Computed

    var crownStep: Double {
        Double(CalculatorEngine.place(for: selectedDigit))
    }

    var displayValue: Int    { engine.displayValue }
    var acc: Int?            { engine.acc }
    var pending: Op?         { engine.pending }
    var result: Int?         { engine.result }
    var isError: Bool        { engine.isError }

    // MARK: - Crown

    func onCrownChanged(_ newValue: Double) {
        guard !isSelectingDigit else { return }
        let step = CalculatorEngine.place(for: selectedDigit)
        let currentLower = engine.inputValue % step  // 하위 자릿수 보존
        let scaledValue = Int(newValue.rounded()) * step + currentLower
        engine.setValue(scaledValue.clamped(to: 0...9999))
    }

    func selectDigit(_ index: Int) {
        isSelectingDigit = true
        selectedDigit = index
        crownValue = Double(engine.inputValue / CalculatorEngine.place(for: index))
        isSelectingDigit = false
    }

    func bumpDigit(delta: Int) {
        engine.bumpDigit(at: selectedDigit, delta: delta)
    }

    func selectOp(_ op: Op) {
        engine.selectOp(op)
        crownValue = Double(engine.inputValue)
    }

    func evaluate() {
        engine.evaluate()
    }
    
    func clear() {
        engine.clear()
        selectedDigit = 3
    }
}
