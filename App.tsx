import React, { useState } from "react";
import { IconSun, IconMoon } from "lucide-react";
import Extractor from "./components/Extractor";
import DesignerCard from "./components/DesignerCard";

export default function App() {
  const [theme, setTheme] = useState<"dark" | "light">("dark");
  const [showProfile, setShowProfile] = useState(false);

  return (
    <div className="min-h-screen flex flex-col items-center p-6">
      <header className="w-full max-w-4xl flex items-center justify-between py-6">
        <div className="flex items-center gap-4">
          <img src="https://www2.0zz0.com/2025/12/11/16/515316854.png" alt="Aikonati" className="h-10 w-10 rounded-md" />
          <h1 className="text-xl font-semibold">Aikonati — أيقوناتي</h1>
        </div>
        <div className="flex items-center gap-4">
          <button
            aria-label="toggle theme"
            onClick={() => setTheme(t => t === "dark" ? "light" : "dark")}
            className="p-2 rounded-md glass"
          >
            {theme === "dark" ? <IconSun size={18} /> : <IconMoon size={18} />}
          </button>
          <button
            aria-label="about developer"
            onClick={() => setShowProfile(true)}
            className="px-3 py-2 rounded-md glass"
          >
            المصمم
          </button>
        </div>
      </header>

      <main className="w-full max-w-4xl">
        <section className="text-center mb-8">
          <h2 className="text-2xl font-bold">أدخل رابط الموقع لتحليل الهوية واستخراج الأيقونات</h2>
          <p className="mt-2 text-slate-300">سهل وسريع — بدون تسجيل</p>
        </section>

        <Extractor />
      </main>

      {showProfile && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
          <div className="absolute inset-0 bg-black/50" onClick={() => setShowProfile(false)} />
          <div className="relative z-10">
            <DesignerCard onClose={() => setShowProfile(false)} />
          </div>
        </div>
      )}

      <footer className="mt-12 text-sm text-slate-400">© {new Date().getFullYear()} Moataz Abu Wadih Alderawi</footer>
    </div>
  );
}