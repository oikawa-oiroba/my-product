import { describe, it, expect, beforeEach, vi } from "vitest";
import { render, screen, fireEvent } from "@testing-library/react";
import TodoApp from "./TodoApp";

// crypto.randomUUIDのモック
const mockUUID = vi.fn(() => "test-uuid");
Object.defineProperty(globalThis, "crypto", {
  value: { randomUUID: mockUUID },
});

// localStorageのモック
const localStorageMock = (() => {
  let store: Record<string, string> = {};
  return {
    getItem: (key: string) => store[key] ?? null,
    setItem: (key: string, value: string) => {
      store[key] = value;
    },
    clear: () => {
      store = {};
    },
  };
})();
Object.defineProperty(window, "localStorage", { value: localStorageMock });

describe("TodoApp", () => {
  beforeEach(() => {
    localStorageMock.clear();
    mockUUID.mockReturnValue("test-uuid");
  });

  it("初期状態で空のリストが表示される", () => {
    render(<TodoApp />);
    expect(screen.getByText("ToDoを追加してください")).toBeInTheDocument();
  });

  it("ToDoを追加できる", () => {
    render(<TodoApp />);
    const input = screen.getByPlaceholderText("新しいToDoを入力...");
    fireEvent.change(input, { target: { value: "買い物をする" } });
    fireEvent.click(screen.getByText("追加"));
    expect(screen.getByText("買い物をする")).toBeInTheDocument();
  });

  it("Enterキーでも追加できる", () => {
    render(<TodoApp />);
    const input = screen.getByPlaceholderText("新しいToDoを入力...");
    fireEvent.change(input, { target: { value: "掃除をする" } });
    fireEvent.keyDown(input, { key: "Enter" });
    expect(screen.getByText("掃除をする")).toBeInTheDocument();
  });

  it("空白のみの入力では追加されない", () => {
    render(<TodoApp />);
    const input = screen.getByPlaceholderText("新しいToDoを入力...");
    fireEvent.change(input, { target: { value: "   " } });
    const addButton = screen.getByText("追加");
    expect(addButton).toBeDisabled();
  });

  it("ToDoを完了にできる", () => {
    render(<TodoApp />);
    const input = screen.getByPlaceholderText("新しいToDoを入力...");
    fireEvent.change(input, { target: { value: "テスト" } });
    fireEvent.click(screen.getByText("追加"));
    fireEvent.click(screen.getByRole("button", { name: "完了にする" }));
    expect(screen.getByText("テスト")).toHaveClass("line-through");
  });

  it("ToDoを削除できる", () => {
    render(<TodoApp />);
    const input = screen.getByPlaceholderText("新しいToDoを入力...");
    fireEvent.change(input, { target: { value: "削除するToDo" } });
    fireEvent.click(screen.getByText("追加"));
    fireEvent.click(screen.getByRole("button", { name: "削除" }));
    expect(screen.queryByText("削除するToDo")).not.toBeInTheDocument();
  });

  it("フィルターで未完了のみ表示できる", () => {
    render(<TodoApp />);
    const input = screen.getByPlaceholderText("新しいToDoを入力...");

    // 2件追加
    mockUUID.mockReturnValueOnce("uuid-1");
    fireEvent.change(input, { target: { value: "未完了のToDo" } });
    fireEvent.click(screen.getByText("追加"));

    mockUUID.mockReturnValueOnce("uuid-2");
    fireEvent.change(input, { target: { value: "完了のToDo" } });
    fireEvent.click(screen.getByText("追加"));

    // 2件目を完了にする
    const completeButtons = screen.getAllByRole("button", { name: "完了にする" });
    fireEvent.click(completeButtons[0]);

    // 未完了フィルター
    fireEvent.click(screen.getByText("未完了"));
    expect(screen.getByText("未完了のToDo")).toBeInTheDocument();
    expect(screen.queryByText("完了のToDo")).not.toBeInTheDocument();
  });

  it("完了済みを一括削除できる", () => {
    render(<TodoApp />);
    const input = screen.getByPlaceholderText("新しいToDoを入力...");

    fireEvent.change(input, { target: { value: "完了するToDo" } });
    fireEvent.click(screen.getByText("追加"));
    fireEvent.click(screen.getByRole("button", { name: "完了にする" }));

    fireEvent.click(screen.getByText("完了済みを削除"));
    expect(screen.queryByText("完了するToDo")).not.toBeInTheDocument();
  });
});
