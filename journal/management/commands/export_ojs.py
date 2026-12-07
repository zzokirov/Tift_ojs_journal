"""
Saytdagi barcha jurnallar, sonlar va maqolalarni OJS 3.5 ga ko'chirish uchun eksport.

Natija (har bir jurnal uchun alohida papka):

    ojs_export/<slug>/
        issues/issue_<yil>_v<jild>_n<son>.xml   — OJS Native XML (har son alohida fayl)
        issues/files/                           — maqola PDF'lari (href rejimida)
        journal_settings.md                     — OJS'da qo'lda kiritiladigan jurnal sozlamalari
        editorial_board.html                    — "Tahririyat" sahifasi uchun tayyor HTML
        assets/                                 — logotip, muqovalar, me'yoriy hujjatlar
        import.sh                               — OJS serverida importni bajaruvchi skript
    ojs_export/README.txt

Ishlatish:
    python manage.py export_ojs --out ojs_export
    python manage.py export_ojs --journal moliya --embed      # brauzer orqali yuklash uchun
"""
import os
import shutil
import html

from django.conf import settings
from django.core.management.base import BaseCommand
from django.db.models import Q

from journal import ojs_export as ox
from journal.models import Journal, JournalIssue, Article, StaffMember, Document


POSITION_ORDER = ['editor_in_chief', 'deputy_editor', 'secretary', 'editor', 'member', 'reviewer']


def _article_pdf(article):
    """Maqolaning brauzerda ochiladigan fayli (Word bo'lsa keshlangan PDF nusxa)."""
    for ff in (article.pdf_file, article.template_pdf):
        p = ox.file_path(ff)
        if not p:
            continue
        try:
            from journal.docconvert import pdf_path_for
            pdf = pdf_path_for(p)
        except Exception:
            pdf = None
        return pdf or p
    return None


