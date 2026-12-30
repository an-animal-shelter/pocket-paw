# Pocket Paw 🐾

Мобільний застосунок (iOS + Android) на **Flutter** для допомоги притулкам для тварин: список притулків, тварини, запити на догляд і звіти волонтерів. Бекенд — **Supabase**.

| | |
|---|---|
| Назва в App Store / на телефоні | **Pocket Paw** |
| Назва Flutter-пакета | `pocket_paw` |
| iOS Bundle ID | `com.pashatishinin.pocketPaw` |
| Android applicationId | `com.pashatishinin.pocket_paw` |
| Apple Team ID | `96P85R83QT` (Pavlo Tishynin) |
| Мінімальна версія iOS | 15.0 |
| Поточна версія | див. `version` у `pubspec.yaml` |

---

## Зміст

1. [Технології](#1-технології)
2. [Структура репозиторію](#2-структура-репозиторію)
3. [Що потрібно встановити](#3-що-потрібно-встановити)
4. [Перше налаштування після клонування](#4-перше-налаштування-після-клонування)
5. [Запуск застосунку локально](#5-запуск-застосунку-локально)
6. [Supabase: база даних і ключі](#6-supabase-база-даних-і-ключі)
7. [Як влаштований код](#7-як-влаштований-код)
8. [Перевірка коду: analyze і тести](#8-перевірка-коду-analyze-і-тести)
9. [Що вже налаштовано для релізних збірок](#9-що-вже-налаштовано-для-релізних-збірок)
10. [Версії та номер збірки](#10-версії-та-номер-збірки)
11. [iOS → TestFlight](#11-ios--testflight)
12. [Android → тестування](#12-android--тестування)
13. [Типові проблеми та рішення](#13-типові-проблеми-та-рішення)
14. [Шпаргалка](#14-шпаргалка)
15. [Історія змін](#15-історія-змін)

---

## 1. Технології

| Що | Пакет / інструмент | Навіщо |
|---|---|---|
| UI-фреймворк | Flutter (канал `stable`), Dart SDK `^3.14.0` | один код для iOS і Android |
| Віджети Material | `material_ui` | Material-компоненти (імпорт `package:material_ui/material_ui.dart`) |
| Бекенд | `supabase_flutter` | база даних Postgres, API, у майбутньому — авторизація |
| Навігація | `go_router` | підключено, ще не використовується |
| Стан | `flutter_riverpod` | підключено, ще не використовується |
| Іконки iOS-стилю | `cupertino_icons` | |
| Лінтер | `flutter_lints` | правила в `analysis_options.yaml` |

---

## 2. Структура репозиторію

```
pocket-paw/                     ← корінь git-репозиторію
├── .vscode/launch.json         ← конфіг запуску для VS Code (вже з supabase.json)
├── supabase/                   ← бекенд
│   ├── config.jsonc            ← налаштування Supabase CLI (project_id: pocket-paw)
│   └── migrations/
│       └── 20261203220000_shelters.sql   ← таблиця shelters
└── app/                        ← Flutter-застосунок (ця папка, тут лежить README)
    ├── pubspec.yaml            ← залежності та ВЕРСІЯ застосунку
    ├── supabase.json           ← ключі Supabase (НЕ в git)
    ├── firebase_distribution.env         ← App ID і тестувальники Firebase (НЕ в git)
    ├── firebase_distribution.env.example ← шаблон для нього (у git)
    ├── scripts/
    │   └── android_firebase.sh ← збірка APK + завантаження у Firebase App Distribution
    ├── lib/
    │   ├── main.dart           ← точка входу: Supabase.initialize + MaterialApp
    │   └── screens/
    │       └── welcome_screen.dart   ← стартовий екран «Welcome to Pocket Paw»
    ├── test/
    │   └── widget_test.dart    ← тест стартового екрана
    ├── ios/                    ← нативний iOS-проєкт (Xcode)
    │   ├── Runner.xcworkspace  ← відкривати в Xcode САМЕ ЦЕ
    │   └── Runner/Info.plist   ← назва, налаштування iOS
    ├── android/                ← нативний Android-проєкт (Gradle)
    │   └── app/
    │       ├── build.gradle.kts            ← applicationId, підпис
    │       └── src/main/AndroidManifest.xml ← назва, дозволи
    └── build/                  ← результати збирання (НЕ в git)
```

> ⚠️ Назва батьківської папки ` an-animal-shelter` починається з **пробілу**.
> У терміналі шлях треба брати в лапки: `cd ~/Desktop/SaasProjects/side-projects/" an-animal-shelter"/pocket-paw/app`.

---

## 3. Що потрібно встановити

| Інструмент | Для чого | Як перевірити |
|---|---|---|
| **Flutter SDK** (stable) | збирання та запуск | `flutter --version` |
| **Xcode** (з App Store) | iOS-симулятор, підпис, завантаження в App Store Connect | `xcodebuild -version` |
| iOS Simulator runtime | запуск на симуляторі | Xcode → Settings → **Components** → iOS |
| **Android Studio** | Android SDK та емулятор (лише для Android) | `flutter doctor` |
| Supabase CLI (необов'язково) | застосування міграцій | `supabase --version` |
| Firebase CLI (необов'язково) | завантаження APK у Firebase однією командою, див. 12.B.4 | `firebase --version` |
| **Apple Developer Program** ($99/рік) | TestFlight і App Store | акаунт у developer.apple.com |

Загальна перевірка середовища:

```bash
flutter doctor -v
```

Усе, що позначено ✗, треба виправити за підказками в самому виводі.

---

## 4. Перше налаштування після клонування

### 4.1. Перейти до папки застосунку

```bash
cd ~/Desktop/SaasProjects/side-projects/" an-animal-shelter"/pocket-paw/app
```

Усі команди `flutter` виконуються **з папки `app`**, де лежить `pubspec.yaml`.
Якщо запустити з іншої папки, буде помилка *«This command should be run from the root of your Flutter project»* / *«No pubspec.yaml file found»*.

### 4.2. Створити `supabase.json`

Файл не зберігається в git (рядок `supabase.json` у `.gitignore`), тож після клонування його треба створити вручну в папці `app`:

```json
{
  "SUPABASE_URL": "https://<project-ref>.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "<publishable key>"
}
```

Де взяти значення: Supabase Dashboard → проєкт → **Project Settings → API**:
- **Project URL** → `SUPABASE_URL`;
- **Publishable key** → `SUPABASE_PUBLISHABLE_KEY`.

> Publishable key — публічний ключ, він потрапляє всередину застосунку. Доступ до даних обмежують правила RLS у базі (див. розділ 6).
> **Ніколи** не вставляйте сюди `service_role` / secret key.

### 4.3. Завантажити залежності

```bash
flutter pub get
```

Завантажує всі пакети з `pubspec.yaml` (версії зафіксовані в `pubspec.lock`).
Запускати після клонування та після кожної зміни `dependencies` у `pubspec.yaml`. Команди `flutter run` / `flutter build` роблять це автоматично.

---

## 5. Запуск застосунку локально

### 5.1. Чому завжди потрібен `--dart-define-from-file=supabase.json`

У `lib/main.dart` ключі читаються так:

```dart
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
```

`String.fromEnvironment` бере значення, «вшиті» під час збирання. Прапорець `--dart-define-from-file=supabase.json` якраз і передає їх з файлу.
**Без прапорця** значення порожні: у debug спрацює `assert` з підказкою, а в release застосунок упаде під час запуску.

### 5.2. Запуск на iOS-симуляторі (основний спосіб)

```bash
open -a Simulator                 # 1. відкрити симулятор
flutter devices                   # 2. дочекатися, поки в списку з'явиться "... (simulator)"
flutter run -d "iPhone 17" --dart-define-from-file=supabase.json   # 3. запустити
```

- `open -a Simulator` — запускає застосунок Simulator. Перший запуск може тривати 20–30 с.
- `flutter devices` — показує всі доступні пристрої. Треба дочекатися рядка на кшталт
  `iPhone 17 (mobile) • XXXXXXXX-... • ios • com.apple.CoreSimulator.SimRuntime.iOS-26-0 (simulator)`.
- `flutter run` — збирає debug-версію, встановлює на пристрій і запускає.
- `-d "iPhone 17"` — **на якому пристрої** запускати. Назву беріть з `flutter devices`.
  Без `-d` Flutter обирає пристрій сам і може вибрати iPhone по Wi-Fi (див. розділ 13).

Якщо симулятор не з'являється:

```bash
xcrun simctl list devices available   # список симуляторів
xcrun simctl boot "iPhone 17"         # увімкнути конкретний
open -a Simulator
```

### 5.3. Керування запущеним застосунком

Поки працює `flutter run`, у терміналі можна натискати:

| Клавіша | Дія |
|---|---|
| `r` | **hot reload** — миттєво застосувати зміни коду, зберігши стан |
| `R` | **hot restart** — перезапустити застосунок з нуля |
| `q` | зупинити застосунок |
| `Ctrl + C` | перервати команду (наприклад, якщо «зависло») |

### 5.4. Запуск з VS Code

У `.vscode/launch.json` уже є конфігурація **pocket_paw** з `--dart-define-from-file=supabase.json`.
Відкрийте папку `pocket-paw` у VS Code → внизу праворуч оберіть пристрій (симулятор) → **Run and Debug** (F5).

### 5.5. Запуск на реальному iPhone (кабелем)

1. Підключити iPhone кабелем, на телефоні натиснути «Довіряти цьому комп'ютеру».
2. На iPhone: Налаштування → Конфіденційність і безпека → **Режим розробника** → увімкнути (телефон перезавантажиться).
3. `flutter devices` → знайти iPhone → `flutter run -d "<назва iPhone>" --dart-define-from-file=supabase.json`.

> Запуск по Wi-Fi на iOS 26 дуже повільний. Краще кабель або симулятор.

### 5.6. Запуск на Android

```bash
flutter emulators                         # список емуляторів (створюються в Android Studio → Device Manager)
flutter emulators --launch <id>           # запустити емулятор
flutter run -d emulator-5554 --dart-define-from-file=supabase.json
```

На реальному Android: Налаштування → Про телефон → 7 разів натиснути «Номер збірки» → у «Параметрах розробника» увімкнути **Налагодження по USB** → підключити кабелем.

---

## 6. Supabase: база даних і ключі

### 6.1. Таблиця `shelters`

Міграція `supabase/migrations/20261203220000_shelters.sql`:

| Колонка | Тип | Опис |
|---|---|---|
| `id` | `uuid` | первинний ключ, генерується автоматично |
| `name` | `text` | назва притулку, **лише малими літерами** (`check (name = lower(name))`) |
| `city` | `text` | місто, **лише малими літерами** |
| `created_at` / `updated_at` | `timestamptz` | час створення / зміни |

- **RLS увімкнено**, політика *«Shelters are readable by everyone»* — читати можуть усі (список показується до входу в акаунт).
- Писати поки може лише `service_role` (тобто з Dashboard або сервера, не із застосунку).
- Тестовий запис: `green hills shelter`, місто `київ`.
- Особливість проєкту — **«все малими літерами»**: назви в базі зберігаються в нижньому регістрі.

### 6.2. Перевірка з'єднання

У `main.dart` є тимчасовий код, який під час запуску читає `shelters` і пише в консоль:

```
Supabase OK: [{name: green hills shelter, city: київ}]
```

або `Supabase ERROR: ...`, якщо щось не так з ключами чи мережею. Цей блок позначений `// TEMP` — прибрати, коли з'явиться перший екран, що читає дані.

### 6.3. Застосування міграцій до хмарного проєкту (Supabase CLI)

Виконувати з кореня `pocket-paw` (не з `app`):

```bash
supabase login                              # один раз
supabase link --project-ref <project-ref>   # прив'язати локальну папку до хмарного проєкту
supabase db push                            # застосувати нові файли з supabase/migrations
```

Нова міграція: `supabase migration new <назва>` → з'явиться файл у `supabase/migrations/` → написати SQL → `supabase db push`.

---

## 7. Як влаштований код

### `lib/main.dart`

1. `WidgetsFlutterBinding.ensureInitialized()` — підготовка Flutter до асинхронної роботи до `runApp`.
2. `Supabase.initialize(url: ..., publishableKey: ...)` — підключення до Supabase.
3. Тимчасова перевірка з'єднання (`// TEMP`).
4. `runApp(const MyApp())` — запуск UI.
5. `MyApp` — `MaterialApp` з:
   - `title: 'Pocket Paw'`;
   - світлою та темною темами, основний колір — **помаранчевий** (`ColorScheme.fromSeed(seedColor: Colors.orange)`); тема перемикається автоматично за налаштуваннями телефона;
   - `debugShowCheckedModeBanner: false` — без стрічки «DEBUG» у кутку;
   - стартовий екран — `WelcomeScreen`.
6. `final supabase = Supabase.instance.client;` — глобальний клієнт для запитів.

### `lib/screens/welcome_screen.dart`

Стартовий екран:
- іконка лапи (`Icons.pets_rounded`) у кольоровому квадраті;
- заголовок **Welcome to Pocket Paw**;
- підзаголовок *Help animal shelters near you — meet the animals and lend a hand.*;
- два пункти: **Shelters** (притулки у вашому місті) та **Volunteering** (що потрібно тваринам і як допомогти);
- кнопки переходу далі поки немає.

Пункт списку — приватний віджет `_Feature(icon, title, subtitle)`; щоб додати ще один пункт, достатньо ще одного `const _Feature(...)` у `children`.

---

## 8. Перевірка коду: analyze і тести

```bash
flutter analyze
flutter test
```

- `flutter analyze` — статичний аналіз: помилки, попередження, застарілі API (правила з `analysis_options.yaml`). Очікуваний результат: **No issues found!**
- `flutter test` — запускає тести з папки `test/`. Зараз один тест (`test/widget_test.dart`): перевіряє, що на стартовому екрані є заголовок і пункти *Shelters* та *Volunteering*. Очікуваний результат: **All tests passed!**

Запускайте обидві команди **перед кожною збіркою** для TestFlight.

### 8.1. QA-панель: зміна показників тварин

Для перевірки граничних значень на профілі тварини є чорна кнопка **qa** (праворуч угорі). Вона відкриває панель, де можна:

- натиснути готове значення: hunger 59 / 60 / 61, health 49 / 50 / 51 / 69 / 70 / 71, mood 49 / 50 / 51;
- змінити показник на 1 кнопками − / +;
- повернути початкові значення — **reset to original**.

Зміни діють до перезапуску застосунку.

| Збірка | Кнопка **qa** |
|---|---|
| debug (`flutter run`) | є завжди |
| release з `--dart-define=QA_TOOLS=true` (збірки для тестувальників) | є |
| release без цього прапорця | немає |

> ⚠️ Для публікації в **App Store / Google Play** збирайте **без** `--dart-define=QA_TOOLS=true`. Збірку TestFlight з QA-панеллю не відправляйте на публікацію — зробіть нову з наступним `+N`.

Код: `lib/shared/qa/qa_stats_sheet.dart`.

### 8.2. Перевірка сценаріїв без інтернету

**Відкриття без інтернету (екран 07):** увімкнути режим польоту → відкрити застосунок. Після вимкнення режиму польоту застосунок сам відновиться протягом кількох секунд, або можна натиснути **try again**.

**Надсилання без інтернету (4b):** відкрити форму допомоги → увімкнути режим польоту → **send care**.

**Обрив під час надсилання** вручну зловити важко, тому в QA-панелі є блок **internet for the next care**. Вибір діє на одне надсилання, потім повертається до `normal`:

| Варіант | Що має статися |
|---|---|
| `normal` | 4a коротко → 05 |
| `slow` | 4a близько 3 с, кнопка заблокована → 05 |
| `drops, not sent` | 4a → 4c → 4b; показник не змінився, в updates нічого нового; **try again** → 05 |
| `drops, but sent` | 4a → 4c → 05; допомога зарахована один раз |

Як це працює: кожна допомога має свій id, створений на телефоні. Повторна спроба йде з тим самим id і спершу питає сервер, чи він уже має цю допомогу. Показники та updates змінюються лише після підтвердження.

> Поки таблиці замовлень немає, допомога зберігається в пам'яті (`LocalCareApi`, позначено `TODO(orders)`), а сервер лише перевіряється на доступність. Коли з'явиться таблиця, id має бути в ній унікальним ключем.

Код: `lib/shared/state/care_sender.dart`, `lib/shared/net/`, `lib/shared/qa/qa_network.dart`.

---

## 9. Що вже налаштовано для релізних збірок

| Що | Файл | Навіщо |
|---|---|---|
| Дозвіл `INTERNET` | `android/app/src/main/AndroidManifest.xml` | У debug Flutter додає його сам, у release — ні. Без нього Supabase не підключиться на Android. |
| Назва `Pocket Paw` | `AndroidManifest.xml` (`android:label`), `ios/Runner/Info.plist` (`CFBundleDisplayName`) | Ім'я під іконкою на телефоні. |
| `ITSAppUsesNonExemptEncryption = NO` | `ios/Runner/Info.plist` | Застосунок використовує лише стандартний HTTPS, тому App Store Connect не питає про шифрування при кожному завантаженні. |
| `publishableKey` замість застарілого `anonKey` | `lib/main.dart` | Прибирає попередження `deprecated_member_use` в `flutter analyze`. |
| App ID `com.pashatishinin.pocketPaw` | developer.apple.com → Identifiers | ✅ Зареєстрований (Xcode створив його автоматично як *XC com pashatishinin pocketPaw*). |
| Застосунок **Pocket Paw** | App Store Connect → Apps | ✅ Створений. |
| Підпис Android | `android/app/build.gradle.kts` | Поки **debug-ключ** — достатньо для роздачі APK тестувальникам, але не для Google Play. |
| Іконка застосунку | `ios/Runner/Assets.xcassets/AppIcon.appiconset`, `android/app/src/main/res/mipmap-*` | Знак кишеньки з лапкою на `#E07A5F`. Оригінал 1024×1024 — `assets/brand/app_icon.png`; для сторінки в Google Play — `assets/brand/play_store_icon_512.png`. |

Ще не зроблено: екран запуску (launch screen) з логотипом, ключ підпису для Google Play.

---

## 10. Версії та номер збірки

### 10.1. Де задається

Версію **задаєте ви самі** — в одному місці, рядок `version` у `pubspec.yaml`:

```yaml
version: 1.0.0+1
#        ^^^^^ ^
#        |     └─ номер збірки (build number)
#        └─────── версія (build name)
```

| Частина | Що це | Хто бачить | Куди потрапляє |
|---|---|---|---|
| `1.0.0` | версія | користувачі й тестувальники (TestFlight, App Store, Google Play) | iOS: `CFBundleShortVersionString`, Android: `versionName` |
| `+1` | номер збірки | Apple / Google, щоб розрізняти завантаження | iOS: `CFBundleVersion`, Android: `versionCode` |

Flutter сам переносить ці значення в iOS- і Android-проєкти під час `flutter build`. **У Xcode чи Gradle версію не міняти.**

### 10.2. Номер збірки сам не збільшується

Його треба **вручну** підняти в `pubspec.yaml` **перед кожним завантаженням** у TestFlight / Google Play.

- Завжди більший за попередній завантажений: `+1` → `+2` → `+3`…
- Той самий номер Apple вдруге не прийме (помилка *«The bundle version must be higher than the previously uploaded version»*).
- Під час зміни версії номер **не скидається**: `1.0.0+5` → `1.0.1+6`.

### 10.3. Коли змінювати версію

- дрібне виправлення: `1.0.0` → `1.0.1`;
- нова функція: `1.0.0` → `1.1.0`;
- велика переробка: `1.x.x` → `2.0.0`.

### 10.4. Приклад послідовності

| Що сталося | `version` у `pubspec.yaml` |
|---|---|
| Перша збірка в TestFlight (welcome-екран) | `1.0.0+1` |
| Ще одна збірка з дрібними правками | `1.0.0+2` |
| Виправили помилку | `1.0.1+3` |
| Нова функція | `1.1.0+4` |

### 10.5. Задати версію без редагування файлу (необов'язково)

```bash
flutter build ipa --release --dart-define-from-file=supabase.json --build-name=1.0.1 --build-number=3
```

- `--build-name` — версія, `--build-number` — номер збірки.
- Значення з `pubspec.yaml` для цієї збірки ігнорується, сам файл не змінюється.
- Краще все ж тримати версію в `pubspec.yaml`, щоб у git було видно, яка версія якої збірки.

### 10.6. Як перевірити

- У Xcode Organizer, колонка **Version**: `1.0.0 (1)` = версія `1.0.0`, збірка `1`.
- У App Store Connect → Pocket Paw → **TestFlight** — список збірок з тими самими номерами.

---

## 11. iOS → TestFlight

### Загальна схема

```
pubspec.yaml (+N)  →  flutter build ipa  →  Xcode Organizer  →  App Store Connect  →  TestFlight  →  тестувальники
   крок 2               крок 3                  крок 4              обробка 10–30 хв      крок 5
```

### Крок 0. Один раз: App ID і застосунок в App Store Connect (✅ зроблено)

1. developer.apple.com → Certificates, Identifiers & Profiles → **Identifiers** → «+» → **App IDs** → **App** →
   Description: `Pocket Paw`, Bundle ID: **Explicit** `com.pashatishinin.pocketPaw` → Continue → Register.
   - ✅ Вже існує: Xcode сам зареєстрував цей ID під час запуску на iPhone (у списку — **XC com pashatishinin pocketPaw**).
   - Якщо з'являється *«An App ID with Identifier … is not available»* — ID вже є у вашому акаунті, крок пропустити.
2. App Store Connect → **Apps** → «+» → **New App** (не *New App Bundle* — це набір кількох застосунків для продажу разом):
   - Platforms: **iOS**;
   - Name: **Pocket Paw** (назва в App Store, має бути унікальною серед усіх застосунків);
   - Primary Language: на вибір;
   - Bundle ID: `com.pashatishinin.pocketPaw` (зі списку);
   - SKU: внутрішній код, напр. `pocket-paw-001` (бачите лише ви);
   - User Access: **Full Access** → **Create**.

### Крок 1. Перейти до папки та перевірити код

```bash
cd ~/Desktop/SaasProjects/side-projects/" an-animal-shelter"/pocket-paw/app
flutter analyze
flutter test
```

### Крок 2. Підняти номер збірки

У `pubspec.yaml` збільшити число після `+` (див. розділ 10). Для **першого** завантаження залишити `1.0.0+1`.

### Крок 3. Зібрати архів для App Store

```bash
flutter build ipa --release --dart-define-from-file=supabase.json --dart-define=QA_TOOLS=true
```

Що робить команда:

- `flutter build ipa` — збирає iOS-застосунок і пакує його в `.ipa`, готовий для App Store Connect.
  Під капотом: підтягує нативні залежності, компілює Dart у машинний код (AOT), створює Xcode-архів і експортує `.ipa`.
- `--release` — оптимізована збірка без налагодження (те саме, що отримають тестувальники). Для `build ipa` це режим за замовчуванням, прапорець вказано для наочності.
- `--dart-define-from-file=supabase.json` — вшиває ключі Supabase (див. 5.1). **Без нього застосунок упаде в тестувальників.**

Успішний результат закінчується рядком:

```
✓ Built IPA to build/ios/ipa (… MB)
```

Що з'являється:

- `build/ios/archive/Runner.xcarchive` — архів Xcode (для Organizer);
- `build/ios/ipa/pocket_paw.ipa` — файл для завантаження (для Transporter).

Попередження про **launch image** («unique launch image») не заважає завантаженню — це означає лише, що екран запуску поки стандартний.

Підпис береться з Xcode-проєкту (команда `96P85R83QT`, automatic signing). Якщо збирання падає з помилкою *signing* / *provisioning profile* — див. розділ 13.

### Крок 4. Перехід у Xcode і завантаження в App Store Connect

Після кроку 3 застосунок уже зібраний. Xcode потрібен лише для того, щоб **відправити** цей архів в Apple.
Відкривати проєкт `ios/Runner.xcworkspace` для цього **не потрібно** — тільки архів.

#### Спосіб 1: Xcode Organizer (основний)

```bash
open build/ios/archive/Runner.xcarchive
```

- `open` — відкриває файл у програмі за замовчуванням; для `.xcarchive` це Xcode.
- Xcode імпортує архів і відкриває вікно **Organizer → Archives**; новий архів — угорі списку.

Далі в Organizer:

1. Виділити архів і перевірити праворуч:
   - **Version** — напр. `1.0.0 (1)`;
   - **Identifier** — `com.pashatishinin.pocketPaw`;
   - **Team** — Pavlo Tishynin.
2. Натиснути **Distribute App**.
3. Обрати **App Store Connect** (у нових Xcode може називатися **TestFlight & App Store**) → **Distribute**.
4. Якщо Xcode питає про підпис — залишити **Automatically manage signing**.
5. Дочекатися **Upload Successful**. У колонці **Status** з'явиться *Uploaded* (або *Uploaded with warnings* — це нормально, попередження зазвичай про іконку чи launch screen).

> ⚠️ **Не** використовувати в Xcode **Product → Archive**.
> Такий архів збирається без `--dart-define-from-file=supabase.json`, тож у застосунку може не бути ключів Supabase.
> Завантажувати лише архів, створений командою з кроку 3.

#### Спосіб 2: Transporter (запасний)

Окремий застосунок з Mac App Store, за замовчуванням не встановлений:

```bash
open "macappstore://apps.apple.com/app/id1450874784"   # сторінка Transporter у Mac App Store
open -a Transporter build/ios/ipa/                      # відкрити Transporter із папкою .ipa
```

Увійти з Apple ID розробника → перетягнути `.ipa` з `build/ios/ipa/` → **Deliver**.

### Крок 5. Роздати тестувальникам

1. App Store Connect → **Pocket Paw** → вкладка **TestFlight**. Збірка з'являється через 10–30 хв зі статусом *Processing*, потім стає доступною.

2. **Внутрішнє тестування (Internal Testing)** — найпростіше:
   - тестувальник має бути користувачем вашої команди: App Store Connect → **Users and Access** → «+» → роль, напр. **Developer** або **Marketing**;
   - TestFlight → **Internal Testing** → «+» → створити групу → додати людей → обрати збірку;
   - до 100 осіб, **перевірка Apple не потрібна**, збірка доступна одразу після обробки.

3. **Зовнішнє тестування (External Testing)** — для будь-кого за email або публічним посиланням:
   - TestFlight → **External Testing** → «+» → група → додати збірку;
   - перед першою роздачею треба заповнити **Test Information** (форма нижче) і пройти **Beta App Review** (~1 доба).

4. Тестувальники встановлюють застосунок **TestFlight** з App Store на iPhone і приймають запрошення. Нові збірки приходять оновленнями в TestFlight.

#### Форма Test Information (для External Testing)

Заповнює **розробник**, не тестувальник. Змінити все можна будь-коли: TestFlight → меню ліворуч → **Test Information**.

| Поле | Що вписати | Хто бачить |
|---|---|---|
| **Beta App Description** | що це за застосунок і що тестувати (приклад нижче) | тестувальники в TestFlight |
| **Feedback Email** | пошта для відгуків, напр. ваша або QA | тестувальники (сюди приходять відгуки) |
| **Contact Information** (ім'я, прізвище, телефон, email) | ваші контакти | лише Apple, якщо будуть питання під час перевірки |
| **Sign-in required** | **вимкнено** — входу в застосунок поки немає. Коли з'явиться логін — увімкнути та дати Apple тестовий акаунт | лише Apple |

Приклад опису:

> **EN:** Pocket Paw helps people support local animal shelters: find shelters in your city, see what animals need and help with their care. Please check that the welcome screen opens correctly.
>
> **UA:** Pocket Paw допомагає підтримувати притулки для тварин: знайти притулки у своєму місті, дізнатися, що потрібно тваринам, і допомогти з доглядом. Будь ласка, перевірте, що стартовий екран відкривається коректно.

Опис має відповідати тому, що застосунок **уже вміє** в цій збірці — Apple це перевіряє.

---

## 12. Android → тестування

### Варіант A: APK напряму (найшвидший)

```bash
flutter build apk --release --dart-define-from-file=supabase.json --dart-define=QA_TOOLS=true
open build/app/outputs/flutter-apk/     # відкрити папку з файлом у Finder
```

- `flutter build apk` — збирає інсталяційний файл Android (`.apk`).
- `--release` — оптимізована збірка.
- `--dart-define-from-file=supabase.json` — ключі Supabase.
- Підпис — **debug-ключем** (`android/app/build.gradle.kts`, `signingConfig = debug`): для тестувальників нормально, для Google Play — ні.

Результат: `build/app/outputs/flutter-apk/app-release.apk`.

Як встановити на телефон:

- **Файлом**: надіслати APK у Telegram / поштою / Google Drive → відкрити на телефоні → «Встановити» → дозволити встановлення з цього джерела. Якщо Play Protect попереджає про «невідомого розробника» → **Все одно встановити**.
- **Кабелем** (свій телефон з увімкненим налагодженням по USB):
  ```bash
  flutter devices    # телефон має бути у списку
  flutter install    # встановлює зібраний release APK
  ```

Для оновлення поверх старої версії піднімайте `+N` у `pubspec.yaml` — тоді дані застосунку зберігаються.

### Варіант B: Firebase App Distribution (основний для Android)

Безкоштовний аналог TestFlight для Android: тестувальники отримують запрошення на пошту, встановлюють застосунок через **App Tester** і отримують там кожну нову збірку.

Схема така сама, як у library app: **зібрати APK → завантажити його у Firebase Console вручну**.

```
pubspec.yaml (+N)  →  flutter build apk  →  build/app/outputs/flutter-apk/app-release.apk  →  Firebase Console  →  тестувальники
```

#### B.1. Один раз: проєкт і застосунок у Firebase

1. Відкрити [console.firebase.google.com](https://console.firebase.google.com) → **Create a project** → назва, напр. `pocket-paw` → Google Analytics можна вимкнути → **Create**.
2. На головній сторінці проєкту → іконка **Android** (Add app):
   - **Android package name**: `com.pashatishinin.pocket_paw` — має **точно** збігатися з `applicationId` у `android/app/build.gradle.kts`, інакше Firebase не прийме APK;
   - App nickname: `Pocket Paw Android`;
   - SHA-1 — не потрібен;
   - **Register app**. Кроки «Download google-services.json» і «Add Firebase SDK» **пропустити** (Next → Next → Continue to console): для App Distribution Firebase SDK у застосунку не потрібен.
3. Меню ліворуч → **Run → App Distribution** → **Get started**.
4. Вкладка **Testers & Groups** → **Add group** → назва `testers` → додати email тестувальників.

#### B.2. Кожна нова збірка

**1. Перейти до папки та перевірити код**

```bash
cd ~/Desktop/SaasProjects/side-projects/" an-animal-shelter"/pocket-paw/app
flutter analyze
flutter test
```

**2. Підняти номер збірки** у `pubspec.yaml` (розділ 10), напр. `1.1.0+3` → `1.1.0+4`.
Без цього тестувальники не отримають оновлення в App Tester, а Android не встановить APK поверх новішої версії.

**3. Зібрати APK**

```bash
flutter build apk --release --dart-define-from-file=supabase.json --dart-define=QA_TOOLS=true
```

- `flutter build apk` — збирає інсталяційний файл Android;
- `--release` — оптимізована збірка, як у тестувальників;
- `--dart-define-from-file=supabase.json` — вшиває ключі Supabase (розділ 5.1). **Без нього застосунок упаде в тестувальників.**

Успіх закінчується рядком:

```
✓ Built build/app/outputs/flutter-apk/app-release.apk (… MB)
```

**4. Відкрити папку з APK**

```bash
open build/app/outputs/flutter-apk/
```

Відкриється Finder з файлом **`app-release.apk`** — саме його завантажуємо (не `app-release.apk.sha1`).

**5. Завантажити у Firebase**

1. Firebase Console → проєкт **pocket-paw** → **Run → App Distribution**.
2. Угорі переконатися, що обрано застосунок **Pocket Paw Android** (`com.pashatishinin.pocket_paw`).
3. Вкладка **Releases** → перетягнути `app-release.apk` з Finder у зону *«Drag and drop your APK or AAB here»* (або **Browse**).
4. Дочекатися завантаження — з'явиться нова збірка з версією, напр. `1.1.0 (4)`.
5. **Testers and groups** → додати групу `testers` (або окремі email).
6. **Release notes** → коротко, що нового / що перевірити.
7. **Distribute to N testers** → підтвердити.

Перевірки Google немає — тестувальники отримують лист одразу.

#### B.3. Що робить тестувальник

1. Отримує лист *«… invited you to test Pocket Paw»* → відкриває його **на Android-телефоні** → **Get started**.
2. Приймає запрошення → встановлює **App Tester** (сторінка підкаже) → у ньому **Pocket Paw** → **Download**.
3. Дозволяє встановлення з невідомих джерел; якщо Play Protect попереджає — **Все одно встановити**.
4. Нові збірки приходять листом і в App Tester → **Update**.

Додати тестувальника пізніше: App Distribution → **Testers & Groups** → група `testers` → **Add testers** — він отримає доступ до останньої збірки без перезбирання.

#### B.4. Необов'язково: усе однією командою (Firebase CLI)

Те саме, що B.2, але без браузера — скрипт `scripts/android_firebase.sh` перевіряє код, збирає APK і сам завантажує його у Firebase:

```bash
./scripts/android_firebase.sh "Що нового"
```

Один раз перед цим:

```bash
npm install -g firebase-tools      # Firebase CLI (або brew install firebase-cli)
firebase login                     # увійти тим самим Google-акаунтом
cp firebase_distribution.env.example firebase_distribution.env
open -e firebase_distribution.env  # вписати FIREBASE_APP_ID і FIREBASE_GROUPS
```

- **App ID**: ⚙ Project settings → General → Your apps → Android → **App ID** (вигляд `1:123456789012:android:abcdef…`, не `com.pashatishinin…`).
- `FIREBASE_GROUPS` — alias групи з Testers & Groups, напр. `testers`.
- `firebase_distribution.env` у `.gitignore`; у git лише шаблон `.example`.

| Команда | Що відбувається |
|---|---|
| `./scripts/android_firebase.sh` | analyze + test + збірка + завантаження |
| `SKIP_CHECKS=1 ./scripts/android_firebase.sh` | без analyze / test |
| `BUILD_ONLY=1 ./scripts/android_firebase.sh` | лише зібрати APK (далі вручну, як у B.2) |

### Варіант C: Google Play Console → Internal testing

Потрібно:
1. акаунт розробника Google Play ($25 одноразово);
2. власний ключ підпису (keystore) та `signingConfig` у `android/app/build.gradle.kts` замість debug;
3. збірка у форматі **AAB**:

```bash
flutter build appbundle --release --dart-define-from-file=supabase.json
```

Результат: `build/app/outputs/bundle/release/app-release.aab` → Play Console → **Testing → Internal testing** → створити реліз → завантажити файл → додати тестувальників (до 100).

---

## 13. Типові проблеми та рішення

| Симптом | Причина | Рішення |
|---|---|---|
| *This command should be run from the root of your Flutter project* / *No pubspec.yaml file found* / *Test directory "test" not found* | команда запущена не з папки `app` | `cd .../pocket-paw/app` |
| `cd: no such file or directory` для ` an-animal-shelter` | у назві папки пробіл на початку | брати шлях у лапки: `" an-animal-shelter"` |
| *No supported devices connected* | симулятор ще не запустився / не підключено телефон | `open -a Simulator`, зачекати, `flutter devices`, потім `flutter run -d ...` |
| `flutter run` «зависає» на *Launching … on iPhone (wireless)* | Flutter обрав iPhone по Wi-Fi, а це дуже повільно на iOS 26 | `Ctrl + C` → `flutter run -d "iPhone 17" ...` (симулятор) або кабель |
| Застосунок падає одразу після запуску (у TestFlight / release) | зібрано без `--dart-define-from-file=supabase.json` | перезібрати з прапорцем |
| `Supabase ERROR: ...` у консолі | неправильні ключі в `supabase.json` / немає мережі / немає таблиці | перевірити `supabase.json`, `supabase db push` |
| На Android немає даних з Supabase лише в release | немає дозволу `INTERNET` | уже додано в `AndroidManifest.xml`; перевірити, що рядок на місці |
| Помилка *signing* / *provisioning profile* під час `flutter build ipa` | Xcode не налаштував підпис | `open ios/Runner.xcworkspace` → **Runner** → target **Runner** → **Signing & Capabilities** → **Automatically manage signing** + **Team** → закрити Xcode → повторити збірку |
| У Xcode видно `.dart_tool`, `pubspec` замість проєкту | відкрито всю папку `app`, а не iOS-проєкт | закрити, відкрити `ios/Runner.xcworkspace` (не `.xcodeproj` і не папку) |
| *Unable to find application named 'Transporter'* | Transporter не встановлений | використати Xcode Organizer (крок 4) або встановити Transporter |
| *The bundle version must be higher…* під час завантаження | номер збірки не піднятий | збільшити `+N` у `pubspec.yaml`, перезібрати |
| *An App ID with Identifier … is not available* | ID вже зареєстрований (у вашому акаунті або чужому) | шукати його в списку Identifiers (часто як *XC …*); якщо його немає — він зайнятий іншим розробником, треба інший Bundle ID |
| Немає потрібного Bundle ID у формі **New App** | ID не зареєстрований | зареєструвати в Identifiers, оновити сторінку |
| Відкрилась форма **New App Bundle** | обрано не той пункт | **Cancel** → «+» → **New App** |
| Кнопка **Create** / **Next** неактивна | не заповнені обов'язкові поля | відмітити платформу iOS, обрати мову, вписати SKU / опис і feedback email |
| `info • 'anonKey' is deprecated` | старий параметр Supabase | уже замінено на `publishableKey` |
| `Permission denied` під час `./scripts/android_firebase.sh` | файл втратив право на виконання | `chmod +x scripts/android_firebase.sh` або `bash scripts/android_firebase.sh` |
| `firebase: command not found` | не встановлено Firebase CLI | `npm install -g firebase-tools`, потім `firebase login` (розділ 12.B.4) |
| `Failed to authenticate, have you run firebase login?` | CLI не залогінений або токен застарів | `firebase login --reauth` |
| `HTTP Error: 404` / *App Distribution … app not found* | неправильний `FIREBASE_APP_ID` або App Distribution не увімкнено | скопіювати App ID з Project settings → Your apps (саме `1:…:android:…`, не `com.pashatishinin…`); App Distribution → **Get started** |
| `HTTP Error: 403` / *The caller does not have permission* | CLI залогінений іншим Google-акаунтом | `firebase logout` → `firebase login` потрібним акаунтом; `firebase projects:list` має показати проєкт |
| Firebase не приймає APK: *package name doesn't match* | у Firebase зареєстровано інший package name | Android-застосунок у Firebase має бути саме `com.pashatishinin.pocket_paw`; якщо помилились — Add app ще раз з правильним |
| *Invalid group alias* / тестувальники не отримали лист | помилка в alias групи | Testers & Groups → назва групи → скопіювати alias у `FIREBASE_GROUPS` |
| Тестувальник не бачить оновлення в App Tester | не піднятий `+N` у `pubspec.yaml` | підняти номер збірки, перезапустити скрипт |
| На телефоні *«Застосунок не встановлено»* під час оновлення | APK підписаний іншим ключем (зібраний на іншому Mac) або `versionCode` менший | видалити стару версію з телефона і встановити знову; збирати завжди на одному Mac (debug-ключ лежить у `~/.android/debug.keystore`) |

Якщо нічого не допомагає — `flutter doctor -v` і `flutter clean && flutter pub get`, потім повторити.

---

## 14. Шпаргалка

```bash
# перейти до проєкту (лапки через пробіл у назві папки!)
cd ~/Desktop/SaasProjects/side-projects/" an-animal-shelter"/pocket-paw/app

# залежності
flutter pub get

# перевірка
flutter analyze
flutter test

# запуск на симуляторі
open -a Simulator
flutter devices
flutter run -d "iPhone 17" --dart-define-from-file=supabase.json

# iOS → TestFlight (спершу підняти +N у pubspec.yaml)
flutter build ipa --release --dart-define-from-file=supabase.json --dart-define=QA_TOOLS=true
open build/ios/archive/Runner.xcarchive   # → Distribute App → App Store Connect

# Android APK для тестувальників
flutter build apk --release --dart-define-from-file=supabase.json --dart-define=QA_TOOLS=true
open build/app/outputs/flutter-apk/

# Android → Firebase App Distribution (спершу підняти +N у pubspec.yaml)
flutter build apk --release --dart-define-from-file=supabase.json --dart-define=QA_TOOLS=true
open build/app/outputs/flutter-apk/   # → Firebase Console → App Distribution → перетягнути app-release.apk
# або все одразу через CLI (12.B.4):
./scripts/android_firebase.sh "Що нового"

# Android для Google Play
flutter build appbundle --release --dart-define-from-file=supabase.json

# Supabase (з кореня pocket-paw)
supabase db push

# якщо щось зламалося
flutter clean && flutter pub get
```

---

## 15. Історія змін

| Дата | Що зроблено |
|---|---|
| 2026-12-03 | Створено Flutter-проєкт, підключено Supabase, таблиця `shelters` |
| 2026-12-07 | Підготовка до TestFlight: дозвіл `INTERNET`, назва **Pocket Paw**, `ITSAppUsesNonExemptEncryption`, `publishableKey` |
| 2026-12-07 | Стартовий екран **Welcome to Pocket Paw** (`lib/screens/welcome_screen.dart`), помаранчева тема, світла/темна тема, оновлений тест |
| 2026-12-07 | App ID `com.pashatishinin.pocketPaw` та застосунок **Pocket Paw** в App Store Connect; перша збірка `1.0.0 (1)` |
| 2026-12-14 | Android → Firebase App Distribution: розписано ручне завантаження APK (як у library app), необов'язковий скрипт `scripts/android_firebase.sh` + шаблон `firebase_distribution.env.example`, розділ 12.B |
| 2026-12-18 | Іконка застосунку (iOS + Android), виправлено заповнення шкал, підпис vet checkup → `boosts health +50%`, QA-панель для граничних значень (розділ 8.1) |
| 2026-12-30 | Стани без інтернету: екран 07 offline, 4a sending, 4b failed, 4c checking; захист від дублювання допомоги; вибір обриву зв'язку в QA-панелі (розділ 8.2) |
