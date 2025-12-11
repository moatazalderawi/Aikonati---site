#!/usr/bin/env bash
set -euo pipefail

echo "Creating Aikonati scaffold files..."

# base dirs
mkdir -p aikonati-site
cd aikonati-site
mkdir -p src/components src/utils assets/originals

# download placeholder profile image (you can replace this later with the original)
echo "Downloading placeholder profile image..."
curl -L -o assets/originals/profile.jpg "https://www2.0zz0.com/2025/12/11/16/515316854.png" || echo "Warning: failed to download placeholder image, please add assets/originals/profile.jpg manually."

cat > README.md <<'EOF'
# Aikonati — أيقوناتي

Aikonati هو مشروع مفتوح المصدر لاستخراج أيقونات المواقع وتحليل الهوية البصرية باستخدام واجهة React + Tailwind. الهدف: استخراج favicons، استخراج اللون الأساسي، واجهة تصميم زجاجية (Glassmorphism) وبطاقة مطور ثلاثية الأبعاد، وتجهيزات لتكامل مع نماذج ذكاء اصطناعي لاحقًا.

المتطلبات
- Node.js 18+
- pnpm أو npm أو yarn

تشغيل محلي (مثال pnpm)
1. تثبيت الحزم:
   pnpm install

2. تشغيل بيئة التطوير:
   pnpm dev

ما الذي أُدرج هنا (موجز)
- React + Vite + TypeScript
- Tailwind CSS + PostCSS
- مكونات: Header، Extractor (favicons + color extraction)، DesignerCard (Glassmorphism 3D)
- أدوات مساعدة لاستخراج favicons بواسطة Google S2 وتوليد لون أساسي من الصورة
- ملفات إعداد جاهزة لبداية التطوير

ملاحظات أمنية وموافقة صور
- الصورة الشخصية يتم الاحتفاظ بالنسخة الأصلية داخل المستودع ولا تُعدّل دون موافقة خطية (انظر CHANGELOG.md و /assets/originals).
- جميع روابط التواصل تُفتح ب target="_blank" rel="noopener noreferrer".

خطوات مقترحة لاحقة
- إضافة وحدة خادم وسيط (proxy) لقراءة meta tags وfavicon.ico عند الحاجة.
- تكامل مع نموذج AI (OpenAI/Local) لتحليل الشخصية واقتراح خطوط وشعارات نصية.
- مولد OG Image على الخادم أو باستخدام canvas-server-side.
- توليد تقرير Markdown قابل للتحميل.

LICENSE: MIT
EOF

cat > package.json <<'EOF'
{
  "name": "aikonati-site",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview",
    "lint": "eslint . --ext .ts,.tsx"
  },
  "dependencies": {
    "axios": "^1.5.0",
    "lucide-react": "^0.267.0",
    "react": "^18.2.0",
    "react-dom": "^18.2.0"
  },
  "devDependencies": {
    "@types/react": "^18.2.26",
    "@types/react-dom": "^18.2.10",
    "autoprefixer": "^10.4.14",
    "postcss": "^8.4.24",
    "tailwindcss": "^3.4.8",
    "typescript": "^5.5.0",
    "vite": "^5.0.0"
  }
}
EOF

cat > tailwind.config.cjs <<'EOF'
module.exports = {
  content: [
    "./index.html",
    "./src/**/*.{ts,tsx}"
  ],
  theme: {
    extend: {
      colors: {
        glass: 'rgba(255, 255, 255, 0.08)'
      }
    }
  },
  plugins: []
}
EOF

cat > postcss.config.cjs <<'EOF'
module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {}
  }
}
EOF

cat > index.html <<'EOF'
<!doctype html>
<html lang="ar" dir="rtl">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Aikonati — أيقوناتي</title>
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.tsx"></script>
  </body>
</html>
EOF

cat > src/main.tsx <<'EOF'
import React from "react";
import { createRoot } from "react-dom/client";
import "./styles.css";
import App from "./App";

