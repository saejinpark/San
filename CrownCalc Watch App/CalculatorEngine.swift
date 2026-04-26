//
//  CalculatorEngine.swift
//  CrownCalc
//
//  Created by 박세진 on 4/26/26.
//

import Foundation

struct CalculatorEngine {
    private(set) var inputValue: Int = 0
    private(set) var acc: Int? = nil
    private(set) var pending: Op? = nil
    private(set) var result: Int? = nil
    private(set) var isError: Bool = false
    private(set) var lastRhs: Int? = nil

    static let inputMax = 9999
    static let resultLimit = 999_999

    // MARK: - 자릿수

    func digit(at index: Int) -> Int {
        let place = Self.place(for: index)
        return (inputValue / place) % 10
    }

    mutating func bumpDigit(at index: Int, delta: Int) {
        let place = Self.place(for: index)
        let old = (inputValue / place) % 10
        let new = ((old + delta) % 10 + 10) % 10
        inputValue += (new - old) * place
        lastRhs = nil
        isError = false
    }

    static func place(for index: Int) -> Int {
        Int(pow(10.0, Double(index)))
    }

    mutating func setValue(_ newValue: Int) {
        inputValue = newValue
        lastRhs = nil
        isError = false
    }

    // MARK: - 연산

    mutating func selectOp(_ op: Op) {
        acc = result ?? inputValue
        pending = op
        result = nil
        inputValue = 0
        lastRhs = nil
        isError = false
    }

    mutating func evaluate() {
        guard let op = pending, let lhs = acc else { return }

        // 이미 result가 있으면 (= 반복) → result를 acc로 올리고 시작
        if result != nil {
            acc = result
        }

        let rhs = lastRhs ?? inputValue
        lastRhs = rhs

        guard let currentAcc = acc else { return }

        switch op {
        case .add: result = (currentAcc + rhs).clamped(to: -Self.resultLimit...Self.resultLimit)
        case .sub: result = (currentAcc - rhs).clamped(to: -Self.resultLimit...Self.resultLimit)
        case .mul: result = (currentAcc * rhs).clamped(to: -Self.resultLimit...Self.resultLimit)
        case .div:
            guard rhs != 0 else {
                isError = true
                return
            }
            result = currentAcc / rhs
        }
    }

    // MARK: - 초기화

    mutating func clear() {
        self = CalculatorEngine()
    }

    // MARK: - 표시값

    var displayValue: Int {
        result ?? inputValue
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
