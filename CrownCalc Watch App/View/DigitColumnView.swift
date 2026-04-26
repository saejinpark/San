//
//  DigitColumnView.swift
//  CrownCalc
//
//  Created by 박세진 on 4/26/26.
//

import SwiftUI

struct DigitColumnView: View {
    let digit: Int
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Text("\(digit)")
            .font(.system(size: 36, weight: .medium, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(isSelected ? Color.primary : Color.secondary)
            .frame(width: 36, height: 48)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.primary.opacity(0.3) : Color.secondary.opacity(0.3))
            )
            .animation(.easeInOut(duration: 0.15), value: isSelected)
            .onTapGesture {
                onTap()
            }
    }
}
