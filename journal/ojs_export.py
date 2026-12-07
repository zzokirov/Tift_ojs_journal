"""
OJS 3.5 Native XML eksport yordamchilari.

Bu modul Django'ga bog'liq emas: Journal / JournalIssue / Article obyektlarini
(yoki ularga o'xshash har qanday obyektni) oladi va OJS "Native XML" import
plagini tushunadigan XML yaratadi. Django bilan ishlash qismi
``journal/management/commands/export_ojs.py`` buyrug'ida.

Sxema: pkp/ojs stable-3_5_0 -> plugins/importexport/native/native.xsd
       pkp/pkp-lib stable-3_5_0 -> plugins/importexport/native/pkp-native.xsd
"""
import base64
import datetime as _dt
import mimetypes
import os
import re
import shutil
from xml.etree import ElementTree as ET

PKP_NS = "http://pkp.sfu.ca"
XSI_NS = "http://www.w3.org/2001/XMLSchema-instance"
ET.register_namespace("", PKP_NS)
ET.register_namespace("xsi", XSI_NS)

# OJS importi XML'ni LIBXML_PARSEHUGE'siz o'qiydi: bitta matn tuguni 10 MB dan oshmasligi kerak.
# base64 hajmni ~4/3 ga oshiradi, shuning uchun XML ichiga joylanadigan fayl 7 MB dan kichik bo'lishi shart.
MAX_EMBED_BYTES = 7 * 1024 * 1024
COVER_MAX_PX = 1600

# OJS: STATUS_PUBLISHED = 3
STATUS_PUBLISHED = "3"
LANGS = ("uz", "ru", "en")
DEFAULT_SECTION = {
    "ref": "ART",
    "title": {"uz": "Maqolalar", "ru": "Статьи", "en": "Articles"},
}


class ExportOptions:
    def __init__(self, locale_map=None, primary_lang="uz", author_group="Author",
                 genre="Article Text", placeholder_email="noreply@example.org",
                 name_order="family-first", embed=False, issue_galleys=True,
                 issue_covers=True, files_dir="files", default_country="UZ"):
        # Sayt tili -> OJS locale kodi. OJS 3.5 da o'zbek (lotin) = uz_Latn, "uz" = kirill
        self.locale_map = locale_map or {"uz": "uz_Latn", "ru": "ru", "en": "en"}
        self.primary_lang = primary_lang
        self.author_group = author_group
        self.genre = genre
        self.placeholder_email = placeholder_email
        self.name_order = name_order
        self.embed = embed
        self.issue_galleys = issue_galleys
        self.issue_covers = issue_covers
        self.files_dir = files_dir
        self.default_country = default_country

    def loc(self, lang):
        return self.locale_map.get(lang, lang)


class ExportReport:
    def __init__(self):
        self.warnings = []
        self.files = 0
        self.articles = 0
        self.issues = 0

    def warn(self, msg):
        self.warnings.append(msg)


# ─── Yordamchi funksiyalar ───────────────────────────────────────────────────

def _q(tag):
    return f"{{{PKP_NS}}}{tag}"


def _sub(parent, tag, text=None, **attrs):
    el = ET.SubElement(parent, _q(tag), {k: str(v) for k, v in attrs.items() if v is not None})
    if text is not None:
        el.text = str(text)
    return el


_CTRL = re.compile(r"[\x00-\x08\x0b\x0c\x0e-\x1f]")


def clean(text):
    """XML'da taqiqlangan boshqaruv belgilarini olib tashlaydi."""
    if text is None:
        return ""
    return _CTRL.sub("", str(text)).strip()


def tr(obj, field, lang):
    """modeltranslation maydoni: title_uz / title_ru / title_en (bo'lmasa None)."""
    val = getattr(obj, f"{field}_{lang}", None)
    val = clean(val)
    return val or None


