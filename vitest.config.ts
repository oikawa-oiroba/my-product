import { defineConfig } from "vitest/config";
import react from "@vitejs/plugin-react";

// Vitestの設定
export default defineConfig({
  plugins: [react()],
  test: {
    environment: "jsdom",
    globals: true,
    setupFiles: ["./vitest.setup.ts"],
  },
  esbuild: {
    jsx: "automatic",
  },
});
