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