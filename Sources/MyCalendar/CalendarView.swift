import SwiftUI

struct Day: Identifiable {
    let id = UUID()
    let date: Date
    let isCurrentMonth: Bool
    let isToday: Bool
}

class CalendarModel: ObservableObject {
    @Published var currentDate: Date = Date()
    @Published var days: [Day] = []
    
    let calendar = Calendar.current
    
    init() {
        generateDays()
    }
    
    func generateDays() {
        let components = calendar.dateComponents([.year, .month], from: currentDate)
        guard let startOfMonth = calendar.date(from: components) else { return }
        
        // Match demo4: Monday is the first day of the week
        var customCalendar = calendar
        customCalendar.firstWeekday = 2 // 1 = Sun, 2 = Mon
        
        let firstWeekday = customCalendar.component(.weekday, from: startOfMonth)
        let daysFromPreviousMonth = (firstWeekday + 5) % 7
        
        guard let range = customCalendar.range(of: .day, in: .month, for: startOfMonth) else { return }
        let numDaysInMonth = range.count
        
        var generatedDays: [Day] = []
        let today = calendar.startOfDay(for: Date())
        
        for i in (0..<daysFromPreviousMonth).reversed() {
            if let date = customCalendar.date(byAdding: .day, value: -(i+1), to: startOfMonth) {
                generatedDays.append(Day(date: date, isCurrentMonth: false, isToday: customCalendar.isDate(date, inSameDayAs: today)))
            }
        }
        
        for i in 0..<numDaysInMonth {
            if let date = customCalendar.date(byAdding: .day, value: i, to: startOfMonth) {
                generatedDays.append(Day(date: date, isCurrentMonth: true, isToday: customCalendar.isDate(date, inSameDayAs: today)))
            }
        }
        
        let remainingDays = 42 - generatedDays.count
        if let endOfMonth = customCalendar.date(byAdding: .day, value: numDaysInMonth - 1, to: startOfMonth) {
            for i in 1...remainingDays {
                if let date = customCalendar.date(byAdding: .day, value: i, to: endOfMonth) {
                    generatedDays.append(Day(date: date, isCurrentMonth: false, isToday: customCalendar.isDate(date, inSameDayAs: today)))
                }
            }
        }
        
        self.days = generatedDays
    }
    
    func nextMonth() {
        if let next = calendar.date(byAdding: .month, value: 1, to: currentDate) {
            currentDate = next
            generateDays()
        }
    }
    
    func previousMonth() {
        if let prev = calendar.date(byAdding: .month, value: -1, to: currentDate) {
            currentDate = prev
            generateDays()
        }
    }
    
    var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentDate).uppercased()
    }
}

struct CalendarView: View {
    var closeAction: () -> Void
    var quitAction: () -> Void
    
    @StateObject private var model = CalendarModel()
    let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 7)
    let weekdays = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
    
    // Very dark grey-blue text to match demo4
    let textColor = Color(red: 0.1, green: 0.15, blue: 0.2)
    
    var body: some View {
        ZStack {
            // To achieve true "Glass" transparency on macOS Popovers,
            // we rely on VisualEffectView under a fully transparent background.
            VisualEffectView(material: .popover, blendingMode: .behindWindow)
                .ignoresSafeArea()
            
            // Subtle blue tint to mimic demo4's liquid feeling
            Color(red: 0.5, green: 0.7, blue: 0.9).opacity(0.15)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                
                // Top "CALENDAR" Pill Title
                Text("CALENDAR")
                    .font(.system(size: 20, weight: .semibold, design: .default))
                    .foregroundColor(textColor.opacity(0.85))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .modifier(GlassPillModifier(cornerRadius: 24))
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                
                // Main Calendar Panel
                VStack(spacing: 20) {
                    // Header (< AUGUST 2025 >)
                    HStack {
                        Button(action: { model.previousMonth() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(textColor)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .frame(width: 30, height: 30)
                        
                        Spacer()
                        
                        Text(model.monthYearString)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(textColor)
                        
                        Spacer()
                        
                        Button(action: { model.nextMonth() }) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(textColor)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .frame(width: 30, height: 30)
                    }
                    .padding(.horizontal, 8)
                    
                    // Weekdays Header
                    HStack(spacing: 4) {
                        ForEach(weekdays, id: \.self) { day in
                            Text(day)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(textColor.opacity(0.9))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 4)
                    
                    // Calendar Grid
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(model.days) { day in
                            DayCell(day: day, textColor: textColor)
                        }
                    }
                    .padding(.horizontal, 4)
                }
                .padding(24)
                .modifier(GlassPanelModifier(cornerRadius: 32)) // Huge glossy panel
                .padding(.horizontal, 16)
                
                // Bottom Buttons (Close & Quit) styled like pills
                HStack(spacing: 16) {
                    Button(action: closeAction) {
                        Text("Hide Panel")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(textColor)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                    .modifier(GlassPillModifier(cornerRadius: 24))
                    
                    Button(action: quitAction) {
                        Text("Quit App")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(textColor)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                    .modifier(GlassPillModifier(cornerRadius: 24))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
                
            }
            
            // Scatter decorative water droplets
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                
                WaterDrop(size: 8).offset(x: w * 0.15, y: h * 0.25)
                WaterDrop(size: 14).offset(x: w * 0.82, y: h * 0.32)
                WaterDrop(size: 6).offset(x: w * 0.2, y: h * 0.60)
                WaterDrop(size: 18).offset(x: w * 0.78, y: h * 0.68)
                WaterDrop(size: 10).offset(x: w * 0.55, y: h * 0.85)
            }
        }
        .frame(width: 420, height: 600) // Much larger to ensure everything fits without cutting
    }
}

// Visual cell for each day
struct DayCell: View {
    let day: Day
    let textColor: Color
    
    var body: some View {
        let dayNumber = Calendar.current.component(.day, from: day.date)
        
        Text("\(dayNumber)")
            .font(.system(size: 18, weight: day.isToday ? .semibold : .regular))
            .foregroundColor(
                day.isToday ? .white :
                    (day.isCurrentMonth ? textColor.opacity(0.85) : textColor.opacity(0.35))
            )
            .frame(width: 42, height: 38)
            .background(
                Group {
                    if day.isToday {
                        // Demo4 Selected Day: Deep Navy/Black jewel
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.05, green: 0.08, blue: 0.15),
                                        Color(red: 0.1, green: 0.15, blue: 0.25)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            // Outer drop shadow to make it pop
                            .shadow(color: Color.black.opacity(0.4), radius: 6, x: 0, y: 6)
                            // Strong white rim light at the top edge
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.white.opacity(0.8),
                                                Color.white.opacity(0.1),
                                                Color.clear
                                            ]),
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                        lineWidth: 1.5
                                    )
                            )
                            // Soft blue inner glow at the bottom
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(
                                        RadialGradient(
                                            gradient: Gradient(colors: [Color.blue.opacity(0.5), .clear]),
                                            center: .bottom,
                                            startRadius: 0,
                                            endRadius: 25
                                        )
                                    )
                                    .blendMode(.screen)
                            )
                    }
                }
            )
    }
}

