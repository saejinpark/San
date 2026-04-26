//
//  Untitled.swift
//  CrownCalc
//
//  Created by 박세진 on 4/26/26.
//

import Foundation

enum Op: String, CaseIterable, Identifiable {
    case add, sub, mul, div

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .add: return "+"
        case .sub: return "−"
        case .mul: return "×"
        case .div: return "÷"
        }
    }

    var iconName: String {
        switch self {
        case .add: return "plus"
        case .sub: return "minus"
        case .mul: return "multiply"
        case .div: return "divide"
        }
    }
}
