# Доска

Учебный проект лекции Firebase. Экраны и MVVM с первого тега. Firebase подключается по одному сервису.

Открыть `Board.xcodeproj`. Схема `Board`, симулятор iPhone.

`step-00-shell` — экраны без Firebase, данные в памяти. `step-01-firebase` — SDK и `FirebaseClient`, поведение то же. `step-02-auth` — вход и регистрация в Authentication. `step-03-notes` — лента в Firestore. Лайк на этом теге ещё локальный, снимок ленты его перезатирает. `step-04-likes` — лайк и избранное в Firestore. `step-05-analytics` — события `board_open`, `login`, `note_added`, `note_liked`. В схеме запуска включён `-FIRAnalyticsDebugEnabled`. `GoogleService-Info.plist` в git не входит: его кладут в `Board/` локально. GitHub пока нет.

```bash
git checkout step-00-shell
git checkout step-02-auth
```

На `step-00` учебный аккаунт `ada@lecture.test` / `lecture` живёт только в памяти запуска и уже лайкнул записку «Берём Firestore, не свой сервер». С `step-02` этого пользователя нет, пока его не создать на экране регистрации: тогда он появляется в консоли Authentication. Лайк Ады привязан к локальному uid и в избранном нового аккаунта не виден.
