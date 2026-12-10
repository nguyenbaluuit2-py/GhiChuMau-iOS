import SwiftUI

struct NotesCalendarView: View {
    @EnvironmentObject private var store: NotesStore
    @State private var displayMonth = Date()
    @State private var selectedDate = Date()
    @State private var openedNote: MemoNote?
    @State private var showAuthError = false
    @AppStorage("uiTextScale") private var uiTextScale = 1.0
    private var factor: CGFloat { GCMDesign.textScale(uiTextScale) }

    private let calendar = Calendar.current
    private let weekDays = ["T2", "T3", "T4", "T5", "T6", "T7", "CN"]

    private var monthDays: [Date?] {
        guard let interval = calendar.dateInterval(of: .month, for: displayMonth),
              let count = calendar.range(of: .day, in: .month, for: displayMonth)?.count else { return [] }
        let first = interval.start
        let weekday = calendar.component(.weekday, from: first)
        let mondayOffset = (weekday + 5) % 7
        let leading: [Date?] = Array(repeating: nil, count: mondayOffset)
        let dates: [Date?] = (0..<count).map { calendar.date(byAdding: .day, value: $0, to: first) }
        return leading + dates
    }

    private var selectedNotes: [MemoNote] {
        store.notes.filter { note in
            guard note.deletedAt == nil && !note.isArchived else { return false }
            let associatedDate = note.reminderAt ?? note.createdAt
            return calendar.isDate(associatedDate, inSameDayAs: selectedDate)
        }
        .sorted { ($0.reminderAt ?? $0.createdAt) < ($1.reminderAt ?? $1.createdAt) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        GCMIconAction(symbol: "chevron.left", label: "Tháng trước") {
                            changeMonth(-1)
                        }
                        Spacer()
                        Text(displayMonth.formatted(.dateTime.month(.wide).year()).capitalized)
                            .font(GCMDesign.sectionTitle(factor))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Spacer()
                        GCMIconAction(symbol: "chevron.right", label: "Tháng sau") {
                            changeMonth(1)
                        }
                    }
                    .padding(.horizontal, 4)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: 7), spacing: 9) {
                        ForEach(weekDays, id: \.self) { day in
                            Text(day).font(.system(size: 12 * factor, weight: .bold)).foregroundStyle(.secondary)
                        }
                        ForEach(monthDays.indices, id: \.self) { index in
                            if let date = monthDays[index] {
                                dayButton(date)
                            } else {
                                Color.clear.frame(height: 48)
                            }
                        }
                    }
                    .padding(14)
                    .background(GCMDesign.surface,
                                in: RoundedRectangle(cornerRadius: GCMDesign.cardRadius))

                    HStack(spacing: 7) {
                        Circle()
                            .fill(.orange)
                            .frame(width: 6, height: 6)
                        Text("Dấu chấm: ngày có ghi chú hoặc nhắc nhở")
                            .font(.system(size: 12 * factor))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.leading, 5)

                    HStack {
                        Text(selectedDate.formatted(.dateTime.weekday(.wide).day().month()))
                            .font(GCMDesign.sectionTitle(factor))
                        Spacer()
                        Button("Hôm nay") {
                            selectedDate = Date()
                            displayMonth = Date()
                        }
                        .frame(minHeight: 44)
                    }
                    .padding(.top, 10)

                    if selectedNotes.isEmpty {
                        GCMEmptyMessage(symbol: "calendar.badge.exclamationmark",
                                        title: "Không có ghi chú trong ngày này",
                                        detail: "Chọn ngày khác để xem ghi chú hoặc lời nhắc.")
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(selectedNotes) { note in
                                Button { open(note) } label: {
                                    NoteCardView(note: note, compact: true,
                                                 labelName: store.labels.first(where: { $0.id == note.labelID })?.name)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(GCMDesign.pageInset)
            }
            .background(GCMDesign.canvas)
            .tint(GCMDesign.accent)
            .navigationTitle("Lịch ghi chú")
            .sheet(item: $openedNote) { note in
                NoteEditorView(note: note)
                    .environmentObject(store)
            }
            .alert("Không thể mở khóa", isPresented: $showAuthError) {
                Button("Đóng", role: .cancel) { }
            } message: {
                Text("Hãy xác thực bằng Face ID hoặc mật mã iPhone để xem ghi chú này.")
            }
        }
    }

    private func dayButton(_ date: Date) -> some View {
        let selected = calendar.isDate(date, inSameDayAs: selectedDate)
        let today = calendar.isDateInToday(date)
        let hasNote = store.notes.contains { note in
            note.deletedAt == nil && !note.isArchived &&
            calendar.isDate(note.reminderAt ?? note.createdAt, inSameDayAs: date)
        }
        return Button { selectedDate = date } label: {
            VStack(spacing: 3) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.system(size: 14 * factor, weight: selected || today ? .bold : .regular))
                    .foregroundStyle(selected ? .white : .primary)
                Circle()
                    .fill(hasNote ? (selected ? Color.white : Color.orange) : .clear)
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(selected ? GCMDesign.accent : (today ? GCMDesign.accent.opacity(0.10) : .clear),
                        in: RoundedRectangle(cornerRadius: 13))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(date.formatted(.dateTime.weekday(.wide).day().month().year()))
        .accessibilityValue("\(hasNote ? "Có ghi chú hoặc nhắc nhở. " : "")\(selected ? "Đang chọn. " : "")\(today ? "Hôm nay." : "")")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func open(_ note: MemoNote) {
        guard note.isLocked else { openedNote = note; return }
        NoteAccess.authenticate(reason: "Xác thực để xem ghi chú đã khóa") { success in
            if success { openedNote = note }
            else { showAuthError = true }
        }
    }

    private func changeMonth(_ amount: Int) {
        if let month = calendar.date(byAdding: .month, value: amount, to: displayMonth) {
            displayMonth = month
            selectedDate = calendar.dateInterval(of: .month, for: month)?.start ?? month
        }
    }
}
