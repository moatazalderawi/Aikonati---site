# Aikonati — أيقوناتي

Aikonati هو مشروع مفتوح المصدر لاستخراج أيقونات المواقع وتحليل الهوية البصرية باستخدام واجهة React + Tailwind. الهدف: استخراج favicons، استخراج اللون الأساسي، واجهة تصميم زجاجية (Glassmorphism) وبطاقة مطور ثلاثية الأبعاد، وتجهيزات لتكامل مع نماذج ذكاء اصطناعي لاحقًا.

الملف يحتوي على scaffold ابتدائي لتشغيل الواجهة محليًا.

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
- تكامل مع نموذج AI (OpenAI/Local) لتحليل شخصية العلامة التجارية.
- مولد OG Image على الخادم أو باستخدام canvas-server-side.
- توليد تقرير Markdown قابل للتحميل.

LICENSE: MIT