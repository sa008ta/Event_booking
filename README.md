# Event Booking

## セットアップ

Ruby 3.4.13 と MySQL が必要です。`config/database.yml` に設定された
接続先を確認してください。開発・テスト用のMySQLユーザーを使う場合は、
そのユーザー名とパスワードを環境変数 `DB_USERNAME` と `DB_PASSWORD` に設定します。
設定しない場合は従来どおり root・パスワードなしで接続します。
開発・テスト環境では、プロジェクト直下の `.env` に設定しておくこともできます。
`.env` は Git に含まれません。

```dotenv
DB_USERNAME=event_booking_app
DB_PASSWORD=your_local_password
```

次のコマンドを実行してください。

```sh
bundle install
bin/rails db:prepare
bin/rails server
```

ログイン画面は `/`、新規登録画面は `/sign_up` です。
新規登録後はメールアドレスへ6桁の認証コードを送信します。コードの有効期限は15分で、
認証失敗は5回まで受け付け、認証完了後にログイン状態になります。
SMTP未設定の開発環境では、メールは `tmp/mail` に保存されます。
イベントと開催回は `db/seeds.rb` の初期データを使います。イベント一覧では、
各イベントの全開催日時・全開催場所と、開催回の定員の合計を表示します。
SC-03の開催回一覧では、各開催回の日時・場所・定員・残席・受付状態を表示します。
募集締め切り日時も表示し、締め切り後の開催回は予約できません。
予約処理はSC-04で行います。

## テスト

```sh
bin/rails test test/controllers/authentication_screens_controller_test.rb
```

## 前日リマインド

開催日の前日9:00に、以下のタスクを1日1回実行してください。

```sh
bin/rails reminders:send
```

Linux cronの例（Asia/Tokyo）:

```cron
CRON_TZ=Asia/Tokyo
0 9 * * * cd /path/to/event_booking && bin/rails reminders:send
```

無料のGmail SMTPを使う場合は、Gmailでアプリパスワードを作成し、`.env` に
以下を設定します。実パスワードやアプリパスワードはGitに入れません。

```dotenv
SMTP_ADDRESS=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your_account@gmail.com
SMTP_PASSWORD=your_google_app_password
SMTP_DOMAIN=gmail.com
MAIL_FROM=Event Booking <your_account@gmail.com>
```

SMTP未設定の開発環境では、メールは `tmp/mail` に保存されます。
メール認証とF-10リマインドは同じSMTP設定を共有します。
