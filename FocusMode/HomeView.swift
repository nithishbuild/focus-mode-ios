import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appState: FocusModeState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header

                    FocusCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Today's screen time")
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text("DEMO")
                                    .font(.caption2.bold())
                                    .foregroundStyle(FocusTheme.warning)
                            }
                            Text("3h 24m")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                            Text("Illustrative data — Screen Time integration not connected")
                                .font(.caption)
                                .foregroundStyle(FocusTheme.muted)
                            ProgressView(value: 0.85)
                                .tint(FocusTheme.accent)
                            Text("Daily target: 4 hours")
                                .font(.caption)
                                .foregroundStyle(FocusTheme.muted)
                        }
                    }

                    HStack(spacing: 12) {
                        metricCard(title: "Focus time", value: "2h 45m", icon: "clock", color: FocusTheme.accent)
                        metricCard(title: "Blocked time", value: "1h 20m", icon: "shield.checkered", color: FocusTheme.success)
                    }

                    FocusCard {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionTitle(title: "Weekly screen time")
                            HStack(alignment: .bottom, spacing: 12) {
                                ForEach(Array(appState.sampleWeeklyUsage.enumerated()), id: \.offset) { index, value in
                                    VStack(spacing: 7) {
                                        RoundedRectangle(cornerRadius: 5)
                                            .fill(index == 5 ? FocusTheme.accent : Color.white.opacity(0.18))
                                            .frame(maxWidth: .infinity)
                                            .frame(height: max(12, value * 92))
                                        Text(["M","T","W","T","F","S","S"][index])
                                            .font(.caption2)
                                            .foregroundStyle(FocusTheme.muted)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            .frame(height: 112, alignment: .bottom)
                        }
                    }

                    FocusCard {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionTitle(title: "Most used apps", trailing: "View all")
                            ForEach(appState.sampleUsage) { item in
                                VStack(spacing: 7) {
                                    HStack {
                                        Text(item.name).font(.subheadline)
                                        Spacer()
                                        Text(item.duration)
                                            .font(.caption)
                                            .foregroundStyle(FocusTheme.muted)
                                    }
                                    ProgressView(value: item.fraction)
                                        .tint(FocusTheme.accent)
                                }
                            }
                            Text("Illustrative data — replace with authorized device activity.")
                                .font(.caption2)
                                .foregroundStyle(FocusTheme.muted)
                        }
                    }

                    FocusCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Your weekly rank").font(.headline)
                                Spacer()
                                Text(appState.weeklyRank.rawValue.uppercased())
                                    .font(.caption.bold())
                                    .foregroundStyle(FocusTheme.warning)
                            }
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text("\(appState.weeklyFocusPoints)")
                                    .font(.system(size: 30, weight: .bold, design: .rounded))
                                Text("FP").foregroundStyle(FocusTheme.muted)
                                Spacer()
                                Text("Lifetime \(appState.lifetimeXP) XP")
                                    .font(.caption)
                                    .foregroundStyle(FocusTheme.muted)
                            }
                            Text("Rank points are not yet connected to verified activity.")
                                .font(.caption2)
                                .foregroundStyle(FocusTheme.muted)
                        }
                    }
                }
                .padding(16)
            }
            .background(FocusTheme.background)
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text(Date.now.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()).uppercased())
                    .font(.caption2.weight(.semibold))
                    .tracking(1)
                    .foregroundStyle(FocusTheme.muted)
                Text("Your overview")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
            }
            Spacer()
            Image(systemName: "person.crop.circle")
                .font(.system(size: 30))
                .foregroundStyle(FocusTheme.muted)
        }
        .padding(.top, 8)
    }

    private func metricCard(title: String, value: String, icon: String, color: Color) -> some View {
        FocusCard {
            VStack(alignment: .leading, spacing: 9) {
                Image(systemName: icon).foregroundStyle(color).font(.title3)
                Text(title).font(.caption).foregroundStyle(FocusTheme.muted)
                Text(value).font(.title2.bold())
            }
        }
    }
}