// Thick Main Glass Panel Modifier
struct GlassPanelModifier: ViewModifier {
    var cornerRadius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background(
                Color.white.opacity(0.1) // Much lighter inner fill, so it relies on the global blur
            )
            .cornerRadius(cornerRadius)
            // Outer thick light reflection stroke
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.7),
                                Color.white.opacity(0.1),
                                Color.white.opacity(0.4)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            )
            // Inner dark shadow simulating thick glass refraction
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.black.opacity(0.1), lineWidth: 4)
                    .blur(radius: 4)
                    .offset(x: 2, y: 2)
                    .mask(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            )
            // Inner light reflection
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.6), lineWidth: 3)
                    .blur(radius: 3)
                    .offset(x: -2, y: -2)
                    .mask(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            )
            // Delicate drop shadow to lift the glass above the background
            .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 8)
    }
}

// Pill/Button Glass Modifier (Slightly thinner)
struct GlassPillModifier: ViewModifier {
    var cornerRadius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background(Color.white.opacity(0.1)) // More transparent
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.6),
                                Color.white.opacity(0.1),
                                Color.white.opacity(0.4)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.black.opacity(0.1), lineWidth: 2)
                    .blur(radius: 2)
                    .offset(x: 1, y: 1)
                    .mask(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.5), lineWidth: 2)
                    .blur(radius: 2)
                    .offset(x: -1, y: -1)
                    .mask(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            )
            .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4)
    }
}

// Decorative Water Drop View
struct WaterDrop: View {
    var size: CGFloat
    
    var body: some View {
        Circle()
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [Color.white.opacity(0.1), Color.black.opacity(0.1)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: size, height: size)
            // Drop shadow
            .shadow(color: Color.black.opacity(0.2), radius: size * 0.15, x: size * 0.1, y: size * 0.2)
            // Bottom bright specular highlight (refraction)
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(0.8), lineWidth: size * 0.1)
                    .blur(radius: size * 0.1)
                    .offset(x: -size * 0.05, y: -size * 0.05)
                    .mask(Circle())
            )
            // Top dark shadow (internal thickness)
            .overlay(
                Circle()
                    .stroke(Color.black.opacity(0.2), lineWidth: size * 0.1)
                    .blur(radius: size * 0.1)
                    .offset(x: size * 0.1, y: size * 0.1)
                    .mask(Circle())
            )
            // Tiny top-left specular dot
            .overlay(
                Circle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: size * 0.3, height: size * 0.3)
                    .blur(radius: size * 0.05)
                    .offset(x: -size * 0.2, y: -size * 0.2)
            )
    }
}

// Helper for Background Blurring
struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let visualEffectView = NSVisualEffectView()
        visualEffectView.material = material
        visualEffectView.blendingMode = blendingMode
        visualEffectView.state = .active
        return visualEffectView
    }
    
    func updateNSView(_ visualEffectView: NSVisualEffectView, context: Context) {
        visualEffectView.material = material
        visualEffectView.blendingMode = blendingMode
    }
}