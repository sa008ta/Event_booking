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
新規登録後は自動的にログインし、空白画面に移動します。
メール認証は未実装のため、現在はメールアドレスの所有確認を行いません。
イベントと開催回は `db/seeds.rb` の初期データを使います。イベント一覧では、
各イベントの全開催日時・全開催場所と、開催回の定員の合計を表示します。
SC-03の開催回一覧では、各開催回の日時・場所・定員・残席・受付状態を表示します。
予約処理は今後実装します。

## テスト

```sh
bin/rails test test/controllers/authentication_screens_controller_test.rb
```
