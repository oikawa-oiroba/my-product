#!/bin/bash
# ============================================================
#  auto_dev.sh v2 — Claude Code 自動開発 + 自動デバッグ
#  Pro/Maxプラン対応（API従量課金ゼロ）
#
#  v1からの改良点:
#    - テスト失敗時の自動デバッグが賢くなった
#    - dev server起動 → 実際にアクセスしてエラー検知
#    - ビルドチェック（本番相当の検証）
#    - エラーログを自動でClaude Codeに渡して修正
#    - 全工程のログファイル出力
#
#  使い方:
#    ./auto_dev.sh "ユーザー認証をSupabase Authで実装して"
# ============================================================
set -euo pipefail

# ---------- 設定 ----------
MAX_RETRIES="${MAX_RETRIES:-5}"
TEST_CMD="${TEST_CMD:-npm test}"
BRANCH="${BRANCH:-main}"
AUTO_PUSH="${AUTO_PUSH:-true}"
SKIP_TEST="${SKIP_TEST:-false}"
SKIP_BUILD="${SKIP_BUILD:-false}"
SKIP_SERVER="${SKIP_SERVER:-false}"
DEV_CMD="${DEV_CMD:-npm run dev}"
DEV_PORT="${DEV_PORT:-3000}"
LOG_DIR="logs"
LOG_FILE="${LOG_DIR}/auto_dev_$(date +%Y%m%d_%H%M%S).log"

# ---------- 色付きログ ----------
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

log()  { local msg="[$(date +%H:%M:%S)] $1"; echo -e "${CYAN}${msg}${NC}"; echo "$msg" >> "$LOG_FILE"; }
ok()   { local msg="✅ $1"; echo -e "${GREEN}${msg}${NC}"; echo "$msg" >> "$LOG_FILE"; }
warn() { local msg="⚠️  $1"; echo -e "${YELLOW}${msg}${NC}"; echo "$msg" >> "$LOG_FILE"; }
err()  { local msg="❌ $1"; echo -e "${RED}${msg}${NC}"; echo "$msg" >> "$LOG_FILE"; }

