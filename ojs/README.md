# TIFT jurnallarini OJS 3.5 ga ko'chirish

Bu papkada hozirgi Django portalidagi jurnallar, sonlar va maqolalarni
**Open Journal Systems (OJS) 3.5** ga o'tkazish uchun kerakli hamma narsa bor:

| Fayl | Vazifasi |
|---|---|
| `journal/management/commands/export_ojs.py` | `manage.py export_ojs` — saytdagi ma'lumotlarni OJS Native XML'ga eksport qiladi |
| `journal/ojs_export.py` | XML quruvchi (Django'siz, test qilinadi) |
| `ojs/xsd/` | OJS 3.5 rasmiy sxemasi (pkp/ojs va pkp/pkp-lib `stable-3_5_0`), tekshirish uchun |
| `ojs/theme/tift/` | OJS uchun TIFT mavzusi (Default mavzu asosida, saytdagi rang va shriftlar) |
| `ojs/nginx-redirects.conf` | Eski manzillar → OJS manzillari (301), Google Scholar indeksi yo'qolmasligi uchun |
| `ojs/tests/test_ojs_export.py` | Eksportni sxema bo'yicha tekshiruvchi test |

## 1. Nima qayerga o'tadi

| Hozirgi sayt (Django) | OJS 3.5 |
|---|---|
| `Journal` (har bir jurnal) | Alohida jurnal (context), **path = slug** |
| `JournalIssue` | Issue (jild, son, yil, muqova, to'liq PDF — issue galley) |
| `Article` (chop etilgan) | Submission + publication, PDF galley, sahifalar, kalit so'zlar, annotatsiya (uz/ru/en) |
| `Article.authors` | Mualliflar (ism/familiya, tashkilot) |
| `ArticleCategory` | Section (bo'lim), qisqartmasi = yo'nalish kodi (masalan `08.00.00`) |
| `StaffMember` | `editorial_board.html` → "Editorial Team" sahifasi |
| Jurnal tavsifi, ISSN, talablar | `journal_settings.md` → Settings → Journal (qo'lda, 10 daqiqalik ish) |
| `Document` (me'yoriy hujjatlar) | `assets/documents/` + `documents.html` → Static Pages plagini |

**Avtomatik o'tmaydiganlar:**
- **Foydalanuvchi parollari.** Django va OJS parol xeshlari mos emas. Mualliflar OJS'da qayta ro'yxatdan o'tadi (yoki "Parolni tiklash").
- **Ko'rib chiqilayotgan (hali chop etilmagan) maqolalar va taqriz qaydlari.** Ularni eski tizimda yakunlash yoki OJS'ga QuickSubmit orqali qo'lda kiritish kerak.
- **Yangiliklar va konferensiyalar** → OJS "Announcements" yoki Static Pages ga qo'lda.
- Ko'rishlar/yuklab olishlar statistikasi (OJS o'z hisobini noldan boshlaydi).

## 2. Server talablari (OJS 3.5.0-x)

- PHP **8.2+** (8.3 ham bo'ladi), kengaytmalar: `pdo_pgsql` (yoki `pdo_mysql`), `mbstring`, `xml`, `intl`, `gd`, `zip`, `curl`, `fileinfo`
- Ma'lumotlar bazasi: **PostgreSQL 9.5+** (serverdagi PostgreSQL 16 mos) yoki MySQL 5.7.22+ / MariaDB
- Veb-server: nginx + php-fpm (hozirgi serverdagi nginx ishlatiladi)
- `files_dir` veb-ildizdan **tashqarida** (masalan `/var/ojs-files`)
- Cron: `php tools/runScheduledTasks.php` (har soatda)
- Eng so'nggi relizni oling: https://pkp.sfu.ca/software/ojs/download/ (3.5.0 LTS qatori)

## 3. Ko'chirish tartibi

### 3.1 OJS'ni o'rnatish (sinov manzilida)
Avval sinov subdomenida o'rnatamiz (masalan `ojs.tift.uz`), hozirgi sayt ishlab turaveradi.
`config.inc.php` da `restful_urls = On` qiling (redirektlar shunga moslangan).

### 3.2 Jurnallarni yaratish
Administration → Hosted Journals → Create Journal. Har bir jurnal uchun:
- **Path** = saytdagi slug (masalan `moliya`) — `journal_settings.md` da yozilgan
- Tillar: O'zbek (lotin, `uz_Latn`), Русский (`ru`), English (`en`). **English'ni albatta yoqing**:
  eksport muallif guruhini `Author`, fayl turini `Article Text` nomi bilan qidiradi.

### 3.3 Eksport (hozirgi serverda)
```bash
cd /home/devuser/apps/architect-edu/Tift_ojs_journal
./venv/bin/pip install lxml            # ixtiyoriy, --validate uchun
./venv/bin/python manage.py export_ojs --out ~/ojs_export --validate
```
Har bir jurnal uchun `~/ojs_export/<slug>/` papka hosil bo'ladi. Ekranda nechta son/maqola
chiqqani va ogohlantirishlar (fayli yo'q maqolalar, songa biriktirilmagan maqolalar) ko'rsatiladi.

Foydali parametrlar:
- `--journal moliya` — faqat bitta jurnal
- `--embed` — PDF'lar XML ichiga joylanadi (OJS veb-interfeysi orqali yuklash uchun; katta fayllar uchun tavsiya etilmaydi)
- `--name-order given-first` — mualliflar "Ism Familiya" tartibida yozilgan bo'lsa
- `--locale uz=uz` — o'zbekcha matnlar kirillda bo'lsa

### 3.4 Import (OJS serverida)
```bash
OJS_DIR=/var/www/ojs ADMIN=admin ~/ojs_export/moliya/import.sh
```
Skript har bir sonni `tools/importExport.php NativeImportExportPlugin import` orqali yuklaydi.
Xato bo'lsa — o'sha son XML faylini tuzatib, faqat uni qayta yuklash mumkin.

### 3.5 Sozlamalar va dizayn
1. `journal_settings.md` dagi matnlarni Settings → Journal / Workflow → Author Guidelines ga qo'ying.
2. Logotip va muqovalar `assets/` papkasida: Settings → Website → Appearance.
3. Mavzu: `ojs/theme/tift` papkasini OJS'dagi `plugins/themes/tift` ga ko'chiring,
   Settings → Website → Appearance → Theme: **TIFT Journals**, "Colour" ni jurnalning `theme_color` qiymatiga qo'ying.
4. Static Pages plaginini yoqib, "Tahririyat" sahifasiga `editorial_board.html` ni, "Hujjatlar" sahifasiga `assets/documents.html` ni joylang.

### 3.6 Domenni almashtirish
1. Sinovdan so'ng `journal.tift.uz` ni OJS'ga yo'naltiring (nginx server bloki).
2. `ojs/nginx-redirects.conf` ni shu server blokiga qo'shing: eski `/<jurnal>/article/<id>/`
   havolalar `/<jurnal>/article/view/a<id>` ga 301 bilan o'tadi (eksport har maqolaga `a<id>`,
   har songa `i<id>` url_path beradi).
3. Eski Django saytini bir muddat `old.journal.tift.uz` da faqat o'qish uchun qoldiring.

## 4. Test
```bash
python ojs/tests/test_ojs_export.py
```
Soxta jurnal/son/maqolalardan XML yasaydi va `ojs/xsd/native.xsd` bo'yicha tekshiradi (lxml kerak).

## Tahririyat a'zolarini ko'chirish

Eski saytdagi a'zolar (rasm, ilmiy daraja, ma'lumot bilan) OJS foydalanuvchilari sifatida "masthead" rollariga joylanadi.
Ular faqat saytda ko'rinadi, panelga kira olmaydi (emaili yo'qlari o'chirilgan holda yaratiladi).

```bash
# Django serverida (faqat o'qiydi):
python manage.py export_board --out ~/ojs_board --journal-path <eski-slug>=moliya --journal-path <eski-slug>=arxitektura-va-talim
# OJS bilan (qayta ishga tushirish xavfsiz):
php ojs/server/import_board.php ~/ojs_board/board.json /home/devuser/apps/ojs
```

Keyin a'zolarni panelda **Users & Roles** bo'limida tahrirlash mumkin.
