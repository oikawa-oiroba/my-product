"use client";

import { useState, useEffect, useRef, useCallback } from "react";
import type { Todo } from "../types/todo";

// フィルター種別
type Filter = "all" | "active" | "completed";

// localStorageのキー
const STORAGE_KEY = "todos";

export default function TodoApp() {
  const [todos, setTodos] = useState<Todo[]>([]);
  const [inputText, setInputText] = useState("");
  const [filter, setFilter] = useState<Filter>("all");
  // hydration完了フラグ（初回レンダリング時にlocalStorageへ書き込まないため）
  const isHydrated = useRef(false);

  // 初回マウント時にlocalStorageから読み込む（クライアントのみ）
  useEffect(() => {
    if (typeof window === 'undefined') return;
    try {
      const stored = localStorage.getItem(STORAGE_KEY);
      if (stored) {
        setTodos(JSON.parse(stored) as Todo[]);
      }
    } catch {
      // パースエラーまたはlocalStorage未対応は無視して空リストを使用
    }
    isHydrated.current = true;
  }, []);

  // todos変更時にlocalStorageへ保存（hydration後のみ）
  useEffect(() => {
    if (!isHydrated.current) return;
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(todos));
    } catch {
      // localStorage未対応環境では無視
    }
  }, [todos]);

  // ToDo追加
  const addTodo = useCallback(() => {
    const text = inputText.trim();
    if (!text) return;
    const newTodo: Todo = {
      id: crypto.randomUUID(),
      text,
      completed: false,
      createdAt: Date.now(),
    };
    setTodos((prev) => [newTodo, ...prev]);
    setInputText("");
  }, [inputText]);

  // Enterキーで追加
  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === "Enter") addTodo();
  };

  // 完了状態のトグル
  const toggleTodo = useCallback((id: string) => {
    setTodos((prev) =>
      prev.map((t) => (t.id === id ? { ...t, completed: !t.completed } : t))
    );
  }, []);

  // ToDo削除
  const deleteTodo = useCallback((id: string) => {
    setTodos((prev) => prev.filter((t) => t.id !== id));
  }, []);

  // 完了済みを一括削除
  const clearCompleted = useCallback(() => {
    setTodos((prev) => prev.filter((t) => !t.completed));
  }, []);

  // フィルター適用
  const filteredTodos = todos.filter((t) => {
    if (filter === "active") return !t.completed;
    if (filter === "completed") return t.completed;
    return true;
  });

  const activeCount = todos.filter((t) => !t.completed).length;
  const completedCount = todos.filter((t) => t.completed).length;

  return (
    <div className="min-h-screen bg-gray-100 py-12 px-4">
      <div className="mx-auto max-w-lg">
        <h1 className="mb-8 text-center text-4xl font-bold text-gray-800">
          ToDoリスト
        </h1>

        {/* 入力フォーム */}
        <div className="mb-4 flex gap-2">
          <input
            type="text"
            value={inputText}
            onChange={(e) => setInputText(e.target.value)}
            onKeyDown={handleKeyDown}
            placeholder="新しいToDoを入力..."
            className="flex-1 rounded-lg border border-gray-300 px-4 py-2 text-gray-800 shadow-sm focus:border-blue-500 focus:outline-none focus:ring-1 focus:ring-blue-500"
          />
          <button
            onClick={addTodo}
            disabled={!inputText.trim()}
            className="rounded-lg bg-blue-500 px-4 py-2 font-semibold text-white shadow-sm transition hover:bg-blue-600 disabled:cursor-not-allowed disabled:opacity-40"
          >
            追加
          </button>
        </div>

        {/* フィルタータブ */}
        <div className="mb-4 flex gap-1 rounded-lg bg-gray-200 p-1">
          {(["all", "active", "completed"] as Filter[]).map((f) => (
            <button
              key={f}
              onClick={() => setFilter(f)}
              className={`flex-1 rounded-md py-1 text-sm font-medium transition ${
                filter === f
                  ? "bg-white text-blue-600 shadow-sm"
                  : "text-gray-500 hover:text-gray-700"
              }`}
            >
              {f === "all" ? "すべて" : f === "active" ? "未完了" : "完了済み"}
            </button>
          ))}
        </div>

        {/* ToDoリスト */}
        <ul className="space-y-2">
          {filteredTodos.length === 0 && (
            <li className="rounded-lg bg-white px-4 py-6 text-center text-gray-400 shadow-sm">
              {filter === "completed"
                ? "完了済みのToDoはありません"
                : filter === "active"
                  ? "未完了のToDoはありません"
                  : "ToDoを追加してください"}
            </li>
          )}
          {filteredTodos.map((todo) => (
            <li
              key={todo.id}
              className="flex items-center gap-3 rounded-lg bg-white px-4 py-3 shadow-sm"
            >
              {/* チェックボックス */}
              <button
                onClick={() => toggleTodo(todo.id)}
                aria-label={todo.completed ? "未完了に戻す" : "完了にする"}
                className={`flex h-6 w-6 shrink-0 items-center justify-center rounded-full border-2 transition ${
                  todo.completed
                    ? "border-green-500 bg-green-500 text-white"
                    : "border-gray-300 hover:border-green-400"
                }`}
              >
                {todo.completed && (
                  <svg
                    className="h-3.5 w-3.5"
                    fill="none"
                    viewBox="0 0 24 24"
                    stroke="currentColor"
                    strokeWidth={3}
                  >
                    <path
                      strokeLinecap="round"
                      strokeLinejoin="round"
                      d="M5 13l4 4L19 7"
                    />
                  </svg>
                )}
              </button>

              {/* テキスト */}
              <span
                className={`flex-1 text-gray-800 ${todo.completed ? "text-gray-400 line-through" : ""}`}
              >
                {todo.text}
              </span>

              {/* 削除ボタン */}
              <button
                onClick={() => deleteTodo(todo.id)}
                aria-label="削除"
                className="text-gray-300 transition hover:text-red-400"
              >
                <svg
                  className="h-5 w-5"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                  strokeWidth={2}
                >
                  <path
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    d="M6 18L18 6M6 6l12 12"
                  />
                </svg>
              </button>
            </li>
          ))}
        </ul>

        {/* フッター */}
        {todos.length > 0 && (
          <div className="mt-4 flex items-center justify-between text-sm text-gray-500">
            <span>{activeCount}件の未完了</span>
            {completedCount > 0 && (
              <button
                onClick={clearCompleted}
                className="text-gray-400 transition hover:text-red-400"
              >
                完了済みを削除
              </button>
            )}
          </div>
        )}
      </div>
    </div>
  );
}
