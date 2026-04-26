//
//  CalculatorView.swift
//  CrownCalc
//
//  Created by 박세진 on 4/26/26.
//

import SwiftUI

struct CalculatorView: View {
    @StateObject private var vm = CalculatorViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                // 자릿수 표시
                HStack(spacing: 4) {
                    ForEach((0..<vm.digitCount).reversed(), id: \.self) { index in
                        DigitColumnView(
                            digit: vm.engine.digit(at: index),
                            isSelected: vm.selectedDigit == index,
                            onTap: { vm.selectDigit(index) }
                        )
                    }
                }
            }
            .focusable(true)
            .digitalCrownRotation(
                $vm.crownValue,
                from: 0,
                through: 9999,
                by: 1,
                sensitivity: .medium,
                isContinuous: false,
                isHapticFeedbackEnabled: true
            )
            .digitalCrownAccessory(.hidden)
            .gesture(
                DragGesture(minimumDistance: 20)
                    .onEnded { drag in
                        let vertical = drag.translation.height
                        let horizontal = abs(drag.translation.width)
                        guard abs(vertical) > horizontal else { return }
                        vertical < 0 ? vm.bumpDigit(delta: +1) : vm.bumpDigit(delta: -1)
                    }
            )
            .onChange(of: vm.crownValue) { _, newValue in
                vm.onCrownChanged(newValue)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text(vm.acc.map { "\($0)" } ?? "---")
                        .foregroundStyle(.secondary)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        vm.showOpPicker = true
                    } label: {
                        Image(systemName: vm.pending?.iconName ?? "function")
                    }
                    .tint(.orange)
                    .confirmationDialog(
                        "연산자 선택",
                        isPresented: $vm.showOpPicker
                    ) {
                        ForEach(Op.allCases) { op in
                            Button(op.symbol) { vm.selectOp(op) }
                        }
                        Button("취소", role: .cancel) {}
                    }
                }
                
                ToolbarItem(placement: .bottomBar) {
                    HStack {
                        Button("=") { vm.evaluate() }
                            .disabled(vm.pending == nil)
                        Spacer()

                        if vm.isError {
                            Text("÷0")
                                .font(.largeTitle)
                                .foregroundStyle(.red)
                        } else {
                            Text(vm.result.map { "\($0)" } ?? "---")
                                .font(.largeTitle)
                                .monospacedDigit()
                                .foregroundStyle(vm.result == nil ? .secondary : vm.result! < 0 ? Color.orange : .primary)
                                .minimumScaleFactor(0.5)
                                .lineLimit(1)
                        }

                        Spacer()
                        Button("C") { vm.clear() }
                            .foregroundStyle(.red)
                    }
                }
            }
        }
    }
}
