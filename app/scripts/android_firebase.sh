#!/usr/bin/env bash
# Pocket Paw → Android → Firebase App Distribution
#
# Збирає release APK з ключами Supabase і завантажує його тестувальникам
# у Firebase App Distribution. Докладно: README.md, розділ 12, варіант B.
#
# Використання (з папки app):
#   ./scripts/android_firebase.sh                       # перевірка + збірка + завантаження
#   ./scripts/android_firebase.sh "Що нового в збірці"  # те саме, з власними release notes
#   SKIP_CHECKS=1 ./scripts/android_firebase.sh         # без flutter analyze / flutter test
#   QA_TOOLS=false ./scripts/android_firebase.sh        # без QA-панелі
#   BUILD_ONLY=1  ./scripts/android_firebase.sh         # лише зібрати APK, без завантаження

set -euo pipefail

# --- завжди працюємо з папки app (де лежить pubspec.yaml) ---
APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$APP_DIR"

APK="build/app/outputs/flutter-apk/app-release.apk"
CONFIG="firebase_distribution.env"

red()   { printf '\033[31m%s\033[0m\n' "$*"; }
green() { printf '\033[32m%s\033[0m\n' "$*"; }
step()  { printf '\n\033[1m▶ %s\033[0m\n' "$*"; }

# --- 1. перевірка ключів Supabase ---
step "Перевірка supabase.json"
if [[ ! -f supabase.json ]]; then
  red "Немає app/supabase.json — див. README, розділ 4.2."; exit 1
fi
if grep -q "PASTE_YOUR" supabase.json; then
  red "У supabase.json ще стоїть заглушка PASTE_YOUR_... — вставте справжній publishable key."; exit 1
fi
green "OK"

# --- 2. налаштування Firebase ---
if [[ "${BUILD_ONLY:-0}" != "1" ]]; then
  step "Перевірка Firebase"
  if [[ ! -f "$CONFIG" ]]; then
    red "Немає app/$CONFIG."
    echo "Скопіюйте шаблон і впишіть App ID:  cp $CONFIG.example $CONFIG"
    exit 1
  fi
  # shellcheck disable=SC1090
  source "$CONFIG"
  if [[ -z "${FIREBASE_APP_ID:-}" || "$FIREBASE_APP_ID" == *PASTE* ]]; then
    red "У $CONFIG не заповнений FIREBASE_APP_ID (Firebase Console → Project settings → Your apps)."; exit 1
  fi
  if [[ -z "${FIREBASE_GROUPS:-}" && -z "${FIREBASE_TESTERS:-}" ]]; then
    red "У $CONFIG не задано ні FIREBASE_GROUPS, ні FIREBASE_TESTERS — нікому буде надіслати збірку."; exit 1
  fi
  if ! command -v firebase >/dev/null 2>&1; then
    red "Не встановлено Firebase CLI: npm install -g firebase-tools  (потім firebase login)"; exit 1
  fi
  green "OK"
fi

# --- 3. версія ---
VERSION="$(grep -E '^version:' pubspec.yaml | awk '{print $2}')"
step "Версія з pubspec.yaml: $VERSION"
echo "Номер збірки (+N) має бути більшим за попередню завантажену збірку."

# --- 4. analyze + test ---
if [[ "${SKIP_CHECKS:-0}" != "1" ]]; then
  step "flutter analyze"
  flutter analyze
  step "flutter test"
  flutter test
fi

# --- 5. збірка APK ---
# QA_TOOLS=true вмикає кнопку "qa" на профілі тварини — ці збірки йдуть лише тестувальникам.
QA_TOOLS="${QA_TOOLS:-true}"
step "flutter build apk --release --dart-define-from-file=supabase.json --dart-define=QA_TOOLS=$QA_TOOLS"
flutter build apk --release --dart-define-from-file=supabase.json --dart-define=QA_TOOLS="$QA_TOOLS"
green "APK: $APP_DIR/$APK"

if [[ "${BUILD_ONLY:-0}" == "1" ]]; then
  green "Готово (BUILD_ONLY=1, завантаження пропущено)."; exit 0
fi

# --- 6. завантаження у Firebase App Distribution ---
NOTES="${1:-Pocket Paw $VERSION ($(git rev-parse --short HEAD 2>/dev/null || echo 'no-git'))}"
step "Завантаження у Firebase App Distribution"
ARGS=(appdistribution:distribute "$APK" --app "$FIREBASE_APP_ID" --release-notes "$NOTES")
[[ -n "${FIREBASE_GROUPS:-}"  ]] && ARGS+=(--groups  "$FIREBASE_GROUPS")
[[ -n "${FIREBASE_TESTERS:-}" ]] && ARGS+=(--testers "$FIREBASE_TESTERS")
firebase "${ARGS[@]}"

green "Готово: Pocket Paw $VERSION надіслано тестувальникам."
