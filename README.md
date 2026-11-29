# Одуванчик (Flutter)

Мобильная версия `Oduvanchik_program_v2.html` для Android и iOS.

## Как собрать через GitHub Actions
1. Создайте репозиторий и залейте в него всё содержимое этой папки (`lib/`, `tools/`, `.github/`, `pubspec.yaml`).
2. Запушьте в ветку `main` (или Actions → Build apps → Run workflow).
3. Готовые файлы — внизу страницы запуска, раздел Artifacts:
   - `oduvanchik-android-apk` → `app-release.apk`
   - `oduvanchik-ios-unsigned-ipa` → `oduvanchik-unsigned.ipa`

## Важно про iOS
IPA собирается без подписи. Установить его на iPhone напрямую нельзя: нужно
переподписать (Sideloadly, AltStore — подойдёт бесплатный Apple ID, 7 дней) или
собрать с платным аккаунтом Apple Developer и сертификатами в GitHub Secrets.

## Что изменилось по сравнению с HTML
- Графики — fl_chart вместо Plotly.
- 3D-траектория — собственная отрисовка (Canvas) вместо Three.js.
- Карта — Яндекс.Карты JS API внутри WebView. Ключ вводится в «Настройки» (JavaScript API и HTTP Геокодер).
- Тёмная и светлая тема: кнопка в шапке, выбор запоминается; по умолчанию как в системе.
- Кнопки поиска и сигнала находятся под картой.
- «Сохранить CSV» открывает системное меню «Поделиться».
- Без WebSocket-прокси в настройках приложение работает в демо-режиме.
