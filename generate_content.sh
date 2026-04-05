#!/bin/bash
# ============================================================
#  generate_content.sh — 集客コンテンツ自動生成（Pro/Maxプラン対応）
#  Claude Code経由 → API従量課金なし
#
#  使い方:
#    ./generate_content.sh "プロダクトの説明文"
# ============================================================
set -euo pipefail

GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'
log()  { echo -e "${CYAN}[$(date +%H:%M:%S)]${NC} $1"; }
ok()   { echo -e "${GREEN}✅ $1${NC}"; }

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUTPUT_DIR="content_output/${TIMESTAMP}"
mkdir -p "$OUTPUT_DIR"

if [ $# -ge 1 ]; then
  PRODUCT_INFO="$1"
else
  echo ""
  echo "📝 プロダクト情報を入力してください（Ctrl+Dで確定）:"
  echo ""
  PRODUCT_INFO=$(cat)
fi

echo ""
echo "══════════════════════════════════════════"
echo "  📝 集客コンテンツ自動生成"
echo "══════════════════════════════════════════"
echo ""

# 1. note記事
log "📰 note記事を生成中..."
claude -p "以下のプロダクト情報をもとに、noteに投稿する記事をMarkdown形式で書いてください。

## プロダクト情報
${PRODUCT_INFO}

## 記事の要件
- 2000〜3000字程度
- 構成: 読者の課題提起 → 解決策としてのプロダクト紹介 → 具体的な使い方 → まとめ
- ターゲット: 個人開発者・スタートアップ
- トーン: フレンドリーだが信頼感のある文体
- タイトルは目を引くものにする

Markdownのみを出力してください。" --print > "${OUTPUT_DIR}/note_article.md" 2>/dev/null
ok "note記事 → ${OUTPUT_DIR}/note_article.md"

# 2. ツイート
log "🐦 ツイート5本を生成中..."
claude -p "以下のプロダクト情報をもとに、X(Twitter)用のツイートを5本作成してください。

## プロダクト情報
${PRODUCT_INFO}

## 要件
- 各140字以内
- バリエーション: 課題共感型 / 実績型 / How-to型 / ストーリー型 / 限定感型
- 絵文字1〜2個、ハッシュタグ1〜2個ずつ
- --- で区切って番号付きで出力" --print > "${OUTPUT_DIR}/tweets.txt" 2>/dev/null
ok "ツイート → ${OUTPUT_DIR}/tweets.txt"

# 3. キャッチコピー
log "✨ キャッチコピーを生成中..."
claude -p "以下のプロダクト情報をもとに作成してください。

## プロダクト情報
${PRODUCT_INFO}

## 作成物
1. キャッチコピー（15字以内）× 3案
2. サブキャッチ（30字以内）× 3案
3. OGP用ディスクリプション（80字以内）× 2案

番号付きでシンプルに出力。" --print > "${OUTPUT_DIR}/catchcopy.txt" 2>/dev/null
ok "キャッチコピー → ${OUTPUT_DIR}/catchcopy.txt"

echo ""
echo "══════════════════════════════════════════"
echo "  ✅ コンテンツ生成完了!"
echo "  📁 出力先: ${OUTPUT_DIR}/"
echo "══════════════════════════════════════════"
echo ""
ls -la "${OUTPUT_DIR}/"
echo ""
