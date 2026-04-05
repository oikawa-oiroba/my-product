# プロジェクトルール

## 技術スタック
- フレームワーク: Next.js 15 (App Router)
- 言語: TypeScript (strict mode)
- スタイル: Tailwind CSS
- DB: Supabase (PostgreSQL)
- テスト: Vitest + Playwright

## コーディング規約
- 関数コンポーネントのみ使用
- エラーハンドリングは必ず実装
- 日本語コメントを付ける
- コミットメッセージは日本語で簡潔に
- 'use client' ディレクティブを必要なコンポーネントに付ける
- SSR環境ではlocalStorage等のブラウザAPIに直接アクセスしない

## テスト方針
- 全ての主要機能にユニットテスト
- E2Eテストは主要フローのみ
- テストは `npm test` で実行可能にする

## 禁止事項
- any 型の使用禁止
- console.log をプロダクションコードに残さない
- 未使用のimportを残さない