def localized(obj, field, primary_lang):
    """{lang: qiymat} — barcha tillar; asosiy tilda bo'sh bo'lsa asosiy maydon olinadi.

    Boshqa tildagi qiymat asosiy tildagi bilan aynan bir xil bo'lsa (tarjima emas, nusxa),
    u tashlab yuboriladi: OJS'da bir matn uch tilda takrorlanmasin."""
    vals = {lang: tr(obj, field, lang) for lang in LANGS}
    if not vals.get(primary_lang):
        vals[primary_lang] = clean(getattr(obj, field, "")) or None
    main = vals.get(primary_lang)
    if not main:
        # Asosiy tilda umuman yo'q: birinchi topilgan qiymatni asosiy tilga qo'yamiz
        first = next((v for v in vals.values() if v), None)
        if not first:
            return {}
        vals = {l: v for l, v in vals.items() if v and v != first}
        return {primary_lang: first, **vals}
    out = {primary_lang: main}
    for lang in LANGS:
        v = vals.get(lang)
        if lang != primary_lang and v and v != main:
            out[lang] = v
    return out


def _date(value):
    if not value:
        return None
    if isinstance(value, _dt.datetime):
        return value.date().isoformat()
    if isinstance(value, _dt.date):
        return value.isoformat()
    return str(value)[:10]


def split_keywords(text):
    if not text:
        return []
    parts = re.split(r"[;,\n]", text)
    seen, out = set(), []
    for p in parts:
        p = clean(p).strip(" .")
        if p and p.lower() not in seen:
            seen.add(p.lower())
            out.append(p)
    return out


def parse_authors(article):
    """[{name, inst}] — "Ism | Tashkilot; Ism2 | Tashkilot2" yoki vergul bilan ajratilgan."""
    raw = clean(getattr(article, "authors", ""))
    authors = []
    if "|" in raw:
        for block in raw.split(";"):
            parts = [clean(p) for p in block.split("|")]
            if parts and parts[0]:
                authors.append({"name": parts[0], "inst": parts[1] if len(parts) > 1 else ""})
    elif raw:
        for n in re.split(r"[;,\n]", raw):
            n = clean(n)
            if n:
                authors.append({"name": n, "inst": ""})
    if not authors:
        fallback = clean(getattr(article, "corresponding_author_name", ""))
        if fallback:
            authors.append({"name": fallback, "inst": ""})
    return authors


def split_name(full, order):
    """(ism, familiya). O'zbek/rus an'anasida odatda "Familiya Ism Otasining ismi"."""
    tokens = full.split()
    if len(tokens) < 2 or order == "full":
        return full, None
    if order == "given-first":
        return " ".join(tokens[:-1]), tokens[-1]
    return " ".join(tokens[1:]), tokens[0]


def file_path(fieldfile):
    if not fieldfile:
        return None
    try:
        p = fieldfile.path
    except Exception:
        return None
    return p if p and os.path.exists(p) else None


def _mime(path):
    return mimetypes.guess_type(path)[0] or "application/octet-stream"


def _b64(path):
    with open(path, "rb") as f:
        return base64.b64encode(f.read()).decode("ascii")


def cover_bytes(path):
    """Muqovani XML'ga joylash uchun tayyorlaydi: katta bo'lsa Pillow bilan kichraytiradi.
    (bytes, kengaytma, mime) yoki None (juda katta va kichraytirib bo'lmadi)."""
    ext = os.path.splitext(path)[1].lower()
    if os.path.getsize(path) <= 1024 * 1024:
        with open(path, "rb") as f:
            return f.read(), ext, _mime(path)
    try:
        from io import BytesIO
        from PIL import Image
        with Image.open(path) as im:
            im = im.convert("RGB")
            im.thumbnail((COVER_MAX_PX, COVER_MAX_PX))
            buf = BytesIO()
            im.save(buf, "JPEG", quality=85, optimize=True)
            data = buf.getvalue()
        return data, ".jpg", "image/jpeg"
    except Exception:
        if os.path.getsize(path) <= MAX_EMBED_BYTES:
            with open(path, "rb") as f:
                return f.read(), ext, _mime(path)
        return None