class Command(BaseCommand):
    help = "Jurnallar, sonlar va maqolalarni OJS 3.5 Native XML formatiga eksport qiladi"

    def add_arguments(self, parser):
        parser.add_argument('--out', default='ojs_export', help="Natija papkasi")
        parser.add_argument('--journal', action='append', help="Faqat shu slug(lar) (bir necha marta berish mumkin)")
        parser.add_argument('--embed', action='store_true',
                            help="PDF'larni XML ichiga base64 qilib joylash (OJS veb-interfeysi orqali yuklash uchun). "
                                 "Standart: fayllar alohida papkada, XML ularga href bilan ishora qiladi (CLI import).")
        parser.add_argument('--no-issue-galleys', action='store_true', help="Sonning to'liq PDF to'plamini qo'shmaslik")
        parser.add_argument('--no-issue-covers', action='store_true', help="Son muqovalarini qo'shmaslik")
        parser.add_argument('--all-issues', action='store_true', help="Nashr etilmagan sonlarni ham eksport qilish")
        parser.add_argument('--author-group', default='Author',
                            help="OJS'dagi muallif guruhi nomi (jurnal tillaridan birida). Standart: Author")
        parser.add_argument('--genre', default='Article Text',
                            help="OJS'dagi fayl turi (genre) nomi. Standart: 'Article Text'")
        parser.add_argument('--placeholder-email', default='journal@tift.uz',
                            help="Emaili noma'lum mualliflar uchun (OJS email talab qiladi)")
        parser.add_argument('--name-order', choices=['family-first', 'given-first', 'full'], default='family-first',
                            help="Muallif ismini bo'lish: 'Familiya Ism' (standart), 'Ism Familiya', yoki to'liq ism")
        parser.add_argument('--locale', action='append', default=[],
                            help="Til moslash (standart: uz=uz_Latn, ru=ru, en=en). Kirill uchun: --locale uz=uz")
        parser.add_argument('--journal-path', action='append', default=[],
                            help="OJS'dagi jurnal yo'li (path, maks. 32 belgi): eski-slug=yangi-path")
        parser.add_argument('--skip-full-issue-records', action='store_true',
                            help="O'z fayli yo'q 'to'liq son' yozuvlarini maqola sifatida o'tkazmaslik (standart: o'tkaziladi)")
        parser.add_argument('--validate', action='store_true', help="Har bir XML'ni ojs/xsd/native.xsd bo'yicha tekshirish (lxml kerak)")

    def handle(self, *args, **o):
        out = os.path.abspath(o['out'])
        locale_map = {'uz': 'uz_Latn', 'ru': 'ru', 'en': 'en'}
        for pair in o['locale']:
            k, _, v = pair.partition('=')
            if k and v:
                locale_map[k.strip()] = v.strip()

        path_map = {}
        for pair in o['journal_path']:
            k, _, v = pair.partition('=')
            if k and v:
                path_map[k.strip()] = v.strip()

        journals = Journal.objects.all().order_by('display_order', 'id')
        if o['journal']:
            journals = journals.filter(slug__in=o['journal'])

        xsd = os.path.join(settings.BASE_DIR, 'ojs', 'xsd', 'native.xsd')
        total = ox.ExportReport()
        os.makedirs(out, exist_ok=True)

        for j in journals:
            jdir = os.path.join(out, j.slug)
            idir = os.path.join(jdir, 'issues')
            os.makedirs(idir, exist_ok=True)
            opts = ox.ExportOptions(
                locale_map=locale_map, primary_lang=j.primary_language or 'uz',
                author_group=o['author_group'], genre=o['genre'],
                placeholder_email=o['placeholder_email'] or j.editorial_email or 'journal@tift.uz',
                name_order=o['name_order'], embed=o['embed'],
                issue_galleys=not o['no_issue_galleys'], issue_covers=not o['no_issue_covers'],
            )
            report = ox.ExportReport()
            ojs_path = path_map.get(j.slug, j.slug)
            if len(ojs_path) > 32:
                report.warn(f"OJS path '{ojs_path}' {len(ojs_path)} belgi — OJS ruxsat bergan 32 dan uzun. "
                            f"--journal-path {j.slug}=<qisqaroq> bilan bering")

            issues = JournalIssue.objects.filter(journal=j)
            if not o['all_issues']:
                issues = issues.filter(Q(status='published') | Q(is_published=True))
            issues = list(issues.order_by('year', 'volume', 'number'))

            xml_files = []
            for idx, issue in enumerate(issues):
                arts = list(
                    Article.objects.filter(issue=issue, status='published')
                    .select_related('category')
                    .order_by('order_in_issue', 'start_page', 'id')
                )
                # "To'liq son" yozuvlari: o'z fayli yo'q, PDF songa biriktirilgan. OJS'da bu
                # PDF son galleyi bo'lib o'tadi, shuning uchun yozuvning o'zi maqola sifatida kerak emas.
                if o['skip_full_issue_records'] and ox.file_path(issue.full_pdf):
                    full = [a for a in arts if not _article_pdf(a)]
                    for a in full:
                        report.warn(f"Maqola #{a.pk} \"{a.title[:60]}\": o'z fayli yo'q, son to'liq PDF'i bor — "
                                    f"to'liq son yozuvi deb hisoblanib o'tkazib yuborildi")
                    arts = [a for a in arts if a not in full]
                root = ox.build_issue(issue, arts, opts, idir, report,
                                      current=(idx == len(issues) - 1), article_file=_article_pdf)
                name = f"issue_{issue.year}_v{issue.volume}_n{issue.number}_{issue.pk}.xml"
                path = os.path.join(idir, name)
                ox.write_xml(root, path)
                xml_files.append(name)
                if o['validate']:
                    ok, errs = ox.validate(path, xsd)
                    if ok is False:
                        report.warn(f"{name}: XSD xatolari: " + "; ".join(errs[:5]))
                    elif ok:
                        self.stdout.write(f"    ✓ {name} sxemaga mos")

            # Sonsiz chop etilgan maqolalar — OJS'da son kerak, shuning uchun ogohlantiramiz
            orphan = Article.objects.filter(journal=j, status='published', issue__isnull=True).count()
            if orphan:
                report.warn(f"{orphan} ta chop etilgan maqola hech bir songa biriktirilmagan — eksport qilinmadi")

            self._write_settings(j, jdir, opts, ojs_path)
            self._write_board(j, jdir)
            self._write_assets(j, jdir)
            self._write_import_sh(j, jdir, xml_files, ojs_path)

            self.stdout.write(self.style.SUCCESS(
                f"[{j.slug}] {report.issues} son, {report.articles} maqola, {report.files} fayl -> {jdir}"))
            for w in report.warnings:
                self.stdout.write(self.style.WARNING(f"   ! {w}"))
            total.issues += report.issues
            total.articles += report.articles
            total.files += report.files
            total.warnings += report.warnings

        with open(os.path.join(out, 'README.txt'), 'w', encoding='utf-8') as f:
            f.write(
                "TIFT -> OJS 3.5 eksport\n\n"
                "Har bir jurnal papkasini OJS serveriga ko'chiring va import.sh ni ishga tushiring.\n"
                "To'liq yo'riqnoma: repozitoriyadagi ojs/README.md\n\n"
                f"Jami: {total.issues} son, {total.articles} maqola, {total.files} fayl, "
                f"{len(total.warnings)} ogohlantirish.\n"
            )
        self.stdout.write(self.style.SUCCESS(
            f"Tayyor: {total.issues} son, {total.articles} maqola, {total.files} fayl, "
            f"{len(total.warnings)} ogohlantirish -> {out}"))

    # ── Qo'shimcha fayllar ──────────────────────────────────────────────────

    def _write_settings(self, j, jdir, opts, ojs_path):
        def t(field):
            return {lang: v for lang, v in ox.localized(j, field, opts.primary_lang).items()}

        lines = [f"# {j.title} — OJS sozlamalari", "",
                 "OJS: Administration → Hosted Journals → Create Journal, so'ng Settings → Journal.", "",
                 f"- **Path (URL qismi):** `{ojs_path}`" + (f" (eski slug: `{j.slug}`)" if ojs_path != j.slug else ""),
                 f"- **Asosiy til:** {opts.loc(opts.primary_lang)}; **qo'shimcha tillar:** "
                 + ", ".join(opts.loc(x.strip()) for x in (j.supported_languages or 'uz,ru,en').split(',') if x.strip()),
                 f"- **ISSN (print):** {j.issn or '—'}",
                 f"- **Nashriyot:** {j.publisher_name}",
                 f"- **Tahririyat emaili:** {j.editorial_email or '—'}",
                 f"- **Asosiy rang (Theme → baseColour):** `{j.theme_color}`",
                 f"- **Tashkil etilgan yili:** {j.founded_year}", ""]
        for field, label in (('title', 'Jurnal nomi'), ('short_description', 'Qisqacha tavsif (Journal Summary)'),
                             ('full_description', "To'liq tavsif (About the Journal)"),
                             ('research_areas', "Ilmiy yo'nalishlar (Focus and Scope)"),
                             ('publication_frequency', 'Nashr davriyligi')):
            vals = t(field)
            if not vals:
                continue
            lines.append(f"## {label}")
            for lang, v in vals.items():
                lines += [f"**{lang}:**", "", v, ""]
        if j.submission_guidelines:
            lines += ["## Maqola yuborish talablari (Workflow → Submission → Author Guidelines)", "",
                      j.submission_guidelines, ""]
        with open(os.path.join(jdir, 'journal_settings.md'), 'w', encoding='utf-8') as f:
            f.write("\n".join(lines))

    def _write_board(self, j, jdir):
        members = list(StaffMember.objects.filter(journal=j, is_active=True))
        members.sort(key=lambda m: (POSITION_ORDER.index(m.position) if m.position in POSITION_ORDER else 99,
                                    m.order, m.full_name))
        e = html.escape
        parts = ['<div class="tift-board">']
        current = None
        for m in members:
            if m.position != current:
                if current is not None:
                    parts.append('</ul>')
                current = m.position
                parts.append(f'<h3>{e(str(m.get_position_display()))}</h3>\n<ul>')
            bits = [f'<strong>{e(m.full_name)}</strong>']
            extra = ", ".join(x for x in (m.academic_degree, m.academic_title) if x)
            if extra:
                bits.append(e(extra))
            where = m.workplace or m.institution
            if where:
                bits.append(e(where))
            if m.show_email and m.email:
                bits.append(f'<a href="mailto:{e(m.email)}">{e(m.email)}</a>')
            parts.append('  <li>' + ' — '.join(bits) + '</li>')
        if current is not None:
            parts.append('</ul>')
        parts.append('</div>')
        with open(os.path.join(jdir, 'editorial_board.html'), 'w', encoding='utf-8') as f:
            f.write("\n".join(parts) + "\n")

    def _write_assets(self, j, jdir):
        adir = os.path.join(jdir, 'assets')
        os.makedirs(adir, exist_ok=True)
        for field in ('logo', 'cover_uz', 'cover_ru', 'cover_en', 'cover_image'):
            p = ox.file_path(getattr(j, field))
            if p:
                shutil.copy2(p, os.path.join(adir, f"{field}{os.path.splitext(p)[1].lower()}"))
        docs = Document.objects.filter(journal=j, is_active=True)
        if docs.exists():
            ddir = os.path.join(adir, 'documents')
            os.makedirs(ddir, exist_ok=True)
            rows = ['<ul class="tift-documents">']
            for d in docs:
                p = ox.file_path(d.file)
                href = d.url
                if p:
                    name = f"{d.pk}_{os.path.basename(p)}"
                    shutil.copy2(p, os.path.join(ddir, name))
                    href = f"{{PUBLIC_FILES_URL}}/{name}"
                if href:
                    rows.append(f'  <li><a href="{html.escape(href)}">{html.escape(d.title)}</a></li>')
            rows.append('</ul>')
            with open(os.path.join(adir, 'documents.html'), 'w', encoding='utf-8') as f:
                f.write("<!-- {PUBLIC_FILES_URL} o'rniga OJS'ga yuklangan fayllar manzilini qo'ying -->\n"
                        + "\n".join(rows) + "\n")

    def _write_import_sh(self, j, jdir, xml_files, ojs_path):
        lines = [
            "#!/usr/bin/env bash",
            "# OJS ildiz papkasida emas, istalgan joydan ishga tushirish mumkin:",
            "#   OJS_DIR=/var/www/ojs ADMIN=admin ./import.sh",
            "set -euo pipefail",
            'OJS_DIR="${OJS_DIR:-/var/www/ojs}"',
            'ADMIN="${ADMIN:-admin}"',
            f'JOURNAL_PATH="${{JOURNAL_PATH:-{ojs_path}}}"',
            'HERE="$(cd "$(dirname "$0")" && pwd)"',
            "",
        ]
        for x in xml_files:
            lines.append(f'echo ">> {x}"')
            lines.append(f'php "$OJS_DIR/tools/importExport.php" NativeImportExportPlugin import '
                         f'"$HERE/issues/{x}" "$JOURNAL_PATH" "$ADMIN"')
        p = os.path.join(jdir, 'import.sh')
        with open(p, 'w', encoding='utf-8', newline='\n') as f:
            f.write("\n".join(lines) + "\n")
        os.chmod(p, 0o755)
