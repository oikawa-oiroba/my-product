# 🤖 AI 自動開発パイプライン

Mac mini M4 + Claude Code（Pro/Maxプラン）で動く、  
**API従量課金ゼロ**の自動開発 & 集客コンテンツ生成システム。

## できること

```
あなたの指示（自然言語）
    ↓
① Claude Code がコードを自動生成
    ↓
② テスト実行 → 失敗したら自動修正（最大5回ループ）
    ↓
③ Git 自動コミット & Push
    ↓
④ note記事・ツイート・キャッチコピーを自動生成
```

**すべて Claude Pro（$20/月）の定額枠内で動作します。**

---

## セットアップ（初回のみ・約15分）

### 1. 前提ツールの確認

```bash
# すでに入っているか確認
git --version       # Git
node --version      # Node.js 18+
```

未インストールの場合：
```bash
# Homebrew（未導入なら）
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Node.js
brew install node
```

### 2. Claude Code のインストール

3つの方法から選択：

```bash
# 方法A: ネイティブインストーラー（推奨・Node.js不要）
curl -fsSL https://cli.claude.com/install.sh | sh

# 方法B: Homebrew
brew install --cask claude-code

# 方法C: npm
npm install -g @anthropic-ai/claude-code
```

### 3. Claude Code の認証

```bash
claude
# → ブラウザが開く → Claude.ai アカウントでログイン
# → Pro ($20/月) 以上のプランが必要
```

### 4. このツールキットの設置

```bash
# プロジェクトフォルダに移動（または新規作成）
mkdir ~/projects/my-product && cd ~/projects/my-product
git init

# ファイルをコピー
cp /path/to/ai-auto-dev/{auto_dev.sh,generate_content.sh,ship.sh,CLAUDE.md} .

# 実行権限を付与
chmod +x auto_dev.sh generate_content.sh ship.sh
```

### 5. CLAUDE.md をカスタマイズ

```bash
# 自分のプロジェクトに合わせて編集
nano CLAUDE.md
```

技術スタック・コーディング規約・テスト方針を記述しておくと、  
Claude Code の出力精度が大きく向上します。

---

## 使い方

### 🚀 フルパイプライン（開発 + コンテンツ）

```bash
./ship.sh \
  "ユーザー認証をSupabase Authで実装して" \
  "AIチャットSaaS。月額980円。個人開発者向け。"
```

### ⚡ 開発のみ

```bash
./auto_dev.sh "ダッシュボードページをChartjsで作成して"
```

### 📝 コンテンツ生成のみ

```bash
./generate_content.sh "Next.jsで作ったAIチャットアプリ。月額980円のSaaS。"
```

### 🎛 カスタマイズ

```bash
# リトライ回数を変更
MAX_RETRIES=3 ./auto_dev.sh "..."

# テストコマンドを変更（Python）
TEST_CMD="pytest" ./auto_dev.sh "..."

# Git Pushをスキップ
AUTO_PUSH=false ./auto_dev.sh "..."

# 開発スキップ、コンテンツのみ
SKIP_DEV=true ./ship.sh "" "プロダクト説明"
```

---

## ファイル構成

```
my-product/
├── CLAUDE.md              ← AIへの指示書（必ずカスタマイズ）
├── auto_dev.sh            ← 開発 + テスト + Git 自動化
├── generate_content.sh    ← 集客コンテンツ生成
├── ship.sh                ← 全体統合パイプライン
├── src/                   ← AIが生成するソースコード
├── tests/                 ← 自動テスト
└── content_output/        ← 生成されたnote記事・ツイート
    └── 20260401_1430/
        ├── note_article.md
        ├── tweets.txt
        └── catchcopy.txt
```

---

## 料金

| プラン | 月額 | おすすめ |
|--------|------|----------|
| Pro | $20 | まずはここから。1日数時間の開発に十分 |
| Max 5x | $100 | Pro で制限に当たるようになったら |
| Max 20x | $200 | 終日使い倒すヘビーユーザー向け |

**API従量課金は一切発生しません。**  
すべてClaude Code CLI経由で実行するため、プランの定額内で完結します。

---

## よくある質問

**Q: Pro プランで本当に足りる？**  
→ 1日2〜3時間の開発なら十分。5時間ウィンドウの制限に2〜3回/週当たるならMaxへ。

**Q: テストフレームワークを変えたい**  
→ `TEST_CMD="pytest"` や `TEST_CMD="go test ./..."` のように環境変数で指定。

**Q: コンテンツの品質を上げたい**  
→ `generate_content.sh` 内のプロンプトを調整。ペルソナやトーンを詳しく指定するほど良い。

**Q: チームで使いたい**  
→ このツールキットをGitリポジトリに含めて共有。各メンバーが自分のClaude Codeで実行。

---

## 注意事項

- `--dangerously-skip-permissions` はファイル操作を無確認で実行します。  
  信頼できるタスクのみに使用してください。
- Claude Code と Claude チャットは同じ使用枠を共有します。
- 生成されたコンテンツは必ず人間がレビューしてから公開してください。
