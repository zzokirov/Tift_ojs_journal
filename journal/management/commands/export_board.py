"""
Tahririyat a'zolarini (StaffMember) OJS'ga ko'chirish uchun JSON'ga eksport qiladi.

    python manage.py export_board --out ~/ojs_board \
        --journal-path eski-slug=moliya --journal-path boshqa-slug=arxitektura-va-talim

Natija:
    <out>/board.json          — {"<ojs-path>": [ {a'zo}, ... ], ...}
    <out>/photos/<id>.<ext>   — a'zolarning rasmlari (bo'lsa)

Keyin OJS serverida:  php ojs/server/import_board.php <out>/board.json
Faqat o'qiydi, Django bazasiga hech narsa yozmaydi.
"""
import json
import os
import shutil

from django.core.management.base import BaseCommand

from journal import ojs_export as ox
from journal.models import Journal, StaffMember

LANGS = ('uz', 'ru', 'en')
FIELDS = ('full_name', 'workplace', 'bio', 'academic_degree', 'academic_title', 'institution')


class Command(BaseCommand):
    help = "Tahririyat a'zolarini OJS importi uchun JSON'ga eksport qiladi"

    def add_arguments(self, parser):
        parser.add_argument('--out', default=os.path.expanduser('~/ojs_board'))
        parser.add_argument('--journal-path', action='append', default=[],
                            help="eski-slug=ojs-path (bir necha marta berish mumkin)")

    def handle(self, *args, **o):
        out = os.path.abspath(o['out'])
        pdir = os.path.join(out, 'photos')
        os.makedirs(pdir, exist_ok=True)
        path_map = dict(p.split('=', 1) for p in o['journal_path'] if '=' in p)

        data = {}
        for j in Journal.objects.all():
            ojs_path = path_map.get(j.slug, j.slug)
            members = []
            for m in StaffMember.objects.filter(journal=j, is_active=True).order_by('order', 'full_name'):
                row = {'id': m.pk, 'position': m.position, 'order': m.order,
                       'email': m.email or '', 'show_email': bool(m.show_email), 'photo': None}
                for f in FIELDS:
                    vals = {}
                    for lang in LANGS:
                        v = (getattr(m, f'{f}_{lang}', None) or '').strip()
                        if v:
                            vals[lang] = v
                    base = (getattr(m, f, None) or '').strip()
                    if base and not vals:
                        vals['uz'] = base
                    row[f] = vals
                p = ox.file_path(m.photo)
                if p:
                    name = f"{m.pk}{os.path.splitext(p)[1].lower()}"
                    shutil.copy2(p, os.path.join(pdir, name))
                    row['photo'] = os.path.join(pdir, name)
                members.append(row)
            data[ojs_path] = members
            self.stdout.write(f"{j.slug} -> {ojs_path}: {len(members)} a'zo, "
                              f"{sum(1 for r in members if r['photo'])} rasm")

        with open(os.path.join(out, 'board.json'), 'w', encoding='utf-8') as f:
            json.dump(data, f, ensure_ascii=False, indent=1)
        self.stdout.write(self.style.SUCCESS(f"Tayyor: {os.path.join(out, 'board.json')}"))
