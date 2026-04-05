#!/bin/bash
# ============================================================
#  ship.sh v2 — ワンコマンドで全自動パイプライン
#  開発 → テスト → ビルド → ヘルスチェック → Git → コンテンツ生成
#  Claude Pro/Max 完全対応（API従量課金ゼロ）
#
#  使い方:
#    ./ship.sh "開発タスク" "プロダクト説明"
#    ./ship.sh "開発タスク"                     # コンテンツ生成なし
#
#  例:
#    ./ship.sh \
#      "LPをTailwindで作成。ヒーロー・機能紹介・料金セクション" \
#      "AIチャットSaaS。月額980円。個人開発者向け。"
# ============================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

BOLD='\033[1m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

if [ $# -lt 1 ]; then
  echo ""
  echo -e "${BOLD}ship.sh v2 — AI自動開発パイプライン（デバッグ自動化対応）${NC}"
  echo ""
  echo "使い方:"
  echo "  ./ship.sh \"開発タスク\" [\"プロダクト説明\"]"
  echo ""
  echo "例:"
  echo "  ./ship.sh \"ToDoアプリをNext.jsで作成\""
  echo "  ./ship.sh \"LP作成\" \"月額980円のAI SaaS\""
  echo ""
  echo "環境変数:"
  echo "  MAX_RETRIES=3      修正リトライ回数（デフォルト: 5）"
  echo "  TEST_CMD=\"pytest\"   テストコマンド"
  echo "  SKIP_TEST=true     テストをスキップ"
  echo "  SKIP_BUILD=true    ビルドチェックをスキップ"
  echo "  SKIP_SERVER=true   dev serverチェックをスキップ"
  echo "  SKIP_DEV=true      開発フェーズ全体をスキップ"
  echo "  SKIP_CONTENT=true  コンテンツ生成をスキップ"
  echo "  AUTO_PUSH=false    Git Pushをスキップ"
  echo ""
  exit 1
fi

DEV_TASK="$1"
PRODUCT_DESC="${2:-}"
SKIP_DEV="${SKIP_DEV:-false}"
SKIP_CONTENT="${SKIP_CONTENT:-false}"
START_TIME=$(date +%s)

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║  🤖 AI AUTO DEV PIPELINE v2             ║"
echo "║  自動デバッグ対応 — API課金ゼロ          ║"
echo "╚══════════════════════════════════════════╝"
echo ""
echo -e "${CYAN}開始:${NC} $(date '+%Y-%m-%d %H:%M:%S')"
echo -e "${CYAN}タスク:${NC} ${DEV_TASK}"
[ -n "$PRODUCT_DESC" ] && echo -e "${CYAN}コンテンツ:${NC} ${PRODUCT_DESC}"
echo ""

# ---------- 開発 ----------
if [ "$SKIP_DEV" = "false" ]; then
  echo -e "${BOLD}━━━ 開発・テスト・デバッグ・Git ━━━${NC}"
  echo ""
  "$SCRIPT_DIR/auto_dev.sh" "$DEV_TASK"
else
  echo -e "${YELLOW}⏭  開発フェーズをスキップ${NC}"
fi

# ---------- コンテンツ生成 ----------
if [ "$SKIP_CONTENT" = "false" ] && [ -n "$PRODUCT_DESC" ]; then
  echo ""
  echo -e "${BOLD}━━━ 集客コンテンツ生成 ━━━${NC}"
  echo ""
  "$SCRIPT_DIR/generate_content.sh" "$PRODUCT_DESC"
elif [ -z "$PRODUCT_DESC" ]; then
  echo ""
  echo -e "${YELLOW}⏭  プロダクト説明なし → コンテンツ生成スキップ${NC}"
fi

# ---------- 完了 ----------
END_TIME=$(date +%s)
ELAPSED=$((END_TIME - START_TIME))
MINUTES=$((ELAPSED / 60))
SECONDS_R=$((ELAPSED % 60))

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║  🎉 ALL DONE!                           ║"
echo "╚══════════════════════════════════════════╝"
echo ""
echo -e "  ${CYAN}所要時間:${NC} ${MINUTES}分${SECONDS_R}秒"
echo -e "  ${CYAN}課金:${NC}    なし（Pro/Maxプラン定額内）"
echo -e "  ${CYAN}ログ:${NC}    logs/ フォルダを確認"
echo ""
