# PyPad Studio — Среда разработки Python 3 для iPadOS 16+
![Platform](https://shields.io)
![Language](https://shields.io)
![Python](https://shields.io)
[![Build Status](https://github.com)](https://github.com)

**PyPad Studio** — это лёгкая нативная среда разработки (IDE) на языке Python 3, созданная на SwiftUI специально для iPadOS 16 и новее. Пишите, тестируйте и запускайте скрипты на Python прямо на iPad без подключения к ПК, Mac или удалённым серверам.

---

## ✨ Основные возможности

* **Полноценный движок Python 3.11:** работает на базе WebAssembly (Pyodide) локально в памяти планшета, поддерживает стандартные библиотеки (`math`, `random`, `datetime`, `json`, `string` и др.).
* **Адаптивный интерфейс для iPad:** в альбомной ориентации экран автоматически делится на редактор кода (слева) и консоль вывода (справа), а в портретной — располагается друг под другом.
* **Панель быстрых символов:** удобная строка над клавиатурой с кнопками вставки `TAB` (4 пробела), двоеточий, скобок, кавычек и операторов в одно касание.
* **Готовые примеры кода:** встроенные шаблоны скриптов (информация о системе, генератор паролей, числа Фибоначчи) для быстрого старта.
* **Тёмная тема и автосохранение:** приятный тёмный интерфейс для работы с кодом, настройка размера шрифта и автоматическое сохранение текста между запусками.

---

## 📋 Требования

* **Устройство:** iPad (любая модель с iPadOS 16.0 или новее).
* **Инструмент установки:** Sideloadly, AltStore, TrollStore или устройство с джейлбрейком и AppSync.
* **Подключение к сети:** интернет нужен **только при самом первом запуске** (~5 секунд) для загрузки и кэширования ядра Python. После этого выполнение кода работает полностью офлайн.

---

## 🚀 Как скачать и установить (`.ipa`)

### Шаг 1. Скачивание готового `.ipa` из GitHub Actions
1. Перейдите на вкладку **Actions** в верхнем меню этого репозитория.
2. Нажмите на последнюю завершённую сборку **Build PyPad IPA** (с зелёной галочкой).
3. Пролистайте страницу вниз до раздела **Artifacts** и нажмите на **PyPadIDE-IPA**, чтобы скачать ZIP-архив.
4. Распакуйте архив — внутри находится установочный файл `PyPadIDE.ipa`.

### Шаг 2. Установка на iPad
* **Через Sideloadly (Windows / macOS):**
  1. Подключите iPad к компьютеру по USB-кабелю.
  2. Откройте **Sideloadly**, перетащите `PyPadIDE.ipa` в окно программы, введите свой Apple ID и нажмите **Start**.
  3. На iPad откройте **Настройки → Основные → VPN и управление устройством**, нажмите на свой Apple ID и выберите **Доверять**.
* **Через TrollStore (iPadOS 16.0 – 16.6.1 / 17.0):**
  1. Передайте файл `PyPadIDE.ipa` на планшет.
  2. Откройте его через **TrollStore** для постоянной установки без ограничения в 7 дней.

---

## 🛠 Структура проекта

* `PyPadIDEApp.swift` — точка входа SwiftUI-приложения.
* `ContentView.swift` — редактор кода, консоль вывода, библиотека примеров и мост между Swift и Python через WebKit.
* `project.yml` — конфигурация XcodeGen для сборки под iPadOS 16.0+.
* `.github/workflows/build.yml` — скрипт автоматической облачной сборки `.ipa` в macOS.

---

## 📄 Лицензия и компоненты

* **Интерфейс и код на Swift:** все права принадлежат автору репозитория.
* **Среда выполнения Python:** используется [Pyodide](https://pyodide.org) (лицензия MPL-2.0).

Eng 

# PyPad Studio — Python 3 IDE for iPadOS 16+

**PyPad Studio** is a lightweight, native SwiftUI Python 3 Integrated Development Environment (IDE) built specifically for iPadOS 16 and newer. Write, test, and execute Python scripts directly on your iPad without needing a PC, Mac, or remote server.

---

## ✨ Features

* **Full Python 3.11 Runtime:** Powered by WebAssembly (Pyodide), running locally inside the iPad's memory with support for standard libraries (`math`, `random`, `datetime`, `json`, `string`, etc.).
* **Adaptive iPad UI:** Automatically splits the screen into a code editor (left) and live output console (right) in Landscape mode, or stacks them in Portrait mode.
* **Quick Symbol Toolbar:** Dedicated touch bar above the keyboard with one-tap access to `TAB` (4 spaces), colons, brackets, quotes, and operators.
* **Built-in Code Snippets:** Ready-to-run templates (System Info, Password Generator, Fibonacci Sequence) to get started immediately.
* **Dark Mode & Auto-Save:** Sleek dark interface designed for comfortable coding, adjustable font size, and automatic code persistence between sessions.

---

## 📋 Requirements

* **Device:** iPad (any model supporting iPadOS 16.0 or later).
* **Installation Tool:** Sideloadly, AltStore, TrollStore, or a jailbroken device with AppSync.
* **Network Note:** An internet connection is required **only on the very first run** (~5 seconds) to initialize and cache the Python WebAssembly runtime. Afterward, code execution works completely offline.

---

## 🚀 How to Download & Install (`.ipa`)

### Option 1: Download Pre-built `.ipa` from GitHub Actions
1. Go to the **Actions** tab at the top of this repository.
2. Click on the latest completed **Build PyPad IPA** workflow run (with a green checkmark).
3. Scroll down to the **Artifacts** section and click **PyPadIDE-IPA** to download the `.zip` archive.
4. Extract the `.zip` file to get `PyPadIDE.ipa`.

### Option 2: Install on iPad
* **Using Sideloadly (Windows / macOS):**
  1. Connect your iPad to your computer via USB.
  2. Open **Sideloadly**, drag and drop `PyPadIDE.ipa` into the window, enter your Apple ID, and click **Start**.
  3. On your iPad, go to **Settings → General → VPN & Device Management**, tap your Apple ID, and select **Trust**.
* **Using TrollStore (iPadOS 16.0 – 16.6.1 / 17.0):**
  1. Transfer `PyPadIDE.ipa` to your iPad.
  2. Open the file via **TrollStore** for permanent installation without the 7-day signing limit.

---

## 🛠 Project Structure

* `PyPadIDEApp.swift` — Main SwiftUI application entry point.
* `ContentView.swift` — Code editor, console view, snippet library, and Swift-to-Python WebKit bridge.
* `project.yml` — XcodeGen configuration file targeting iPadOS 16.0+.
* `.github/workflows/build.yml` — Automated macOS cloud build pipeline for generating unsigned `.ipa` packages.

---

## 📄 License & Attribution

* **App Interface & Swift Code:** All rights reserved by the repository author.
* **Python Runtime:** Powered by [Pyodide](https://pyodide.org) (licensed under MPL-2.0).
