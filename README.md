# EOL Tracker

チームで使っている OSS / ランタイム / OS の **End-of-Life (EOL)** を一元管理する Rails 8 製の Web アプリです。
データソースは [endoflife.date](https://endoflife.date/) で、Google ログイン・複数チーム対応・期限が近づいたらメール通知。
セルフホスト前提、MIT ライセンスの OSS です。

## 主な機能

- Google アカウントでログイン
- 1 インスタンスで複数チームをホスト（チーム切替対応）
- `endoflife.date` から日次でプロダクト情報を同期
- チームごとに購読する (プロダクト, サイクル) を選択
- ダッシュボード（残日数の少ない順）
- 日別 EOL タイムライン（vis-timeline）
- 設定した日数（デフォルト 60 / 30 / 14 / 7 日前）で自動メール通知
- 同じ閾値での重複送信は `NotificationLog` でブロック

## 使い方（開発環境）

### 1. 依存

- Ruby 3.3+
- Node.js 20+
- SQLite 3

### 2. セットアップ（ホストで直接起動）

```bash
bundle install
cp .env.example .env       # GOOGLE_CLIENT_ID / GOOGLE_CLIENT_SECRET だけで OK
bin/rails db:setup
bin/dev                    # Rails + Tailwind の watch 起動
```

### 2'. セットアップ（Docker Compose）

ローカルに Ruby/Node を入れたくない場合はこちら。

```bash
cp .env.example .env       # GOOGLE_CLIENT_ID / GOOGLE_CLIENT_SECRET を設定
docker compose -f docker-compose.dev.yml up --build
# 別ターミナルで初回 DB セットアップ
docker compose -f docker-compose.dev.yml exec web bin/rails db:prepare
```

`http://localhost:3000` を開いて `Google でログイン` をクリック。

便利コマンド:

```bash
# Rails console
docker compose -f docker-compose.dev.yml exec web bin/rails console

# プロダクト同期（初回データ投入）
docker compose -f docker-compose.dev.yml exec web bin/rails runner "SyncProductsJob.perform_now"

# テスト
docker compose -f docker-compose.dev.yml exec web bin/rails test
```

### 3. プロダクト同期

初回はデータが空なので、コンソールから一度同期します:

```bash
bin/rails runner "SyncProductsJob.perform_now"
```

以降は production 環境で日次に自動実行されます（`config/recurring.yml`）。

### 4. メール（開発環境）

- ホスト直接起動: `letter_opener` がブラウザで自動的にプレビューを開きます。
- Docker Compose 起動: `tmp/mails/*.eml` に書き出されます（ホスト側でそのファイルを開いて確認）。
- 本番 SMTP に流したい場合は `.env` の SMTP_* を埋めて `RAILS_ENV=production` で起動してください。

## Google OAuth クライアントの作り方

1. [Google Cloud Console](https://console.cloud.google.com/) でプロジェクトを作成
2. 「API とサービス」→「認証情報」→「OAuth クライアント ID を作成」
3. アプリケーションタイプ: **Web アプリケーション**
4. **承認済みのリダイレクト URI** に以下を追加:
   - `http://localhost:3000/auth/google_oauth2/callback`（開発）
   - `https://<your-host>/auth/google_oauth2/callback`（本番）
5. 発行された `Client ID` / `Client Secret` を `.env` に設定

## デプロイ（Docker）

```bash
cp .env.example .env       # 値を埋める
echo "SECRET_KEY_BASE=$(bundle exec rails secret)" >> .env
docker compose up -d --build
docker compose exec web bin/rails db:prepare
docker compose exec web bin/rails runner "SyncProductsJob.perform_now"
```

## テスト

```bash
bin/rails test
```

## アーキテクチャ

```
Team ─< Membership >─ User
Team ─< Subscription >─ ProductCycle ─> Product
Team ── NotificationRule
Subscription ─< NotificationLog
```

主要コンポーネント:

| 領域 | 場所 |
| --- | --- |
| endoflife.date クライアント | `app/services/endoflife/` |
| 同期ジョブ | `app/jobs/sync_products_job.rb` |
| 通知ジョブ | `app/jobs/notification_dispatch_job.rb` |
| メーラー | `app/mailers/eol_mailer.rb` |
| 認証 | `config/initializers/omniauth.rb`, `app/controllers/sessions_controller.rb` |
| 定期実行 | `config/recurring.yml`（Solid Queue） |

## ライセンス

MIT
