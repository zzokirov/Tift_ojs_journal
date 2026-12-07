"""
journal/ojs_export.py uchun Django'siz test: soxta obyektlardan XML yasaydi va
OJS 3.5 native.xsd bo'yicha tekshiradi.

    python ojs/tests/test_ojs_export.py
"""
import datetime as dt
import os
import sys
import tempfile
import unittest
from types import SimpleNamespace as NS

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "journal"))
import ojs_export as ox  # noqa: E402

XSD = os.path.join(ROOT, "ojs", "xsd", "native.xsd")


class FakeFile:
    def __init__(self, path):
        self.path = path

    def __bool__(self):
        return bool(self.path)


def make_fixture(tmp):
    pdf = os.path.join(tmp, "a.pdf")
    with open(pdf, "wb") as f:
        f.write(b"%PDF-1.4\n% test\n%%EOF\n")
    png = os.path.join(tmp, "c.png")
    with open(png, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + b"0" * 20)
    journal = NS(publisher_name="TIFT", slug="moliya")
    issue = NS(pk=7, journal=journal, volume=2, number=3, year=2025, title="Maxsus son",
               description="Son tavsifi", publication_date=dt.date(2025, 9, 30),
               updated_at=dt.datetime(2025, 10, 1, 12, 0), cover_image=FakeFile(png),
               full_pdf=FakeFile(pdf))
    issue.__str__ = lambda: "2025-yil, 3-son"
    cat = NS(code="08.00.00", name="Iqtisodiyot", name_uz="Iqtisodiyot", name_ru="Экономика", name_en=None)
    a1 = NS(pk=101, article_language="uz", title="Raqamli moliya", title_uz="Raqamli moliya",
            title_ru="Цифровые финансы", title_en="Digital finance",
            abstract="Annotatsiya", abstract_uz="Annotatsiya", abstract_ru=None, abstract_en="Abstract",
            keywords="moliya, raqamli; fintex", keywords_uz="moliya, raqamli; fintex",
            keywords_ru=None, keywords_en="finance, digital",
            authors="Zokirov Sanjar Akmalovich | TIFT; Karimova Dilnoza | TDIU",
            corresponding_author_email="author@example.org", corresponding_author_name="",
            category=cat, start_page=5, end_page=12, published_at=dt.date(2025, 9, 30),
            created_at=dt.datetime(2025, 6, 1, 9, 0))
    a2 = NS(pk=102, article_language="ru", title="Статья без категории", title_uz=None,
            title_ru="Статья без категории", title_en="Статья без категории", abstract="", abstract_uz=None,
            abstract_ru=None, abstract_en=None, keywords="", keywords_uz=None, keywords_ru=None,
            keywords_en=None, authors="Иванов Иван, Петров Петр\x0b", corresponding_author_email="",
            corresponding_author_name="", category=None, start_page=None, end_page=None,
            published_at=None, created_at=None)
    return issue, [a1, a2], pdf


class ExportTest(unittest.TestCase):
    def _export(self, embed):
        tmp = tempfile.mkdtemp()
        issue, arts, pdf = make_fixture(tmp)
        out = os.path.join(tmp, "out")
        opts = ox.ExportOptions(embed=embed)
        rep = ox.ExportReport()
        root = ox.build_issue(issue, arts, opts, out, rep, current=True,
                              article_file=lambda a: pdf if a.pk == 101 else None)
        path = os.path.join(out, "issue.xml")
        ox.write_xml(root, path)
        return path, out, rep

    def test_href_mode_valid(self):
        path, out, rep = self._export(embed=False)
        ok, errs = ox.validate(path, XSD)
        self.assertTrue(ok, errs)
        self.assertEqual(rep.articles, 2)
        self.assertTrue(os.path.exists(os.path.join(out, "files", "article_101.pdf")))
        with open(path, encoding="utf-8") as f:
            xml = f.read()
        self.assertIn('locale="uz_Latn"', xml)
        self.assertIn("<familyname locale=\"uz_Latn\">Zokirov</familyname>", xml)
        self.assertIn("<pages>5-12</pages>", xml)
        self.assertIn('section_ref="08.00.00"', xml)
        self.assertIn('section_ref="ART"', xml)
        self.assertNotIn("\x0b", xml)
        self.assertIn('url_path="a101"', xml)
        self.assertIn('current_publication_id="101"', xml)
        # a2: ruscha sarlavha uz/en ga nusxa qilingan — faqat bir marta chiqishi kerak
        self.assertEqual(xml.count("Статья без категории"), 1)
        self.assertIn('url_path="i7"', xml)

    def test_embed_mode_valid(self):
        path, _, rep = self._export(embed=True)
        ok, errs = ox.validate(path, XSD)
        self.assertTrue(ok, errs)
        with open(path, encoding="utf-8") as f:
            self.assertIn('encoding="base64"', f.read())

    def test_large_issue_pdf_goes_manual(self):
        old = ox.MAX_EMBED_BYTES
        ox.MAX_EMBED_BYTES = 10
        try:
            path, out, rep = self._export(embed=True)
        finally:
            ox.MAX_EMBED_BYTES = old
        ok, errs = ox.validate(path, XSD)
        self.assertTrue(ok, errs)
        with open(path, encoding="utf-8") as f:
            xml = f.read()
        self.assertNotIn("<issue_galleys>", xml)
        self.assertIn('<href src="files/article_101.pdf"', xml)
        self.assertTrue(os.path.exists(os.path.join(out, "files", "manual_issue_galleys", "issue_7.pdf")))
        self.assertTrue(any("qo'lda" in w for w in rep.warnings))

    def test_name_split(self):
        self.assertEqual(ox.split_name("Zokirov Sanjar", "family-first"), ("Sanjar", "Zokirov"))
        self.assertEqual(ox.split_name("John Smith", "given-first"), ("John", "Smith"))
        self.assertEqual(ox.split_name("Plato", "family-first"), ("Plato", None))


if __name__ == "__main__":
    unittest.main(verbosity=2)