class FileStore:
    """Fayllarni eksport papkasiga nusxalaydi (href rejimi uchun)."""

    def __init__(self, out_dir, files_dir):
        self.out_dir = out_dir
        self.files_dir = files_dir
        self.copied = {}

    def place(self, src, name):
        key = (src, name)
        if key in self.copied:
            return self.copied[key]
        rel = f"{self.files_dir}/{name}"
        dest = os.path.join(self.out_dir, rel)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        shutil.copy2(src, dest)
        self.copied[key] = rel
        return rel


# ─── Asosiy quruvchilar ──────────────────────────────────────────────────────

def section_for(article, primary_lang):
    cat = getattr(article, "category", None)
    if not cat:
        return DEFAULT_SECTION["ref"], DEFAULT_SECTION["title"]
    titles = localized(cat, "name", primary_lang)
    return clean(cat.code) or DEFAULT_SECTION["ref"], titles


def build_sections(parent, sections, opts):
    el = _sub(parent, "sections")
    for seq, (ref, titles) in enumerate(sections.items()):
        s = _sub(el, "section", ref=ref, seq=seq, editor_restricted=0, meta_indexed=1,
                 meta_reviewed=1, abstracts_not_required=1, hide_title=0, hide_author=0,
                 abstract_word_count=0)
        for lang in titles:
            _sub(s, "abbrev", ref, locale=opts.loc(lang))
        for lang, title in titles.items():
            _sub(s, "title", title, locale=opts.loc(lang))
    return el


