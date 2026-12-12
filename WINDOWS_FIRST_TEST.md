# Irisgram — Windows: восстановление подмодулей и первый Debug APK

## Важно перед началом

Этот ZIP содержит `.gitmodules` со списком 21 подмодуля, но ZIP не хранит исходные Git-ссылки на конкретные коммиты подмодулей. Скрипт ниже добавляет репозитории по URL из `.gitmodules` и получает их текущие ветки. Это восстанавливает содержимое, но не гарантирует совпадение с исходными commit-ами upstream-проекта. Для воспроизводимой сборки лучше позднее закрепить проверенные commit SHA.

## 1. Установить Git for Windows

Установи Git for Windows с официального сайта: https://git-scm.com/download/win
Во время установки можно оставить настройки по умолчанию. После установки открой новое окно PowerShell и проверь:

```powershell
git --version
```

## 2. Распаковать проект

Распакуй архив в короткий путь без кириллицы, например:

`C:\Dev\Irisgram`

Не распаковывай поверх старой папки. Открой папку `C:\Dev\Irisgram` в Проводнике.

## 3. Запустить восстановление 21 подмодуля

В корне проекта нажми правой кнопкой мыши по `RESTORE_IRISGRAM_SUBMODULES.ps1` → «Выполнить с PowerShell».
Если Windows блокирует запуск, открой PowerShell в корне проекта и выполни только для текущего окна:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\RESTORE_IRISGRAM_SUBMODULES.ps1
```

Нужен стабильный интернет. Загрузка может занять время: среди подмодулей есть крупные native-библиотеки. Не закрывай окно, пока скрипт работает.

Успех — в конце появляется список `git submodule status --recursive` без ошибок. Если Git сообщает об ошибке, сохрани весь текст ошибки и не удаляй папки вручную.

## 4. Подключить свой GitHub-репозиторий

Если у тебя уже есть пустой GitHub-репозиторий Irisgram, скопируй его HTTPS URL. В PowerShell из корня проекта выполни:

```powershell
git remote add origin https://github.com/ТВОЙ-АККАУНТ/Irisgram.git
git status --short
git add .
git commit -m "Restore Irisgram source and submodules"
git branch -M main
git push -u origin main
```

Если `origin` уже существует, не выполняй `git remote add origin` повторно; сначала проверь `git remote -v`.

При запросе авторизации используй GitHub sign-in/browser flow или Personal Access Token только в окне Git Credential Manager. Не отправляй токен в чат.

## 5. Android SDK для локальной сборки

Установи Android Studio и через SDK Manager проверь наличие:
- Android SDK Platform 36;
- Android SDK Build-Tools 36.0.0;
- Android SDK Command-line Tools;
- NDK 27.2.12479018 (Side by side);
- CMake 3.22.1.

Установи JDK 17 (Android Studio обычно поставляется со встроенным JBR; его можно выбрать как Gradle JDK).

Открой корень проекта в Android Studio. Дождись Gradle Sync. Если Android Studio спросит установить недостающие SDK/NDK компоненты, согласись.

## 6. Первый Debug APK — пока не Release

В этом архиве модуль `TMessagesProj_App` имеет flavor `afat`, а остальные Debug flavor-варианты отфильтрованы. Предполагаемая задача первой сборки:

```powershell
.\gradlew.bat :TMessagesProj_App:assembleAfatDebug
```

Запускай её только после успешного восстановления подмодулей и успешного Gradle Sync. APK при успешной сборке ожидается внутри `TMessagesProj_App\afat\debug\` (точное имя файла Gradle выводит в конце сборки).

## 7. Что может остановить сборку в этом конкретном ZIP

При проверке архива обнаружены потенциальные блокеры, которые нужно исправить по реальному выводу Gradle, а не угадывать:
- `BuildVars.java` импортирует `uz.unnarsx.cherrygram.Extra`, но `Extra.kt` отсутствует в ZIP (и указан в `.gitignore`).
- В `TMessagesProj_App/build.gradle` локальная Debug-конфигурация изначально ссылается на `Your_Key.jks` и placeholder-пароли. Для Debug APK нужно использовать стандартную debug-подпись Android; Release-подпись отдельно настраивается позднее.
- В Gradle-конфигурации используются сторонние компоненты и скрипты; возможны дополнительные ошибки после восстановления подмодулей.

Не создавай Release keystore и не публикуй его. Для первого теста нужен только локальный Debug APK. Когда появится первая ошибка сборки, пришли полный текст из Build Output — исправим точечно.

## 8. Telegram API и Firebase

Не публикуй `API_HASH`, токены бота или ключи подписи. Для первого запуска сначала добиваемся успешной сборки. Затем отдельно проверяем конфигурацию Telegram API и Firebase под пакет `com.irisgram.messenger`.
