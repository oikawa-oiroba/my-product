import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "My Product",
  description: "My Product App",
};

// ルートレイアウト
export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="ja">
      <body>{children}</body>
    </html>
  );
}