def build_article(parent, article, issue, opts, store, report, seq, art_file):
    lang = getattr(article, "article_language", None) or opts.primary_lang
    if lang not in LANGS:
        lang = opts.primary_lang
    locale = opts.loc(lang)

    titles = localized(article, "title", lang)
    if not titles:
        report.warn(f"Maqola #{article.pk}: sarlavhasi yo'q — o'tkazib yuborildi")
        return None

    date_pub = _date(getattr(article, "published_at", None)
                     or getattr(issue, "publication_date", None)
                     or _dt.date(int(issue.year), 1, 1))
    date_sub = _date(getattr(article, "created_at", None)) or date_pub

    # current_publication_id publication ichidagi <id type="internal"> bilan bir xil bo'lishi shart,
    # aks holda OJS submissions.current_publication_id ni NULL qoldiradi (maqola ko'rinmaydi).
    art = _sub(parent, "article", stage="production", status=STATUS_PUBLISHED,
               date_submitted=date_sub, locale=locale, current_publication_id=article.pk)
    _sub(art, "id", str(article.pk), type="internal", advice="ignore")

    file_id = None
    if art_file:
        file_id = article.pk
        ext = os.path.splitext(art_file)[1].lower().lstrip(".") or "pdf"
        sf = _sub(art, "submission_file", id=file_id, file_id=file_id, stage="proof",
                  genre=opts.genre, viewable="false", language=locale,
                  created_at=date_sub, updated_at=date_pub)
        _sub(sf, "name", f"{article.pk}.{ext}", locale=locale)
        f = _sub(sf, "file", id=file_id, filesize=os.path.getsize(art_file), extension=ext)
        if opts.embed and os.path.getsize(art_file) > MAX_EMBED_BYTES:
            report.warn(f"Maqola #{article.pk}: fayl 7 MB dan katta — embed o'rniga href ishlatildi (CLI import kerak)")
        if opts.embed and os.path.getsize(art_file) <= MAX_EMBED_BYTES:
            _sub(f, "embed", _b64(art_file), encoding="base64", mime_type=_mime(art_file))
        else:
            rel = store.place(art_file, f"article_{article.pk}.{ext}")
            _sub(f, "href", src=rel, mime_type=_mime(art_file))
        report.files += 1

    pub = _sub(art, "publication", version=1, status=STATUS_PUBLISHED,
               date_published=date_pub, section_ref=section_for(article, opts.primary_lang)[0],
               seq=seq, access_status=0, url_path=f"a{article.pk}")
    _sub(pub, "id", str(article.pk), type="internal", advice="ignore")
    for l, t in titles.items():
        _sub(pub, "title", t, locale=opts.loc(l))
    for l, t in localized(article, "abstract", lang).items():
        _sub(pub, "abstract", t, locale=opts.loc(l))
    holder = clean(getattr(getattr(issue, "journal", None), "publisher_name", ""))
    if holder:
        _sub(pub, "copyrightHolder", holder, locale=locale)
    _sub(pub, "copyrightYear", int(issue.year))

    for l, kw_text in localized(article, "keywords", lang).items():
        kws = split_keywords(kw_text)
        if kws:
            kwel = _sub(pub, "keywords", locale=opts.loc(l))
            for k in kws:
                kel = _sub(kwel, "keyword")
                _sub(kel, "name", k)

    _sub(_sub(pub, "languages", locale=locale), "language", lang)

    authors = parse_authors(article)
    if authors:
        ael = _sub(pub, "authors")
        corr_email = clean(getattr(article, "corresponding_author_email", ""))
        for i, a in enumerate(authors):
            given, family = split_name(a["name"], opts.name_order)
            au = _sub(ael, "author", primary_contact="true" if i == 0 else "false",
                      user_group_ref=opts.author_group, include_in_browse="true",
                      seq=i, id=article.pk * 100 + i)
            _sub(au, "givenname", given, locale=locale)
            if family:
                _sub(au, "familyname", family, locale=locale)
            if a["inst"]:
                aff = _sub(au, "affiliation")
                _sub(aff, "name", a["inst"], locale=locale)
            if opts.default_country:
                _sub(au, "country", opts.default_country)
            _sub(au, "email", corr_email if (i == 0 and corr_email) else opts.placeholder_email)
    else:
        report.warn(f"Maqola #{article.pk}: mualliflar ko'rsatilmagan")

    if file_id is not None:
        g = _sub(pub, "article_galley", locale=locale, approved="true")
        _sub(g, "name", "PDF" if art_file.lower().endswith(".pdf") else "Fayl", locale=locale)
        _sub(g, "seq", 0)
        _sub(g, "submission_file_ref", id=file_id)

    _fill_ident(_sub(pub, "issue_identification"), issue, opts, with_title=False)
    if getattr(article, "start_page", None):
        end = getattr(article, "end_page", None)
        _sub(pub, "pages", f"{article.start_page}-{end}" if end else str(article.start_page))

    report.articles += 1
    return art


def _fill_ident(el, issue, opts, with_title=True):
    _sub(el, "volume", int(issue.volume))
    _sub(el, "number", str(issue.number))
    _sub(el, "year", int(issue.year))
    if with_title:
        t = clean(getattr(issue, "title", ""))
        if t:
            _sub(el, "title", t, locale=opts.loc(opts.primary_lang))


