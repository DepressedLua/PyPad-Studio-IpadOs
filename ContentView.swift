import SwiftUI
import WebKit
import Combine

// MARK: - Примеры готовых скриптов
struct CodeSnippet: Identifiable {
    let id = UUID()
    let title: String
    let code: String
}

let sampleSnippets: [CodeSnippet] = [
    CodeSnippet(
        title: "Привет, iPad!",
        code: """
import platform
import datetime

print("Запущено на Python:", platform.python_version())
print("Текущее время:", datetime.datetime.now().strftime("%H:%M:%S"))

for i in range(1, 6):
    print(f"Шаг {i}: квадрат числа = {i**2}")
"""
    ),
    CodeSnippet(
        title: "Генератор паролей",
        code: """
import random
import string

def generate_password(length=12):
    chars = string.ascii_letters + string.digits + "!@#$%"
    return ''.join(random.choice(chars) for _ in range(length))

for idx in range(5):
    print(f"Пароль #{idx+1}: {generate_password(14)}")
"""
    ),
    CodeSnippet(
        title: "Числа Фибоначчи",
        code: """
def fibonacci(n):
    seq = [0, 1]
    while len(seq) < n:
        seq.append(seq[-1] + seq[-2])
    return seq

print("Первые 15 чисел Фибоначчи:")
print(fibonacci(15))
"""
    )
]

// MARK: - Движок выполнения Python (Pyodide Bridge)
class PythonRunner: NSObject, ObservableObject, WKScriptMessageHandler {
    @Published var outputText: String = "Инициализация среды Python 3...\n"
    @Published var isReady: Bool = false
    @Published var isRunning: Bool = false
    
    let webView: WKWebView
    
    override init() {
        let config = WKWebViewConfiguration()
        let contentController = WKUserContentController()
        config.userContentController = contentController
        self.webView = WKWebView(frame: .zero, configuration: config)
        super.init()
        
        contentController.add(self, name: "pyBridge")
        loadPythonEnvironment()
    }
    
    private func loadPythonEnvironment() {
        let html = """
        <!DOCTYPE html>
        <html>
        <head>
            <script src="https://jsdelivr.net"></script>
        </head>
        <body>
        <script>
            let pyodide = null;

            async function init() {
                try {
                    pyodide = await loadPyodide();
                    pyodide.setStdout({ batched: (msg) => {
                        window.webkit.messageHandlers.pyBridge.postMessage({ type: "stdout", text: msg });
                    }});
                    pyodide.setStderr({ batched: (msg) => {
                        window.webkit.messageHandlers.pyBridge.postMessage({ type: "stderr", text: msg });
                    }});
                    window.webkit.messageHandlers.pyBridge.postMessage({ type: "ready" });
                } catch (err) {
                    window.webkit.messageHandlers.pyBridge.postMessage({ type: "stderr", text: "Ошибка загрузки ядра: " + err });
                }
            }

            async function runPythonCode(base64Code) {
                if (!pyodide) return;
                try {
                    const code = decodeURIComponent(escape(window.atob(base64Code)));
                    await pyodide.runPythonAsync(code);
                    window.webkit.messageHandlers.pyBridge.postMessage({ type: "done" });
                } catch (err) {
                    window.webkit.messageHandlers.pyBridge.postMessage({ type: "stderr", text: String(err) });
                    window.webkit.messageHandlers.pyBridge.postMessage({ type: "done" });
                }
            }

            init();
        </script>
        </body>
        </html>
        """
        webView.loadHTMLString(html, baseURL: URL(string: "https://localhost"))
    }
    
    func run(code: String) {
        guard isReady, !isRunning else { return }
        isRunning = true
        outputText = ""
        
        if let data = code.data(using: .utf8) {
            let base64 = data.base64EncodedString()
            webView.evaluateJavaScript("runPythonCode('\(base64)')")
        }
    }
    
    func clearConsole() {
        outputText = ""
    }
    
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let dict = message.body as? [String: Any],
              let type = dict["type"] as? String else { return }
        
        DispatchQueue.main.async {
            switch type {
            case "ready":
                self.isReady = true
                self.outputText = "✅ Python 3.11 готов к работе.\nНажмите «Запустить», чтобы выполнить код.\n"
            case "stdout":
                if let text = dict["text"] as? String {
                    self.outputText += text + "\n"
                }
            case "stderr":
                if let text = dict["text"] as? String {
                    self.outputText += "⚠️ \(text)\n"
                }
            case "done":
                self.isRunning = false
            default:
                break
            }
        }
    }
}

