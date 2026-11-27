# 人物管理アプリ

インスタアカウント・顔写真・タグ・プロフィールを登録し、年齢・身長・国籍・タグで絞り込み／並び替えできる人物管理アプリです。
複数の端末・メンバーで同じデータを共有できます。

## 構成

| 役割 | サービス | 費用 |
|---|---|---|
| 画面（静的サイト） | GitHub Pages | 無料 |
| データベース | Supabase (PostgreSQL) | 無料枠あり |
| 写真の保存 | Supabase Storage（非公開バケット） | 無料枠 1GB |
| ログイン | Supabase Auth（メール＋パスワード） | 無料 |

```
public/            ← 公開される画面（index.html, config.js）
supabase/schema.sql← テーブル・権限・写真バケットの作成SQL
.github/workflows/ ← main に push すると GitHub Pages に自動デプロイ
```

データはすべてログインしたメンバーだけが読み書きできます（Row Level Security）。
写真は非公開バケットに保存され、表示には1時間だけ有効な署名付きURLを使います。

## セットアップ

### 1. Supabase

1. https://supabase.com でプロジェクトを作成（リージョンは Tokyo 推奨）
2. **SQL Editor** で `supabase/schema.sql` の中身を貼り付けて実行
3. **Authentication > Sign In / Providers** で「Allow new users to sign up」を **オフ**
   （知らない人が勝手にアカウントを作れないようにするため）
4. **Authentication > Users > Add user** で、使うメンバーのメールアドレスとパスワードを登録
5. **Project Settings > API** の `Project URL` と `anon public` キーを `public/config.js` に書き込む

### 2. 手元で動作確認

```bash
python3 -m http.server 8765 --directory public
```

http://localhost:8765 を開いてログインします。

### 3. GitHub Pages で公開

1. GitHub で新しいリポジトリを作成し、このフォルダを push
   ```bash
   git init -b main
   git add .
   git commit -m "人物管理アプリ"
   git remote add origin https://github.com/<ユーザー名>/<リポジトリ名>.git
   git push -u origin main
   ```
2. リポジトリの **Settings > Pages > Source** を「GitHub Actions」に変更
3. push のたびに自動でデプロイされ、`https://<ユーザー名>.github.io/<リポジトリ名>/` で使えます

> **リポジトリの公開範囲について**: GitHub Free で Pages を使うにはリポジトリを public にする必要があります。
> 公開されるのは画面のコードと anon キーだけで、人物データや写真はログインしないと見られません。
> コードも非公開にしたい場合は、private リポジトリのまま Cloudflare Pages / Vercel / Netlify（いずれも無料枠あり）に
> `public` フォルダを公開ディレクトリとして接続してください。

## 旧ローカル版からの移行

旧版（ブラウザ内保存版）で「書き出し」した JSON を、新版でログイン後に「読み込み」すると、写真ごと Supabase に移せます。

## バックアップ

- 「書き出し」はプロフィールとタグの JSON です（写真は Supabase Storage に残ります）。
- 写真まで含めた完全なバックアップは Supabase の有料プランの自動バックアップか、Storage からのダウンロードで行ってください。
