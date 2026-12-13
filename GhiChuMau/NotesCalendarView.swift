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

    // Precompute day numbers that have notes/reminders in the visible month (avoids O(31 * N) scan).
    private var noteDaysInDisplayedMonth: Set<Int> {
        let monthComponents = calendar.dateComponents([.year, .month], from: displayMonth)
        var days = Set<Int>()
        for note in store.notes where note.deletedAt == nil && !note.isArchived {
            let date = note.reminderAt ?? note.createdAt
            let comps = calendar.dateComponents([.year, .month, .day], from: date)
            if comps.year == monthComponents.year && comps.month == monthComponents.month, let day = comps.day {
                days.insert(day)
            }
        }
        return days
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
            let activeDays = noteDaysInDisplayedMonth
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        GCMIconAction(symbol: "chevron.left", label: "Tháng trước") {
                            changeMonth(-1)
                        }
                        Spacer()
                        Text(NoteDateText.monthYear(displayMonth))
                            .font(GCMDesign.sectionTitle(min(factor, 1.3)))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Spacer()
                        GCMIconAction(symbol: "chevron.right", label: "Tháng sau") {
                            changeMonth(1)
                        }
                    }
                    .padding(.horizontal, 4)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: 7), spacing: 8) {
                        ForEach(weekDays, id: \.self) { day in
                            Text(day)
                                .font(.system(size: 12 * min(factor, 1.25), weight: .bold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .foregroundStyle(.secondary)
                        }
                        ForEach(monthDays.indices, id: \.self) { index in
                            if let date = monthDays[index] {
                                dayButton(date, hasNote: activeDays.contains(calendar.component(.day, from: date)))
                            } else {
                                Color.clear.frame(height: 46)
                            }
                        }
                    }
                    .padding(14)
                    .background(GCMDesign.surface,
                                in: RoundedRectangle(cornerRadius: GCMDesign.cardRadius, style: .continuous))

                    HStack(spacing: 7) {
                        Circle()
                            .fill(.orange)
                            .frame(width: 6, height: 6)
                        Text("Dấu chấm: ngày có ghi chú hoặc nhắc nhở")
                            .font(.system(size: 12 * min(factor, 1.25)))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.leading, 5)

                    HStack {
                        Text(NoteDateText.fullDay(selectedDate))
                            .font(GCMDesign.sectionTitle(min(factor, 1.3)))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Spacer()
                        Button("Hôm nay") {
                            selectedDate = Date()
                            displayMonth = Date()
                        }
                        .font(.system(size: 14 * min(factor, 1.25), weight: .semibold))
                        .frame(minHeight: 44)
                    }
                    .padding(.top, 6)

                    if selectedNotes.isEmpty {
                        GCMEmptyMessage(symbol: "calendar.badge.exclamationmark",
                                        title: "Không có ghi chú trong ngày này",
                                        detail: "Chọn ngày khác hoặc nhấn dấu + để thêm ghi chú.")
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
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        createNoteForSelectedDate()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 21, weight: .semibold))
                    }
                    .accessibilityLabel("Thêm ghi chú cho ngày đang chọn")
                }
            }
            .sheet(item: $openedNote) { note in
                NoteEditorView(note: note, isNew: store.find(note.id) == nil)
                    .environmentObject(store)
            }
            .alert("Không thể mở khóa", isPresented: $showAuthError) {
                Button("Đóng", role: .cancel) { }
            } message: {
                Text("Hãy xác thực bằng Face ID hoặc mật mã iPhone để xem ghi chú này.")
            }
        }
    }

    private func dayButton(_ date: Date, hasNote: Bool) -> some View {
        let selected = calendar.isDate(date, inSameDayAs: selectedDate)
        let today = calendar.isDateInToday(date)
        return Button { selectedDate = date } label: {
            VStack(spacing: 3) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.system(size: 14 * min(factor, 1.25), weight: selected || today ? .bold : .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .foregroundStyle(selected ? .white : .primary)
                Circle()
                    .fill(hasNote ? (selected ? Color.white : Color.orange) : .clear)
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(selected ? GCMDesign.accent : (today ? GCMDesign.accent.opacity(0.12) : .clear),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(NoteDateText.fullDay(date))
        .accessibilityValue("\(hasNote ? "Có ghi chú hoặc nhắc nhở. " : "")\(selected ? "Đang chọn. " : "")\(today ? "Hôm nay." : "")")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func createNoteForSelectedDate() {
        var reminder: Date? = nil
        if !calendar.isDateInToday(selectedDate), selectedDate > Date() {
            reminder = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        }
        openedNote = store.create(kind: .text, reminderAt: reminder)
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
