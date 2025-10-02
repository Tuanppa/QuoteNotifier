import SwiftUI
import UIKit

struct ContentView: View {
    @State private var currentQuote: String = ""
    @State private var selectedBackground: String = "background1"
    @State private var showSettings: Bool = false
    @State private var timer: Timer?

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    // Hình nền với scale và clip nhất quán
                    Group {
                        if let url = URL(string: selectedBackground), selectedBackground.hasPrefix("https") {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                        .frame(width: geometry.size.width, height: geometry.size.height)
                                        .background(Color.gray.opacity(0.3))
                                case .success(let image):
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: geometry.size.width, height: geometry.size.height)
                                        .clipped()
                                case .failure:
                                    LinearGradient(
                                        gradient: Gradient(colors: [.blue, .purple]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                    .frame(width: geometry.size.width, height: geometry.size.height)
                                @unknown default:
                                    EmptyView()
                                }
                            }
                        } else if UIImage(named: selectedBackground) != nil {
                            Image(selectedBackground)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: geometry.size.width, height: geometry.size.height)
                                .clipped()
                        } else {
                            LinearGradient(
                                gradient: Gradient(colors: [.blue, .purple]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .frame(width: geometry.size.width, height: geometry.size.height)
                        }
                    }
                    .ignoresSafeArea()
                    
                    // Quote ở giữa
                    VStack {
                        Spacer()
                        
                        Text(currentQuote)
                            .font(.custom("GreatVibes-Regular", size: 30))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                            .padding(20)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(15)
                            .frame(maxWidth: geometry.size.width * 0.85)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            .minimumScaleFactor(0.5)
                        
                        Spacer()
                        
                        // Nút Settings ở góc dưới bên phải
                        HStack {
                            Spacer()
                            Button(action: {
                                showSettings = true
                            }) {
                                HStack {
                                    Image(systemName: "gearshape.fill")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                    Text("Settings")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(Color.green.opacity(0.9))
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(Color.white, lineWidth: 2)
                                )
                                .shadow(color: .black.opacity(0.4), radius: 5, x: 0, y: 3)
                            }
                            .scaleEffect(showSettings ? 1.1 : 1.0)
                            .animation(.easeInOut(duration: 0.2), value: showSettings)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 40)
                    }
                    .frame(width: geometry.size.width, height: geometry.size.height)

                    // NavigationLink
                    NavigationLink(destination: SettingsView(), isActive: $showSettings) {
                        EmptyView()
                    }
                    .hidden()
                }
            }
            .ignoresSafeArea()
            .navigationBarHidden(true)
            .onAppear {
                showRandomQuote()
                loadSelectedBackground()
                startQuoteTimer()
                if let lastQuote = UserDefaults.standard.string(forKey: "lastQuote") {
                    currentQuote = lastQuote
                    print("Loaded lastQuote from UserDefaults: \(lastQuote)")
                }
                // Debug phông chữ
                for family in UIFont.familyNames {
                    print("Font family: \(family)")
                    for name in UIFont.fontNames(forFamilyName: family) {
                        print("  Font name: \(name)")
                    }
                }
            }
            .onDisappear {
                timer?.invalidate()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ShowQuote"))) { notification in
                print("Received notification: \(notification)")
                if let quote = notification.userInfo?["quote"] as? String {
                    currentQuote = quote
                    print("Updated currentQuote: \(currentQuote)")
                } else {
                    print("No valid quote in notification userInfo")
                }
            }
        }
    }

    private func showRandomQuote() {
        currentQuote = quotes.randomElement() ?? "Châm ngôn mặc định"
    }

    private func loadSelectedBackground() {
        if let savedBackground = UserDefaults.standard.string(forKey: "selectedBackground") {
            selectedBackground = savedBackground
        }
    }

    private func startQuoteTimer() {
        let interval = UserDefaults.standard.double(forKey: "notificationInterval") > 0 ? UserDefaults.standard.double(forKey: "notificationInterval") : 60
        let safeInterval = max(interval, 60)

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: safeInterval, repeats: true) { _ in
            showRandomQuote()
        }
    }
}

#Preview {
    ContentView()
}