# ---------- クリーンアップ ----------
cleanup() {
  if [ -n "${DEV_PID:-}" ] && kill -0 "$DEV_PID" 2>/dev/null; then
    kill "$DEV_PID" 2>/dev/null || true
    wait "$DEV_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT

# ---------- 引数チェック ----------
if [ $# -lt 1 ]; then
  echo ""
  echo -e "${BOLD}auto_dev.sh v2 — AI自動開発 + 自動デバッグ${NC}"
  echo ""
  echo "使い方: ./auto_dev.sh \"タスクの説明\""
  echo ""
  echo "例:"
  echo "  ./auto_dev.sh \"ログイン画面をNext.jsで作成して\""
  echo ""
  echo "環境変数:"
  echo "  MAX_RETRIES=3        リトライ回数（デフォルト: 5）"
  echo "  TEST_CMD=\"pytest\"    テストコマンド（デフォルト: npm test）"
  echo "  SKIP_TEST=true       テストをスキップ"
  echo "  SKIP_BUILD=true      ビルドチェックをスキップ"
  echo "  SKIP_SERVER=true     dev serverチェックをスキップ"
  echo "  AUTO_PUSH=false      Git Pushをスキップ"
  echo "  DEV_PORT=8080        dev serverのポート番号"
  echo ""
  exit 1
fi

TASK="$1"
mkdir -p "$LOG_DIR"

echo ""
echo "══════════════════════════════════════════"
echo "  🤖 AI AUTO DEV v2 — 自動デバッグ対応"
echo "  Claude Pro/Max — API課金ゼロ"
echo "══════════════════════════════════════════"
echo ""
log "📋 タスク: ${TASK}"
log "📝 ログ: ${LOG_FILE}"
echo ""

# ==========================================================
#  Phase 1: コード生成
# ==========================================================
log "⚡ Phase 1: Claude Code でコード生成中..."
echo ""

claude -p "$TASK" --dangerously-skip-permissions 2>&1 | tee -a "$LOG_FILE"

echo ""
ok "コード生成完了"

# ==========================================================
#  Phase 2: テスト & 自動修正ループ
# ==========================================================
if [ "$SKIP_TEST" = "true" ]; then
  warn "Phase 2: テストをスキップ（SKIP_TEST=true）"
else
  RETRY=0
  TEST_PASSED=false

  # テストが実行可能か確認
  if [ "$TEST_CMD" = "npm test" ] && ! grep -q '"test"' package.json 2>/dev/null; then
    warn "package.json に test スクリプトが未定義。テストをスキップ。"
    TEST_PASSED=true
  fi

  while [ "$TEST_PASSED" = false ] && [ $RETRY -lt $MAX_RETRIES ]; do
    RETRY=$((RETRY + 1))
    log "🧪 Phase 2: テスト実行中... (試行 ${RETRY}/${MAX_RETRIES})"
    echo ""

    TEST_OUTPUT=""
    if TEST_OUTPUT=$(eval "$TEST_CMD" 2>&1); then
      TEST_PASSED=true
      echo "" && ok "全テスト通過!"
    else
      echo "$TEST_OUTPUT" >> "$LOG_FILE"
      warn "テスト失敗 (試行 ${RETRY}/${MAX_RETRIES})"

      if [ $RETRY -lt $MAX_RETRIES ]; then
        ERROR_TAIL=$(echo "$TEST_OUTPUT" | tail -40)
        log "🔧 Claude Code で自動修正中..."
        echo ""
        claude -p "テストが失敗しました。以下のエラーを分析し、ソースコードを修正してください。修正後、同じテストが通ることを確認してください。

エラー出力:
${ERROR_TAIL}" --dangerously-skip-permissions 2>&1 | tee -a "$LOG_FILE"
        echo ""
      else
        err "${MAX_RETRIES}回修正しても解決できませんでした。"
        echo "" && echo "ログ: ${LOG_FILE}" && exit 1
      fi
    fi
  done
fi

# ==========================================================
#  Phase 3: ビルドチェック
# ==========================================================
if [ "$SKIP_BUILD" = "true" ]; then
  warn "Phase 3: ビルドチェックをスキップ"
else
  BUILD_RETRY=0
  BUILD_PASSED=false

  while [ "$BUILD_PASSED" = false ] && [ $BUILD_RETRY -lt $MAX_RETRIES ]; do
    BUILD_RETRY=$((BUILD_RETRY + 1))
    log "🔨 Phase 3: ビルドチェック中... (試行 ${BUILD_RETRY}/${MAX_RETRIES})"

    BUILD_OUTPUT=""
    if [ -f "package.json" ] && grep -q '"build"' package.json 2>/dev/null; then
      if BUILD_OUTPUT=$(npm run build 2>&1); then
        BUILD_PASSED=true
        ok "ビルド成功!"
      else
        echo "$BUILD_OUTPUT" >> "$LOG_FILE"
        warn "ビルド失敗 (試行 ${BUILD_RETRY}/${MAX_RETRIES})"

        if [ $BUILD_RETRY -lt $MAX_RETRIES ]; then
          ERROR_TAIL=$(echo "$BUILD_OUTPUT" | tail -40)
          log "🔧 Claude Code でビルドエラーを修正中..."
          echo ""
          claude -p "ビルドが失敗しました。以下のエラーを分析し、修正してください。

エラー出力:
${ERROR_TAIL}" --dangerously-skip-permissions 2>&1 | tee -a "$LOG_FILE"
          echo ""
        else
          err "ビルドエラーを${MAX_RETRIES}回修正できませんでした。"
          echo "" && echo "ログ: ${LOG_FILE}" && exit 1
        fi
      fi
    else
      warn "build スクリプトが見つかりません。ビルドチェックをスキップ。"
      BUILD_PASSED=true
    fi
  done
fi

# ==========================================================
#  Phase 4: Dev Server 起動 & ヘルスチェック
# ==========================================================
if [ "$SKIP_SERVER" = "true" ]; then
  warn "Phase 4: dev serverチェックをスキップ"
else
  SERVER_RETRY=0
  SERVER_OK=false

  while [ "$SERVER_OK" = false ] && [ $SERVER_RETRY -lt $MAX_RETRIES ]; do
    SERVER_RETRY=$((SERVER_RETRY + 1))
    log "🌐 Phase 4: dev server ヘルスチェック... (試行 ${SERVER_RETRY}/${MAX_RETRIES})"

    # 既存のプロセスを停止
    if lsof -ti:${DEV_PORT} &>/dev/null; then
      kill $(lsof -ti:${DEV_PORT}) 2>/dev/null || true
      sleep 2
    fi

    # dev serverをバックグラウンド起動
    eval "$DEV_CMD" > "${LOG_DIR}/dev_server.log" 2>&1 &
    DEV_PID=$!

    # サーバーが起動するまで待機（最大30秒）
    WAIT=0
    while [ $WAIT -lt 30 ]; do
      if curl -s -o /dev/null -w "%{http_code}" "http://localhost:${DEV_PORT}" 2>/dev/null | grep -q "200"; then
        break
      fi
      sleep 2
      WAIT=$((WAIT + 2))
    done

    # ヘルスチェック
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:${DEV_PORT}" 2>/dev/null || echo "000")

    # サーバー停止
    kill "$DEV_PID" 2>/dev/null || true
    wait "$DEV_PID" 2>/dev/null || true
    unset DEV_PID

    if [ "$HTTP_CODE" = "200" ]; then
      SERVER_OK=true
      ok "dev server 正常起動! (HTTP ${HTTP_CODE})"
    else
      warn "dev server エラー (HTTP ${HTTP_CODE})"
      SERVER_LOG=$(cat "${LOG_DIR}/dev_server.log" 2>/dev/null | tail -30)
      echo "$SERVER_LOG" >> "$LOG_FILE"

      if [ $SERVER_RETRY -lt $MAX_RETRIES ]; then
        log "🔧 Claude Code でサーバーエラーを修正中..."
        echo ""
        claude -p "dev server (npm run dev) を起動したところ、HTTP ${HTTP_CODE} エラーが出ました。
以下の手順を実行してください:
1. npm run dev をバックグラウンドで起動
2. curl http://localhost:${DEV_PORT} でエラーを確認
3. エラーの原因を特定して修正
4. 修正後に再度 curl で200が返ることを確認
5. 最後にサーバーを停止

サーバーログ:
${SERVER_LOG}" --dangerously-skip-permissions 2>&1 | tee -a "$LOG_FILE"
        echo ""
      else
        err "dev serverエラーを${MAX_RETRIES}回修正できませんでした。"
        echo "" && echo "ログ: ${LOG_FILE}" && exit 1
      fi
    fi
  done
fi

# ==========================================================
#  Phase 5: Git コミット & Push
# ==========================================================
if git diff --quiet && git diff --cached --quiet; then
  warn "Phase 5: 変更なし。コミットをスキップ。"
else
  log "📦 Phase 5: Git コミット中..."
  git add -A

  DIFF_STAT=$(git diff --cached --stat)
  COMMIT_MSG=$(claude -p "以下のgit diffの統計情報から、日本語で簡潔なコミットメッセージを1行だけ出力してください。メッセージ本文のみ:

${DIFF_STAT}" --print 2>/dev/null || echo "feat: AI自動開発による変更")
  COMMIT_MSG=$(echo "$COMMIT_MSG" | head -1 | tr -d '\n')

  git commit -m "$COMMIT_MSG"
  ok "コミット完了: ${COMMIT_MSG}"

  if [ "$AUTO_PUSH" = "true" ]; then
    if git remote get-url origin &>/dev/null; then
      log "🚀 Git Push 中... (${BRANCH})"
      git push origin "$BRANCH" 2>&1 | tee -a "$LOG_FILE"
      ok "Push 完了!"
    else
      warn "リモート未設定。Pushスキップ。"
    fi
  fi
fi

# ==========================================================
#  完了
# ==========================================================
echo ""
echo "══════════════════════════════════════════"
echo "  ✅ 開発フェーズ完了!（全Phase通過）"
echo "══════════════════════════════════════════"
echo ""
echo "  📝 ログ: ${LOG_FILE}"
echo ""
