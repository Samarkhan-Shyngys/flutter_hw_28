# hw28 — Dio: сетевые запросы и загрузка файлов

Flutter-приложение с настроенным Dio-клиентом: таймауты, логирование, retry, обработка ошибок, отмена запросов при уходе со страницы, загрузка и скачивание файлов с прогрессом.

## Возможности

- **Dio-клиент** — baseUrl, таймауты (connect/receive/send), логирование запросов и ответов через Interceptors
- **Обработка ошибок** — разные сообщения для 400, 401, 500 и отсутствия сети
- **Отмена запроса** — CancelToken при уходе со страницы (dispose)
- **Retry** — повтор при сетевых ошибках (1–2 попытки) и индикатор загрузки
- **Загрузка файла/изображения** — multipart upload с `onSendProgress` и `onReceiveProgress`
- **Скачивание** — загрузка файла с отображением прогресса (`onReceiveProgress`)

## Скриншоты

### Главный экран

![Главный экран](screenshots/main.png)

### Запрос с отменой при уходе

Загрузка данных с индикатором; при уходе со страницы запрос отменяется (CancelToken в dispose).

![Запрос с отменой](screenshots/http-request.png)

### Загрузка файла (upload)

Выбор изображения и отправка с отображением прогресса отправки и ответа.

![Загрузка файла](screenshots/uploadfile.png)

### Скачивание с прогрессом

Скачивание файла с индикатором прогресса (`onReceiveProgress`).

![Скачивание](screenshots/download.png)

## Запуск

```bash
flutter pub get
flutter run
```

## Структура

- `lib/core/network/app_dio_client.dart` — Dio-клиент с interceptors (логирование, retry)
- `lib/core/network/api_error.dart` — пользовательские сообщения об ошибках (400/401/500, нет сети)
- `lib/core/network/api_client.dart` — экземпляр клиента с baseUrl и таймаутами
- `lib/screens/data_screen.dart` — экран запроса с CancelToken и индикатором загрузки
- `lib/screens/upload_screen.dart` — загрузка файла с прогрессом
- `lib/screens/download_screen.dart` — скачивание с прогрессом

---

For help getting started with Flutter development, see the [online documentation](https://docs.flutter.dev/).