def build_issue(issue, articles, opts, out_dir, report, current=False, article_file=None):
    """Bitta son uchun <issue> ildiz elementini quradi.

    ``articles`` — sondagi chop etilgan maqolalar (tartiblangan).
    ``article_file(article)`` — maqola fayli yo'li (PDF) yoki None.
    """
    store = FileStore(out_dir, opts.files_dir)
    root = ET.Element(_q("issue"), {
        f"{{{XSI_NS}}}schemaLocation": f"{PKP_NS} native.xsd",
        "published": "1", "current": "1" if current else "0", "access_status": "1",
        # Eski manzillardan yo'naltirish uchun: /<jurnal>/issue/<pk>/ -> /<jurnal>/issue/view/i<pk>
        "url_path": f"i{issue.pk}",
    })
    _sub(root, "id", str(issue.pk), type="internal", advice="ignore")
    desc = clean(getattr(issue, "description", ""))
    if desc:
        _sub(root, "description", desc, locale=opts.loc(opts.primary_lang))
    _fill_ident(_sub(root, "issue_identification"), issue, opts)
    date_pub = _date(getattr(issue, "publication_date", None)) or _dt.date(int(issue.year), 1, 1).isoformat()
    _sub(root, "date_published", date_pub)
    _sub(root, "last_modified", _date(getattr(issue, "updated_at", None)) or date_pub)

    sections = {}
    for a in articles:
        ref, titles = section_for(a, opts.primary_lang)
        sections.setdefault(ref, titles)
    if not sections:
        sections[DEFAULT_SECTION["ref"]] = DEFAULT_SECTION["title"]
    build_sections(root, sections, opts)

    cover = file_path(getattr(issue, "cover_image", None)) if opts.issue_covers else None
    prepared = cover_bytes(cover) if cover else None
    if cover and not prepared:
        report.warn(f"{issue}: muqova juda katta, XML'ga qo'shilmadi — OJS'da qo'lda yuklang ({cover})")
    if prepared:
        data, ext, mime = prepared
        covers = _sub(root, "covers")
        c = _sub(covers, "cover", locale=opts.loc(opts.primary_lang))
        _sub(c, "cover_image", f"cover_issue_{issue.pk}{ext}")
        _sub(c, "cover_image_alt_text", str(issue))
        _sub(c, "embed", base64.b64encode(data).decode("ascii"), encoding="base64", mime_type=mime)

    full_pdf = file_path(getattr(issue, "full_pdf", None)) if opts.issue_galleys else None
    if full_pdf and os.path.getsize(full_pdf) > MAX_EMBED_BYTES:
        # OJS issue galley faqat embed qabul qiladi; katta fayl importni buzadi
        rel = store.place(full_pdf, f"manual_issue_galleys/issue_{issue.pk}.pdf")
        report.warn(f"{issue}: to'liq son PDF'i {os.path.getsize(full_pdf) // (1024 * 1024)} MB — XML'ga sig'maydi, "
                    f"OJS'da Issues → {issue} → Galleys orqali qo'lda yuklang: {rel}")
        full_pdf = None
    if full_pdf:
        igs = _sub(root, "issue_galleys")
        ig = _sub(igs, "issue_galley", locale=opts.loc(opts.primary_lang))
        _sub(ig, "label", "PDF")
        f = _sub(ig, "issue_file")
        _sub(f, "file_name", f"issue_{issue.pk}.pdf")
        _sub(f, "file_type", "application/pdf")
        _sub(f, "file_size", os.path.getsize(full_pdf))
        _sub(f, "content_type", 1)
        _sub(f, "original_file_name", os.path.basename(full_pdf))
        _sub(f, "date_uploaded", date_pub)
        _sub(f, "date_modified", date_pub)
        _sub(f, "embed", _b64(full_pdf), encoding="base64", mime_type="application/pdf")
        report.files += 1

    arts = _sub(root, "articles")
    for seq, a in enumerate(articles):
        path = article_file(a) if article_file else None
        if not path:
            report.warn(f"Maqola #{a.pk} ({issue}): alohida fayl topilmadi — faqat metama'lumot o'tadi")
        build_article(arts, a, issue, opts, store, report, seq, path)

    report.issues += 1
    return root


def write_xml(root, path):
    tree = ET.ElementTree(root)
    ET.indent(tree, space="  ")
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    tree.write(path, encoding="utf-8", xml_declaration=True)


def validate(path, xsd_path):
    """lxml o'rnatilgan bo'lsa XSD bo'yicha tekshiradi. (ok, xatolar)"""
    try:
        from lxml import etree
    except ImportError:
        return None, ["lxml o'rnatilmagan — tekshiruv o'tkazib yuborildi"]
    schema = etree.XMLSchema(etree.parse(xsd_path))
    doc = etree.parse(path, etree.XMLParser(huge_tree=True))
    ok = schema.validate(doc)
    return ok, [str(e) for e in schema.error_log]