// MARK: - Скрытый WebView для SwiftUI
struct HiddenEngineView: UIViewRepresentable {
    let webView: WKWebView
    func makeUIView(context: Context) -> WKWebView { webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

// MARK: - Главный экран IDE
struct ContentView: View {
    @StateObject private var runner = PythonRunner()
    @AppStorage("savedPythonCode") private var code: String = sampleSnippets[0].code
    @AppStorage("fontSize") private var fontSize: Double = 16
    
    @State private var showSnippets: Bool = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HiddenEngineView(webView: runner.webView)
                    .frame(width: 0, height: 0)
                
                symbolToolbar
                
                GeometryReader { geo in
                    let isLandscape = geo.size.width > geo.size.height
                    
                    if isLandscape {
                        HStack(spacing: 0) {
                            editorPane
                            Divider().background(Color.gray.opacity(0.4))
                            consolePane
                                .frame(width: geo.size.width * 0.42)
                        }
                    } else {
                        VStack(spacing: 0) {
                            editorPane
                            Divider().background(Color.gray.opacity(0.4))
                            consolePane
                                .frame(height: geo.size.height * 0.38)
                        }
                    }
                }
            }
            .background(Color(red: 0.09, green: 0.10, blue: 0.13))
            .preferredColorScheme(.dark)
            .navigationTitle("PyPad Studio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button(action: { showSnippets = true }) {
                        Label("Примеры", systemImage: "doc.text.magnifyingglass")
                    }
                    
                    Menu {
                        Button("Крупнее (A+)") { fontSize = min(fontSize + 2, 26) }
                        Button("Мельче (A-)") { fontSize = max(fontSize - 2, 12) }
                    } label: {
                        Image(systemName: "textformat.size")
                    }
                }
                
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button(action: { runner.clearConsole() }) {
                        Image(systemName: "trash")
                            .foregroundColor(.secondary)
                    }
                    
                    Button(action: { runner.run(code: code) }) {
                        HStack(spacing: 6) {
                            if runner.isRunning || !runner.isReady {
                                ProgressView()
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "play.fill")
                            }
                            Text(runner.isReady ? "Запустить" : "Загрузка...")
                                .fontWeight(.semibold)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(runner.isReady ? Color.green : Color.gray.opacity(0.4))
                        .foregroundColor(.black)
                        .cornerRadius(8)
                    }
                    .disabled(!runner.isReady || runner.isRunning)
                }
            }
            .sheet(isPresented: $showSnippets) {
                snippetsSheet
            }
        }
    }
    
    private var symbolToolbar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                let symbols = ["    ", ":", "(", ")", "[", "]", "{", "}", "\"", "'", "=", "_", "#", "+", "-", "*", "/"]
                ForEach(symbols, id: \.self) { sym in
                    Button(action: {
                        code += sym
                    }) {
                        Text(sym == "    " ? "TAB" : sym)
                            .font(.system(.callout, design: .monospaced).bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.08))
                            .foregroundColor(.cyan)
                            .cornerRadius(6)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
        }
        .background(Color(red: 0.13, green: 0.14, blue: 0.18))
    }
    
    private var editorPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image(systemName: "chevron.left.forwardslash.chevron.right")
                    .foregroundColor(.cyan)
                Text("main.py")
                    .font(.caption.monospaced().bold())
                    .foregroundColor(.secondary)
                Spacer()
                Text("Строк: \(code.components(separatedBy: "\n").count)")
                    .font(.caption2.monospaced())
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.25))
            
            TextEditor(text: $code)
                .font(.system(size: fontSize, design: .monospaced))
                .scrollContentBackground(.hidden)
                .background(Color(red: 0.09, green: 0.10, blue: 0.13))
                .foregroundColor(.white)
                .autocorrectionDisabled(true)
                .textInputAutocapitalization(.never)
                .padding(8)
        }
    }
    
    private var consolePane: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image(systemName: "terminal.fill")
                    .foregroundColor(.green)
                Text("КОНСОЛЬ ВЫВОДА")
                    .font(.caption.monospaced().bold())
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.35))
            
            ScrollView {
                Text(runner.outputText.isEmpty ? "Вывод пуст..." : runner.outputText)
                    .font(.system(size: fontSize - 1, design: .monospaced))
                    .foregroundColor(runner.outputText.contains("⚠️") ? .orange : .green)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .textSelection(.enabled)
            }
            .background(Color(red: 0.06, green: 0.07, blue: 0.09))
        }
    }
    
    private var snippetsSheet: some View {
        NavigationStack {
            List(sampleSnippets) { snippet in
                Button(action: {
                    code = snippet.code
                    showSnippets = false
                }) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(snippet.title)
                            .font(.headline)
                            .foregroundColor(.primary)
                        Text(snippet.code)
                            .font(.caption.monospaced())
                            .foregroundColor(.secondary)
                            .lineLimit(3)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Примеры кода")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Закрыть") { showSnippets = false }
                }
            }
        }
    }
}
