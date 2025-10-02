import SwiftUI
import UserNotifications

struct SettingsView: View {
    @State private var interval: Double = 60
    @State private var backgroundImages: [String] = ["background1", "background2", "background3"]
    @State private var selectedBackground: String = "background1"
    @State private var apiBackgroundURLs: [URL] = []
    @State private var isFetching = false
    @State private var showSuccessAlert = false
    @Environment(\.dismiss) var dismiss

    let unsplashAccessKey = "YOUR_UNSPLASH_API_KEY_HERE"

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Cài đặt thời gian thông báo")) {
                    TextField("Thời gian (giây)", value: $interval, format: .number)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.numberPad)
                    Button("Lưu và lên lịch thông báo") {
                        saveIntervalAndScheduleNotifications()
                    }
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }

                Section(header: Text("Danh sách hình ảnh nền")) {
                    ForEach(backgroundImages, id: \.self) { imageName in
                        HStack {
                            Image(imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 50)
                            Text(imageName)
                            Spacer()
                            if imageName == selectedBackground {
                                Image(systemName: "checkmark")
                            }
                        }
                        .onTapGesture {
                            selectedBackground = imageName
                            UserDefaults.standard.set(selectedBackground, forKey: "selectedBackground")
                        }
                    }

                    ForEach(apiBackgroundURLs, id: \.self) { url in
                        HStack {
                            AsyncImage(url: url) { image in
                                image.resizable().scaledToFit().frame(height: 50)
                            } placeholder: {
                                ProgressView()
                            }
                            Text(url.lastPathComponent)
                            Spacer()
                            if url.absoluteString == selectedBackground {
                                Image(systemName: "checkmark")
                            }
                        }
                        .onTapGesture {
                            selectedBackground = url.absoluteString
                            UserDefaults.standard.set(selectedBackground, forKey: "selectedBackground")
                        }
                    }

                    Button("Fetch hình ảnh mới từ API") {
                        fetchBackgroundFromAPI()
                    }
                    .disabled(isFetching)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert(isPresented: $showSuccessAlert) {
                Alert(title: Text("Thành công"), message: Text("Thông báo đã được lên lịch!"), dismissButton: .default(Text("OK")))
            }
            .onAppear {
                loadInterval()
                loadSelectedBackground()
            }
        }
    }

    private func saveIntervalAndScheduleNotifications() {
        if interval < 60 {
            interval = 60
            print("Interval set to minimum 60 seconds")
        }
        UserDefaults.standard.set(interval, forKey: "notificationInterval")

        UNUserNotificationCenter.current().getNotificationSettings { settings in
            if settings.authorizationStatus == .authorized {
                DispatchQueue.main.async {
                    NotificationManager.scheduleNotifications(interval: self.interval)
                    self.showSuccessAlert = true
                }
            } else {
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                    if granted {
                        DispatchQueue.main.async {
                            NotificationManager.scheduleNotifications(interval: self.interval)
                            self.showSuccessAlert = true
                        }
                    } else if let error = error {
                        print("Lỗi yêu cầu quyền: \(error.localizedDescription)")
                    }
                }
            }
        }
    }

    private func loadInterval() {
        if let savedInterval = UserDefaults.standard.value(forKey: "notificationInterval") as? Double {
            interval = savedInterval
        }
    }

    private func loadSelectedBackground() {
        if let savedBackground = UserDefaults.standard.string(forKey: "selectedBackground") {
            selectedBackground = savedBackground
        }
    }

    private func fetchBackgroundFromAPI() {
        isFetching = true
        guard let url = URL(string: "https://api.unsplash.com/photos/random?query=nature&client_id=\(unsplashAccessKey)") else {
            DispatchQueue.main.async { isFetching = false }
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, error in
            if let data = data {
                do {
                    let json = try JSONDecoder().decode(UnsplashResponse.self, from: data)
                    if let imageURL = URL(string: json.urls.regular) {
                        DispatchQueue.main.async {
                            apiBackgroundURLs.append(imageURL)
                            isFetching = false
                        }
                    } else {
                        DispatchQueue.main.async {
                            isFetching = false
                        }
                    }
                } catch {
                    print("Lỗi decode API: \(error)")
                    DispatchQueue.main.async {
                        isFetching = false
                    }
                }
            } else if let error = error {
                print("Lỗi fetch API: \(error)")
                DispatchQueue.main.async {
                    isFetching = false
                }
            } else {
                DispatchQueue.main.async {
                    isFetching = false
                }
            }
        }.resume()
    }
}

struct UnsplashResponse: Decodable {
    let urls: Urls
    struct Urls: Decodable {
        let regular: String
    }
}
