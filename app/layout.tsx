import type { Metadata, Viewport } from "next";
import { Inter, Lora, Playfair_Display } from "next/font/google";
import { Providers } from "@/lib/providers";
import "./globals.css";

const inter = Inter({ subsets: ["latin", "latin-ext"], variable: "--font-inter" });
const lora = Lora({ subsets: ["latin", "latin-ext"], variable: "--font-lora" });
const playfair = Playfair_Display({ subsets: ["latin", "latin-ext"], variable: "--font-playfair" });

export const metadata: Metadata = {
  applicationName: "Nesst",
  title: { default: "Nesst", template: "%s — Nesst" },
  description: "Za parove u vjeri",
  manifest: "/manifest.json",
  appleWebApp: {
    capable: true,
    statusBarStyle: "default",
    title: "Nesst",
  },
};

export const viewport: Viewport = {
  themeColor: "#1A1A2E",
  width: "device-width",
  initialScale: 1,
  maximumScale: 1,
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="hr" className={`${inter.variable} ${lora.variable} ${playfair.variable}`}>
      <body className="bg-bg font-sans text-brand antialiased">
        <Providers>{children}</Providers>
      </body>
    </html>
  );
}
