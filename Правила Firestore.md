# Правила Firestore

Имя проекта в консоли может быть любым. Эти правила от него не зависят.

Куда вставлять: консоль Firebase, ваш проект, раздел баз данных, Firestore, вкладка Rules. Выделить всё, что там уже есть, вставить блок ниже и опубликовать.

Пока база в рабочем режиме, клиенту отказано и в чтении, и в записи. После публикации приложение сможет читать и создавать документы. Коллекции заранее создавать не нужно: они появляются с первой успешной записи.

Сверху общие проверки, дальше два блока: записка и лайк. Строки `allow` — это разрешения, подробности лежат в функциях. Текст записки после публикации не меняется и не удаляется. Двигается только `likeCount`, на 1. Лайк создаёт и удаляет только его владелец.

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function signedIn() {
      return request.auth != null;
    }

    function incoming() {
      return request.resource.data;
    }

    function existing() {
      return resource.data;
    }

    function changedOnly(field) {
      return incoming().diff(existing()).affectedKeys().hasOnly([field]);
    }

    match /notes/{noteId} {
      function newNote() {
        let data = incoming();
        return data.keys().hasOnly(['text', 'authorId', 'authorEmail', 'createdAt', 'likeCount'])
          && data.text is string
          && data.text.size() > 0
          && data.text.size() <= 140
          && data.authorId == request.auth.uid
          && data.authorEmail == request.auth.token.email
          && data.createdAt == request.time
          && data.likeCount == 0;
      }

      function likeStep() {
        let next = incoming().likeCount;
        let previous = existing().likeCount;
        return changedOnly('likeCount')
          && next is int
          && (next == previous + 1 || next == previous - 1);
      }

      allow read: if true;
      allow create: if signedIn() && newNote();
      allow update: if signedIn() && likeStep();
      allow delete: if false;
    }

    match /likes/{likeId} {
      function newLike() {
        let data = incoming();
        return likeId == data.noteId + '_' + request.auth.uid
          && data.keys().hasOnly(['noteId', 'userId'])
          && data.userId == request.auth.uid
          && data.noteId is string;
      }

      function ownLike() {
        return existing().userId == request.auth.uid;
      }

      allow read: if signedIn();
      allow create: if signedIn() && newLike();
      allow delete: if signedIn() && ownLike();
      allow update: if false;
    }
  }
}
```
