import SwiftUI

enum Op: String, CaseIterable {
    case add = "+"
    case sub = "-"
    case mul = "*"
    case div = "/"
    
    var iconName: String {
        switch self {
        case .add: return "plus"
        case .sub: return "minus"
        case .mul: return "multiply"
        case .div: return "divide"
        }
    }
}

struct ContentView: View {
    // 입력(0...9999), 커서(0=ones ... 3=thousands)
    @State private var value: Int = 0
    @State private var cursor: Int = 0

    // temp/누적값 (항상 좌측상단/결과창에 표시)
    @State private var acc: Int = 0

    // 선택된 연산자 (없으면 '=' 동작 안 함)
    @State private var pending: Op? = nil

    // 연산자 선택 다이얼로그
    @State private var showOpDialog = false

    // Digital Crown이 조절하는 “현재 선택된 자리” digit (0~9)
    @State private var crownDigit: Double = 0
    
    @State private var answer = 0

    private let digitsCount = 4

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {

                // 숫자 슬롯 + 좌/우 커서 이동
                HStack(spacing: 10) {
                    Button { moveCursor(+1) }
                    label: {
                        Label("left", systemImage: "chevron.compact.left")
                            .labelStyle(.iconOnly)
                    }
                    .accessibilityLabel("Previous digit")


                    ForEach((0..<digitsCount).reversed(), id: \.self) { idx in
                        DigitColumn(
                            digit: digit(at: idx),
                            isSelected: cursor == idx,
                            onSelect: { cursor = idx },
                            onInc: { bumpDigit(at: idx, delta: +1) },
                            onDec: { bumpDigit(at: idx, delta: -1) }
                        )
                    }

                    Button { moveCursor(-1) }
                    label: {
                        Label("right", systemImage: "chevron.compact.right")
                            .labelStyle(.iconOnly)
                    }
                    .accessibilityLabel("Next digit")
                }
            }
            .focusable(true)
            .digitalCrownRotation(
                $crownDigit,
                from: 0,
                through: 9,
                by: 1,
                sensitivity: .medium,
                isContinuous: false,
                isHapticFeedbackEnabled: true
            )
            .onChange(of: cursor) { _, newCursor in
                crownDigit = Double(digit(at: newCursor))
            }
            .onChange(of: crownDigit) { _, newVal in
                setDigit(at: cursor, to: Int(newVal.rounded()))
            }
            .onAppear {
                crownDigit = Double(digit(at: cursor))
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    
                    Button {
                        showOpDialog = true
                    } label: {
                        Image(systemName: pending?.iconName ?? "function")
                        
                    }
                    .confirmationDialog(
                        "연산자 선택",
                        isPresented: $showOpDialog,
                        titleVisibility: .visible
                    ) {
                        ForEach(Op.allCases, id: \.self) { op in
                            Button(op.rawValue) {
                                pending = op
                                if acc != 0 {
                                    acc = answer % 10000
                                    answer = 0
                                    value = 0
                                } else {
                                    acc = value
                                    value = 0
                                }
                            }
                        }
                        Button("취소", role: .cancel) {}
                    }
                }
                
                // ✅ 좌측상단: 입력값이 아니라 temp(acc)만 표시(초기 0)
                
                ToolbarItem(placement: .topBarLeading) {
                    Text("\(acc)")
                        .font(.caption)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .truncationMode(.head)
                }

                ToolbarItem(placement: .bottomBar) {
                    HStack {
                        // 연산자 선택: acc/value를 건드리지 않고 pending만 세팅
                        
                        Button("=") { evaluate() }

                        Spacer()

                        // ✅ 결과창: '=' 누르기 전까지도 0, 이후엔 누적된 acc
                        Text("\(answer)")
                            .monospacedDigit()
                            .bold()
                        
                        Spacer()
                        
                        Button("C") { clearAll() }
                    }
                }
            }
        }
    }

    // MARK: - Cursor

    private func moveCursor(_ dir: Int) {
        cursor = (cursor + dir + digitsCount) % digitsCount
    }

    // MARK: - Digits

    private func place(for index: Int) -> Int {
        var p = 1
        if index > 0 {
            for _ in 0..<index { p *= 10 }
        }
        return p
    }

    private func digit(at index: Int) -> Int {
        let p = place(for: index)
        return (value / p) % 10
    }

    private func bumpDigit(at index: Int, delta: Int) {
        let p = place(for: index)
        let old = (value / p) % 10
        var new = old + delta
        new = ((new % 10) + 10) % 10
        value += (new - old) * p
    }

    private func setDigit(at index: Int, to newDigit: Int) {
        let p = place(for: index)
        let old = (value / p) % 10
        let clamped = max(0, min(newDigit, 9))
        value += (clamped - old) * p
    }

    // MARK: - Calculator flow

    private func apply(lhs: Int, op: Op, rhs: Int) -> Int {
        switch op {
        case .add: return lhs + rhs
        case .sub: return lhs - rhs
        case .mul: return lhs * rhs
        case .div: return rhs == 0 ? lhs : (lhs / rhs)
        }
    }

    /// ✅ 핵심: '='은 항상 acc = acc (pending) value 를 수행
    /// - op가 선택되지 않았으면 아무것도 안 함(요구사항)
    /// - value는 유지 → '=' 반복 시 같은 value로 계속 누적
    private func evaluate() {
        guard let op = pending else { return }
        if answer != 0 { acc = answer }
        answer = apply(lhs: acc, op: op, rhs: value) % 100000
    }

    private func clearAll() {
        value = 0
        cursor = 0
        acc = 0
        pending = nil
        crownDigit = 0
        value = 0
        answer = 0
    }
}

struct DigitColumn: View {
    let digit: Int
    let isSelected: Bool
    let onSelect: () -> Void
    let onInc: () -> Void
    let onDec: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Button { onInc() }
                label: {
                    Label("add", systemImage: isSelected ? "arrowtriangle.up.fill": "arrowtriangle.up")
                        .labelStyle(.iconOnly)
                }
                .disabled(!isSelected)
                .opacity(isSelected ? 1.0 : 0.3)

            Text("\(digit)")
                .font(.title3)
                .monospacedDigit()
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .onTapGesture { onSelect() }

            Button { onDec() }
                label: {
                    Label("add", systemImage: isSelected ? "arrowtriangle.down.fill": "arrowtriangle.down")
                        .labelStyle(.iconOnly)
                }
                .disabled(!isSelected)
                .opacity(isSelected ? 1.0 : 0.3)
        }
        .contentShape(Rectangle())
        .onTapGesture { onSelect() }
    }
}

#Preview {
    ContentView()
}
