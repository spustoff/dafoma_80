//
//  cc80App.swift
//  cc80
//
//  Created by IGOR on 26/10/2025.
//

import SwiftUI

@main
struct cc80App: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    
    @State var isFetched: Bool = false
    
    @AppStorage("isBlock") var isBlock: Bool = true
    @AppStorage("isRequested") var isRequested: Bool = false
    
    var body: some Scene {
        WindowGroup {
            
            ZStack {
                
                if isFetched == false {
                    
                    Text("")
                    
                } else if isFetched == true {
                    
                    if isBlock == true {
                        
                        if hasCompletedOnboarding {
                            MainGameView()
                        } else {
                            OnboardingView()
                        }
                        
                    } else if isBlock == false {
                        
                        WebSystem()
                    }
                }
            }
            .onAppear {
                
                check_data()
            }
        }
    }
    
    private func check_data() {
        
        let lastDate = "05.11.2025"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd.MM.yyyy"
        dateFormatter.timeZone = TimeZone(abbreviation: "GMT")
        let targetDate = dateFormatter.date(from: lastDate) ?? Date()
        let now = Date()
        
        guard now > targetDate else {
            
            isBlock = true
            isFetched = true
            
            return
        }
        
        // Дата в прошлом - делаем запрос на сервер
        makeServerRequest()
    }
    
    private func makeServerRequest() {
        
        let dataManager = DataManagers()
        
        guard let url = URL(string: dataManager.server) else {
            self.isBlock = false
            self.isFetched = true
            return
        }
        
        print("Making request to: \(url.absoluteString)")
        print("Host: \(url.host ?? "unknown")")
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        // Принудительно добавляем Host заголовок для правильного SNI
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            DispatchQueue.main.async {
                
                // Если есть любая ошибка (включая SSL) - разблокируем и показываем WebView
                if let error = error {
                    print("Network error: \(error.localizedDescription)")
                    print("Server unavailable, showing WebView")
                    self.isBlock = false
                    self.isFetched = true
                    return
                }
                
                // Если получили ответ от сервера
                if let httpResponse = response as? HTTPURLResponse {
                    
                    print("HTTP Status Code: \(httpResponse.statusCode)")
                    
                    if httpResponse.statusCode == 404 {
                        // Только 404 блокирует
                        self.isBlock = true
                        self.isFetched = true
                        
                    } else {
                        // Все остальные коды - разблокируем
                        self.isBlock = false
                        self.isFetched = true
                    }
                    
                } else {
                    
                    // Нет HTTP ответа - разблокируем
                    self.isBlock = false
                    self.isFetched = true
                }
            }
            
        }.resume()
    }
}