createRoot(document.getElementById("root")!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
EOF

cat > src/styles.css <<'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

/* Basic glassmorphism background */
body {
  @apply bg-gradient-to-b from-slate-900 to-slate-800 text-slate-100;
  font-family: Inter, system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial;
}

/* glass card */
.glass {
  background: rgba(255,255,255,0.04);
  backdrop-filter: blur(8px) saturate(120%);
  -webkit-backdrop-filter: blur(8px) saturate(120%);
  border: 1px solid rgba(255,255,255,0.08);
}

/* 3D card specifics */
.card-3d {
  perspective: 1200px;
  transform-style: preserve-3d;
  -webkit-tap-highlight-color: transparent;
  box-shadow: 0 8px 30px rgba(2,6,23,0.6);
}

/* profile frame — elevated shadow and subtle inner glow */
.profile-frame {
  box-shadow: 0 12px 30px rgba(2,6,23,0.6), 0 2px 6px rgba(0,0,0,0.4);
  border: 1px solid rgba(255,255,255,0.06);
  overflow: hidden;
}

/* make images non-selectable and performant */
.profile-frame img {
  user-select: none;
  -webkit-user-drag: none;
  transform-origin: center center;
  backface-visibility: hidden;
}

/* small responsive tweak */
@media (max-width: 520px) {
  .card-3d {
    width: 92%;
    transform: none !important; /* avoid heavy transforms on small devices */
  }
}
EOF

cat > src/App.tsx <<'EOF'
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
EOF

cat > src/components/Extractor.tsx <<'EOF'
import React, { useState } from "react";
import { getFaviconUrls } from "../utils/favicon";
import { getDominantColorHexFromUrl } from "../utils/colors";

export default function Extractor() {
  const [url, setUrl] = useState("");
  const [loading, setLoading] = useState(false);
  const [icons, setIcons] = useState<string[]>([]);
  const [color, setColor] = useState<string | null>(null);
  const sizes = [16, 32, 64, 128, 180];

  async function handleExtract(e?: React.FormEvent) {
    e?.preventDefault();
    if (!url) return;
    setLoading(true);
    setIcons([]);
    setColor(null);

    try {
      const faviconUrls = getFaviconUrls(url, sizes);
      setIcons(faviconUrls);

      // try to determine dominant color from the largest icon available
      const best = faviconUrls.find(u => u.includes("/180")) ?? faviconUrls[0];
      if (best) {
        const hex = await getDominantColorHexFromUrl(best);
        setColor(hex);
      }
    } catch (err) {
      console.error(err);
      alert("حدث خطأ أثناء الاستخراج. تحقق من الرابط وجرب مرة أخرى.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <div className="glass p-6 rounded-xl shadow-lg">
      <form onSubmit={handleExtract} className="flex gap-3 items-center">
        <input
          aria-label="Site URL"
          dir="ltr"
          value={url}
          onChange={(e) => setUrl(e.target.value)}
          placeholder="https://example.com"
          className="flex-1 px-4 py-3 rounded-md bg-transparent border border-white/10 focus:outline-none"
        />
        <button
          type="submit"
          className="px-4 py-2 rounded-md glass"
          disabled={loading}
        >
          {loading ? "...جاري الاستخراج" : "استخراج"}
        </button>
      </form>

      <div className="mt-6 grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="col-span-2">
          <h3 className="font-semibold mb-2">الأيقونات</h3>
          <div className="flex gap-3 flex-wrap items-center">
            {icons.map((src, i) => (
              <div key={i} className="flex flex-col items-center">
                <img src={src} alt={`favicon-${i}`} width={64} height={64} className="rounded-md border" />
                <a href={src} target="_blank" rel="noopener noreferrer" className="text-xs mt-1 text-slate-300">فتح / تحميل</a>
              </div>
            ))}
            {!icons.length && <div className="text-slate-400">لا يوجد أيقونات حتى الآن</div>}
          </div>
        </div>

        <div>
          <h3 className="font-semibold mb-2">اللون الأساسي</h3>
          <div className="p-4 rounded-md border border-white/5">
            {color ? (
              <div className="flex items-center gap-3">
                <div style={{ background: color }} className="w-12 h-12 rounded-md border" />
                <div>
                  <div className="text-sm">{color}</div>
                  <button
                    onClick={() => navigator.clipboard.writeText(color)}
                    className="mt-2 px-2 py-1 rounded-md glass text-xs"
                  >
                    نسخ الكود
                  </button>
                </div>
              </div>
            ) : (
              <div className="text-slate-400">لا يوجد لون حتى الآن</div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
EOF

cat > src/components/DesignerCard.tsx <<'EOF'
import React, { useRef, useState, useEffect } from "react";
import {
  IconInstagram,
  IconFacebook,
  IconYoutube,
  IconTiktok,
  IconMail,
} from "lucide-react";

type Social = { Icon: any; href: string; label: string };

/**
 * Interactive 3D Panel — اقتراح B
 * - تأثير ميل ثلاثي الأبعاد عند تحريك الماوس فوق البطاقة.
 * - بارالاكس للصورة الداخلية.
 * - أزرار تفاعلية مع tooltips وفتح الروابط في تبويب جديد مع rel="noopener noreferrer".
 * - يراعي RTL/EN (direction يُدار من الـ parent أو عبر CSS).
 */

export default function DesignerCard({ onClose }: { onClose?: () => void }) {
  const socials: Social[] = [
    { Icon: IconInstagram, href: "https://www.instagram.com/moataz_abuwadih", label: "Instagram" },
    { Icon: IconFacebook, href: "https://www.facebook.com/moatazabuwadih", label: "Facebook" },
    { Icon: IconTiktok, href: "https://www.tiktok.com/@moataz_abuwadih", label: "TikTok" },
    { Icon: IconYoutube, href: "https://www.youtube.com/@moataz_abuwadih", label: "YouTube" },
    { Icon: IconMail, href: "mailto:moataz@example.com", label: "Email" },
  ];

  const cardRef = useRef<HTMLDivElement | null>(null);
  const imgRef = useRef<HTMLDivElement | null>(null);
  const [style, setStyle] = useState<Record<string, string>>({});
  const [imgStyle, setImgStyle] = useState<Record<string, string>>({});
  const [isHover, setIsHover] = useState(false);
  const profileUrl = "https://x.com/moataz_abuwadih?s=20";

  useEffect(() => {
    // reset on unmount
    return () => {
      setStyle({});
      setImgStyle({});
    };
  }, []);

  function handleMouseMove(e: React.MouseEvent) {
    const el = cardRef.current;
    if (!el) return;
    const rect = el.getBoundingClientRect();
    const px = (e.clientX - rect.left) / rect.width; // 0..1
    const py = (e.clientY - rect.top) / rect.height; // 0..1
    const rotateY = (px - 0.5) * 18; // -9 .. 9 deg
    const rotateX = -(py - 0.5) * 14; // -7 .. 7 deg
    const scale = 1.02;

    setStyle({
      transform: `perspective(900px) rotateX(${rotateX}deg) rotateY(${rotateY}deg) scale(${scale})`,
      transition: "transform 120ms linear",
      willChange: "transform",
    });

    // image parallax (move opposite slightly)
    const imgTx = (px - 0.5) * -12; // -6 .. 6 px
    const imgTy = (py - 0.5) * -8; // -4 .. 4 px
    setImgStyle({
      transform: `translate3d(${imgTx}px, ${imgTy}px, 18px) scale(1.03)`,
      transition: "transform 120ms linear",
      willChange: "transform",
    });
  }

  function handleMouseLeave() {
    setIsHover(false);
    setStyle({
      transform: `perspective(900px) rotateX(0deg) rotateY(0deg) scale(1)`,
      transition: "transform 400ms cubic-bezier(.2,.8,.2,1)",
    });
    setImgStyle({
      transform: `translate3d(0,0,0) scale(1)`,
      transition: "transform 400ms cubic-bezier(.2,.8,.2,1)",
    });
  }

  function handleMouseEnter() {
    setIsHover(true);
  }

  function copyProfileLink() {
    navigator.clipboard?.writeText(profileUrl).then(
      () => {
        // simple feedback; could be replaced with tooltip/snackbar
        const prev = document.title;
        document.title = "تم نسخ الرابط ✓";
        setTimeout(() => (document.title = prev), 1200);
      },
      () => {
        alert("فشل نسخ الرابط. يرجى نسخه يدوياً.");
      }
    );
  }

  return (
    <div
      className="card-3d glass p-6 rounded-2xl relative w-96"
      ref={cardRef}
      role="dialog"
      aria-modal="true"
      onMouseMove={handleMouseMove}
      onMouseLeave={handleMouseLeave}
      onMouseEnter={handleMouseEnter}
      style={style}
    >
      <button
        onClick={onClose}
        aria-label="close"
        className="absolute top-4 left-4 text-slate-300"
        title="إغلاق"
      >
        ✕
      </button>

      <div className="flex flex-col items-center gap-4">
        <div
          className="profile-frame w-28 h-28 rounded-xl overflow-hidden border shadow-2xl bg-slate-800"
          style={{ transformStyle: "preserve-3d" }}
        >
          <div
            ref={imgRef}
            className="w-full h-full will-change-transform"
            style={imgStyle}
          >
            {/* الصورة الأصلية محفوطة في /assets/originals/profile.jpg */}
            <img
              src="/assets/originals/profile.jpg"
              alt="Moataz Abu Wadih Alderawi"
              className="w-full h-full object-cover"
              draggable={false}
            />
          </div>
        </div>

        <div className="text-center">
          <h3 className="font-bold">معتز أبو وديع الديراوي</h3>
          <p className="text-sm text-slate-300">Developer / Designer</p>
        </div>

        <div className="flex gap-3" role="group" aria-label="social links">
          {socials.map((s, i) => (
            <a
              key={i}
              aria-label={s.label}
              href={s.href}
              target="_blank"
              rel="noopener noreferrer"
              className="p-2 rounded-md glass"
              title={s.label}
            >
              <s.Icon size={18} />
            </a>
          ))}
        </div>

        <div className="w-full mt-2 flex justify-between">
          <button
            onClick={copyProfileLink}
            className="px-3 py-2 rounded-md glass text-sm"
            aria-label="copy profile link"
            title="نسخ رابط الملف"
          >
            نسخ الرابط
          </button>

          <a
            className="px-3 py-2 rounded-md glass text-sm"
            href={profileUrl}
            target="_blank"
            rel="noopener noreferrer"
            aria-label="open profile"
            title="فتح الملف في تبويب جديد"
          >
            فتح الملف
          </a>
        </div>

        <div className="mt-4 text-xs text-slate-400 text-center">
          تم الاحتفاظ بالنسخة الأصلية للصورة في <code>/assets/originals/profile.jpg</code>. لا تُجري أي
          تعديلات على ملامح الوجه أو لون البشرة دون موافقة خطية.
        </div>
      </div>
    </div>
  );
}
EOF

cat > src/utils/favicon.ts <<'EOF'
/**
 * أدوات مساعدة لتوليد روابط Google S2 favicons وتنسيقها.
 * استخدام Google S2 لتفادي قيود CORS عند الإمكان.
 */

export function normalizeUrl(input: string) {
  try {
    const u = new URL(input);
    return u.origin;
  } catch {
    // حاول إضافة https:// إن لم تتوفر
    try {
      const u = new URL("https://" + input);
      return u.origin;
    } catch {
      throw new Error("Invalid URL");
    }
  }
}

export function getFaviconUrls(siteUrl: string, sizes: number[] = [16, 32, 64, 128, 180]) {
  const origin = normalizeUrl(siteUrl);
  // Google S2 format: https://www.google.com/s2/favicons?sz=64&domain_url=example.com
  const urls = sizes.map(s => `https://www.google.com/s2/favicons?sz=${s}&domain_url=${encodeURIComponent(origin)}`);
  // also include domain + /favicon.ico fallback
  urls.push(`${origin}/favicon.ico`);
  return urls;
}
EOF

cat > src/utils/colors.ts <<'EOF'
/**
 * استخراج اللون السائد (تقريبي) من صورة عبر canvas.
 * ملاحظات:
 * - Google S2 يسمح بالاستخدام بدون قيود CORS عادةً.
 * - هذه دالة بسيطة: تحجيم الصورة إلى 20x20 ثم حساب متوسط RGB.
 */

export function rgbToHex(r: number, g: number, b: number) {
  const toHex = (n: number) => n.toString(16).padStart(2, "0");
  return `#${toHex(r)}${toHex(g)}${toHex(b)}`;
}

export async function getDominantColorHexFromUrl(url: string): Promise<string> {
  return new Promise((resolve, reject) => {
    const img = new Image();
    img.crossOrigin = "anonymous";
    img.onload = () => {
      try {
        const canvas = document.createElement("canvas");
        const w = 20, h = 20;
        canvas.width = w;
        canvas.height = h;
        const ctx = canvas.getContext("2d");
        if (!ctx) throw new Error("Canvas not supported");
        ctx.drawImage(img, 0, 0, w, h);
        const data = ctx.getImageData(0, 0, w, h).data;
        let r = 0, g = 0, b = 0, count = 0;
        for (let i = 0; i < data.length; i += 4) {
          const alpha = data[i + 3];
          if (alpha === 0) continue;
          r += data[i];
          g += data[i + 1];
          b += data[i + 2];
          count++;
        }
        if (count === 0) return resolve("#777777");
        r = Math.round(r / count);
        g = Math.round(g / count);
        b = Math.round(b / count);
        resolve(rgbToHex(r, g, b));
      } catch (err) {
        reject(err);
      }
    };
    img.onerror = (e) => {
      reject(new Error("Failed to load image for color extraction"));
    };
    img.src = url;
  });
}
EOF

cat > CHANGELOG.md <<'EOF'
# Change Log

سجل التغييرات الخاص بالبطاقة والأصول (مطلوب حسب المواصفات).

- 2025-12-11: إنشاء بطاقة Glassmorphism 3D مبدئية وإضافة روابط التواصل.
- يجب حفظ النسخ الأصلية للصورة في /assets/originals/profile.jpg ولا تُعدّل دون موافقة خطية.
EOF

echo "All files created in ./aikonati-site"
echo "Next: cd aikonati-site  then run your preferred package manager to install deps (pnpm install / npm install)."
EOF