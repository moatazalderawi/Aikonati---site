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