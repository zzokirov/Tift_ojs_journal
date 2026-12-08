<?php

/**
 * Eski saytdagi (journal.tift.uz) interfeys matnlari: o'zbek, rus, ingliz.
 * Tarjimalar Django loyihasining locale/{uz,ru,en}/django.po fayllaridan olingan.
 */

namespace APP\plugins\themes\tift;

class TiftStrings
{
    protected const STRINGS = [
        'home' => ['Bosh sahifa', 'Главная', 'Home'],
        'journals' => ['Jurnallar', 'Журналы', 'Journals'],
        'forAuthors2' => ['Mualliflar uchun', 'Для авторов', 'For Authors'],
        'about' => ['Biz haqimizda', 'О нас', 'About Us'],
        'search' => ['Qidirish', 'Поиск', 'Search'],
        'tiftJ' => ['TIFT Ilmiy Jurnallari', 'Научные журналы TIFT', 'TIFT Scientific Journals'],
        'archive' => ['Arxiv', 'Архив', 'Archive'],
        'board' => ["Tahririyat a'zolari", 'Редакционная коллегия', 'Editorial Board'],
        'docs' => ['Hujjatlar', 'Документы', 'Documents'],
        'conf' => ['Konferensiyalar', 'Конференции', 'Conferences'],
        'contact' => ['Aloqa', 'Контакты', 'Contact'],
        'submit' => ['Maqolani yuborish', 'Отправить статью', 'Submit Article'],
        'allJournals' => ['Barcha jurnallar', 'Все журналы', 'All journals'],
        'rights' => ['Barcha huquqlar himoyalangan.', 'Все права защищены.', 'All rights reserved.'],
        'journal' => ['Jurnal', 'Журнал', 'Journal'],
        'details' => ["Ma'lumot", 'Сведения', 'Details'],
        'switch' => ['Jurnalni almashtirish', 'Сменить журнал', 'Switch journal'],
        'tiftJournals' => ['TIFT jurnallari', 'Журналы TIFT', 'TIFT journals'],
        'allJournalsHome' => ['Barcha jurnallar — bosh sahifa', 'Все журналы — главная', 'All journals — home'],
        'kicker' => ['Ilmiy jurnal · Ochiq kirish', 'Научный журнал · Открытый доступ', 'Scientific journal · Open access'],
        'currentIssue' => ['Joriy son', 'Текущий выпуск', 'Current issue'],
        'metrics' => ["Jurnal ko'rsatkichlari", 'Показатели журнала', 'Journal metrics'],
        'articles' => ['Maqolalar', 'Статей', 'Articles'],
        'articlesH' => ['Maqolalar', 'Статьи', 'Articles'],
        'issues' => ['Sonlar', 'Выпусков', 'Issues'],
        'visitors' => ['Tashriflar', 'Посетителей', 'Visitors'],
        'downloadsM' => ['Yuklamalar', 'Загрузки', 'Downloads'],
        'last7' => ["So'nggi 7 kun", '7 дней', 'Last 7 days'],
        'latestIssue' => ["So'nggi son", 'Последний выпуск', 'Latest issue'],
        'fullIssue' => ["To'liq son", 'Весь выпуск', 'Full issue'],
        'papers' => ['maqola', 'ст.', 'papers'],
        'pp' => ['b.', 'с.', 'pp.'],
        'recentIssues' => ["So'nggi sonlar", 'Последние выпуски', 'Latest Issues'],
        'allIssues' => ['Barcha sonlar (Arxiv)', 'Все выпуски (Архив)', 'All issues (Archive)'],
        'forAuthors' => ['Mualliflarga', 'Авторам', 'For authors'],
        'howPublish' => ['Maqolani qanday chop etish mumkin?', 'Как опубликовать статью?', 'How to publish?'],
        'viewDocs' => ["Hujjatlarni ko'rish", 'Посмотреть документы', 'View documents'],
        'step1t' => ['Talablar bilan tanishing', 'Ознакомьтесь с требованиями', 'Read the guidelines'],
        'step1d' => ['Maqolani andoza va IMRAD tuzilmasi asosida tayyorlang.', 'Оформите статью по шаблону и структуре IMRAD.', 'Format your paper using the template and IMRAD structure.'],
        'step2t' => ['Maqolani yuboring', 'Отправьте статью', 'Submit online'],
        'step2d' => ['Faylni shaxsiy kabinet orqali bir necha daqiqada yuklang.', 'Загрузите файл через личный кабинет за пару минут.', 'Upload your file from your account in a few minutes.'],
        'step3t' => ['Taqriz va nashr', 'Рецензия и публикация', 'Review & publication'],
        'step3d' => ["Taqrizdan o'tgach, maqola navbatdagi sonda chop etiladi.", 'После рецензирования статья выходит в ближайшем выпуске.', 'After peer review, the paper appears in the next issue.'],
        'boardAll' => ["Barcha tahririyat a'zolari", 'Вся редакционная коллегия', 'Full editorial board'],
        'boardForming' => ["Tahririyat a'zolari shakllantirilmoqda", 'Редакционная коллегия формируется', 'The editorial board is being formed'],
        'boardMembers' => ["Tahririyat hay'ati a'zolari", 'Члены редакционной коллегии', 'Editorial Board Members'],
        'boardNone' => ["Tahririyat a'zolari hali qo'shilmagan.", 'Члены редакции ещё не добавлены.', 'Editorial board members have not been added yet.'],
        'boardMembersForming' => ["Tahririyat hay'ati a'zolari shakllantirilmoqda.", 'Состав редакционной коллегии формируется.', 'The editorial board is being formed.'],
        'photo34' => ['3x4 Rasm', 'Фото 3x4', '3x4 Photo'],
        'tiftUni' => ['TIFT universiteti', 'Университет TIFT', 'TIFT University'],
        'areasAccepted' => ["Jurnal qabul qiladigan yo'nalishlar", 'Направления, принимаемые журналом', 'Categories Accepted by the Journal'],
        'areasLead' => ["Tahririyat hay'ati quyidagi ilmiy yo'nalishlar bo'yicha maqolalar qabul qiladi:", 'Редакционная коллегия принимает статьи по следующим научным направлениям:', 'The editorial board accepts articles in the following fields:'],
        'areaOne' => ["Ilmiy yo'nalish", 'Научное направление', 'Scientific field'],
        'onlineSubmit' => ['Onlayn qabul', 'Онлайн приём', 'Online submission'],
        'reviewWeeks' => ['Hafta taqriz muddati', 'Недель на рецензирование', 'Weeks review period'],
        'research' => ['Ilmiy maqolalar', 'Научные статьи', 'Research articles'],
        'noArticles' => ['Hozircha maqolalar mavjud emas.', 'Статей пока нет.', 'No articles yet.'],
        'noIssues' => ['Hozircha nashr etilgan sonlar mavjud emas', 'Опубликованных выпусков пока нет', 'No published issues yet'],
        'contents' => ['Mundarija', 'Содержание', 'Contents'],
        'frequencyL' => ['Davriylik', 'Периодичность', 'Frequency'],
        'colTitle' => ['MAQOLA NOMI', 'НАЗВАНИЕ СТАТЬИ', 'ARTICLE TITLE'],
        'colAuthors' => ['MUALLIFLAR', 'АВТОРЫ', 'AUTHORS'],
        'colDownload' => ['YUKLAB OLISH', 'СКАЧАТЬ', 'DOWNLOAD'],
        'download' => ['Yuklab olish', 'Скачать', 'Download'],
        'pdfDownload' => ['PDF yuklab olish', 'Скачать PDF', 'Download PDF'],
        'open' => ["Ochib ko'rish", 'Открыть', 'Open'],
        'more' => ['Batafsil', 'Подробнее', 'Details'],
        'fullPub' => ["To'liq nashr", 'Полный выпуск', 'Full publication'],
        'fullPubDesc' => ["Ushbu sondagi barcha maqolalar va tahririyat sahifalari jamlangan to'liq sonni PDF formatida yuklab oling.", 'Скачайте полный выпуск в формате PDF, содержащий все опубликованные статьи и редакционные страницы.', 'Download the complete issue in PDF format containing all published articles and editorial pages.'],
        'fullIssuePdf' => ["To'liq sonni yuklab olish (PDF)", 'Скачать полный выпуск (PDF)', 'Download full issue (PDF)'],
        'downloadIssue' => ["To'liq sonni yuklab olish", 'Скачать выпуск', 'Download issue'],
        'backArchive' => ['Arxivga qaytish', 'Вернуться в архив', 'Back to Archive'],
        'viewIssue' => ["Sonni ko'rish", 'Открыть выпуск', 'View issue'],
        'openShort' => ['Ochish', 'Открыть', 'Open'],
        'read' => ["O'qish", 'Читать', 'Read'],
        'abstract' => ['Annotatsiya', 'Аннотация', 'Abstract'],
        'keywords' => ["Kalit so'zlar", 'Ключевые слова', 'Keywords'],
        'downloadArticle' => ['Maqolani yuklab olish', 'Скачать статью', 'Download article'],
        'openBrowser' => ['Brauzerda ochish', 'Открыть в браузере', 'Open in browser'],
        'cite' => ['Iqtibos keltirish', 'Цитировать', 'Cite'],
        'format' => ['Format:', 'Формат:', 'Format:'],
        'copy' => ['Nusxalash', 'Копировать', 'Copy'],
        'copied' => ['Nusxalandi!', 'Скопировано!', 'Copied!'],
        'views' => ["Ko'rishlar", 'Просмотры', 'Views'],
        'downloads' => ['Yuklamalar', 'Загрузки', 'Downloads'],
        'pages' => ['Sahifalar', 'Страницы', 'Pages'],
        'published' => ['Chop etilgan', 'Опубликовано', 'Published'],
        'share' => ['Ulashish', 'Поделиться', 'Share'],
        'copyLink' => ['Havolani nusxalash', 'Скопировать ссылку', 'Copy link'],
        'articleDetails' => ["Maqola ma'lumotlari", 'Данные статьи', 'Article Details'],
        'category' => ["Yo'nalish", 'Направление', 'Category'],
        'journalIssue' => ['Jurnal soni', 'Номер журнала', 'Journal Issue'],
        'year' => ['Yil', 'Год', 'Year'],
        'author' => ['Muallif', 'Автор', 'Author'],
        'backHome' => ['Bosh sahifaga qaytish', 'Вернуться на главную', 'Back to Home'],
        'noAuthor' => ["Muallif ko'rsatilmagan", 'Автор не указан', 'Author not specified'],
        'noArchives' => ['Arxivlar mavjud emas', 'Архивы отсутствуют', 'Archives not available'],
        'noArchivesDesc' => ['Hozircha hech qanday jurnal soni chop etilmagan.', 'Пока никаких выпусков журнала не было опубликовано.', 'No journal issues have been published yet.'],
        'noArticlesT' => ['Maqolalar mavjud emas', 'Статьи отсутствуют', 'No articles available'],
        'noArticlesD' => ['Ushbu arxiv soniga hali maqolalar yuklanmagan.', 'В этот выпуск архива ещё не загружены статьи.', 'No articles have been uploaded to this archive issue yet.'],
        'login' => ['Kirish', 'Войти', 'Log in'],
        'dashboard' => ['Shaxsiy kabinet', 'Личный кабинет', 'Dashboard'],
        'logout' => ['Chiqish', 'Выйти', 'Log out'],
        'university' => ['Toshkent xalqaro moliyaviy boshqaruv va texnologiyalar universiteti', 'Ташкентский международный университет финансового управления и технологий', 'Tashkent International University of Financial Management and Technologies'],
        'address' => ["Toshkent shahri, Mirobod tumani, Amir Temur ko'chasi, 15-uy", 'г. Ташкент, Мирабадский район, улица Амира Темура, 15', '15 Amir Temur Street, Mirabad district, Tashkent'],
        'weekAria' => ["So'nggi 7 kunlik tashriflar", 'Посещения за 7 дней', 'Visits over the last 7 days'],
    ];

    public static function idx(string $lang): int
    {
        return ['uz' => 0, 'ru' => 1, 'en' => 2][$lang] ?? 0;
    }

    public static function get(string $lang): array
    {
        $i = self::idx($lang);
        return array_map(fn ($v) => $v[$i], self::STRINGS);
    }

    protected static function pick(string $lang, string $uz, string $ru, string $en): string
    {
        return [$uz, $ru, $en][self::idx($lang)];
    }

    protected static function ruPlural(int $n, string $one, string $few, string $many): string
    {
        $n10 = $n % 10;
        $n100 = $n % 100;
        if ($n10 === 1 && $n100 !== 11) {
            return $one;
        }
        if ($n10 >= 2 && $n10 <= 4 && ($n100 < 10 || $n100 >= 20)) {
            return $few;
        }
        return $many;
    }

    public static function nArticles(string $lang, int $n): string
    {
        return self::pick($lang, "{$n} ta maqola", "{$n} статей", "{$n} articles");
    }

    public static function nIssues(string $lang, int $n): string
    {
        return self::pick($lang, "{$n} ta son", $n . ' ' . self::ruPlural($n, 'выпуск', 'выпуска', 'выпусков'), $n . ($n === 1 ? ' issue' : ' issues'));
    }

    public static function nIssuesAvail(string $lang, int $n): string
    {
        return self::pick($lang, "{$n} ta son mavjud", $n . ' ' . self::ruPlural($n, 'выпуск', 'выпуска', 'выпусков'), $n . ($n === 1 ? ' issue' : ' issues'));
    }

    public static function nSections(string $lang, int $n): string
    {
        return self::pick($lang, "{$n} ta yo'nalish", $n . ' ' . self::ruPlural($n, 'направление', 'направления', 'направлений'), $n . ($n === 1 ? ' section' : ' sections'));
    }

    public static function portalCounts(string $lang, int $articles, int $issues): string
    {
        return self::pick($lang, "{$articles} maqola · {$issues} son", "{$articles} статей · {$issues} выпусков", "{$articles} articles · {$issues} issues");
    }

    public static function issueTitle(string $lang, $year, $num): string
    {
        return self::pick($lang, "{$year}-yil, {$num}-son", "{$year} год, №{$num}", "Year {$year}, Issue {$num}");
    }

    public static function volIssue(string $lang, $vol, $num): string
    {
        return self::pick($lang, "Jild {$vol}, Son {$num}", "Том {$vol}, Выпуск {$num}", "Volume {$vol}, Issue {$num}");
    }

    public static function latestLine(string $lang, $year, $vol, $num): string
    {
        return self::pick($lang, "{$year}-yil · {$vol}-jild · {$num}-son", "{$year} · Том {$vol} · Выпуск {$num}", "{$year} · Vol. {$vol} · Issue {$num}");
    }

    public static function archLine(string $lang, $vol, $num): string
    {
        return self::pick($lang, "{$vol}-jild, {$num}-son", "Том {$vol}, выпуск {$num}", "Volume {$vol}, issue {$num}");
    }

    public static function volYear(string $lang, $vol, $year): string
    {
        return self::pick($lang, "{$vol}-jild · {$year}", "Том {$vol} · {$year}", "Vol. {$vol} · {$year}");
    }

    public static function volOnly(string $lang, $vol): string
    {
        return self::pick($lang, "{$vol}-jild", "Том {$vol}", "Volume {$vol}");
    }

    public static function fullIssueOf(string $lang, $year, $num): string
    {
        return self::pick($lang, "{$year}-yil, {$num}-son to'liq nashri", "Полный выпуск № {$num} за {$year} год", "Full issue {$num}, {$year}");
    }

    public static function betlar(string $lang, $start, $end): string
    {
        return self::pick($lang, "{$start}-{$end}-betlar", "с. {$start}–{$end}", "pp. {$start}–{$end}");
    }

    public static function pagesS(string $lang, $start, $end): string
    {
        return self::pick($lang, "(S. {$start}-{$end})", "(С. {$start}-{$end})", "(P. {$start}-{$end})");
    }

    /** "Yiliga 4 marta" -> "4 раза в год" / "4 times a year" (eski saytdagi frequency filtri kabi) */
    public static function frequency(string $lang, string $value): string
    {
        $value = trim($value);
        if ($value === '') {
            return '—';
        }
        if (preg_match('/^\s*(?:yiliga\s+(\d+)\s*(?:marta|son)|(\d+)\s+раза?\s+в\s+год|(\d+)\s+times\s+a\s+year)\s*$/iu', $value, $m)) {
            $n = (int) ($m[1] ?: ($m[2] ?? '') ?: ($m[3] ?? ''));
            if ($lang === 'uz') {
                return "Yiliga {$n} marta";
            }
            return $lang === 'ru'
                ? $n . ' ' . self::ruPlural($n, 'раз', 'раза', 'раз') . ' в год'
                : ($n === 1 ? 'Once a year' : ($n === 2 ? 'Twice a year' : "{$n} times a year"));
        }
        return $value;
    }

    /** O'zbek kirill yozuvini lotinga o'girish (rasmiy imlo qoidalari asosida, soddalashtirilgan) */
    public static function cyrToLat(string $text): string
    {
        static $cache = [];
        if (isset($cache[$text])) {
            return $cache[$text];
        }
        $map = [
            'ў' => "o'", 'Ў' => "O'", 'ғ' => "g'", 'Ғ' => "G'", 'қ' => 'q', 'Қ' => 'Q', 'ҳ' => 'h', 'Ҳ' => 'H',
            'ё' => 'yo', 'Ё' => 'Yo', 'ю' => 'yu', 'Ю' => 'Yu', 'я' => 'ya', 'Я' => 'Ya', 'ч' => 'ch', 'Ч' => 'Ch',
            'ш' => 'sh', 'Ш' => 'Sh', 'щ' => 'sh', 'Щ' => 'Sh', 'ж' => 'j', 'Ж' => 'J', 'ц' => 's', 'Ц' => 'S',
            'а' => 'a', 'А' => 'A', 'б' => 'b', 'Б' => 'B', 'в' => 'v', 'В' => 'V', 'г' => 'g', 'Г' => 'G',
            'д' => 'd', 'Д' => 'D', 'з' => 'z', 'З' => 'Z', 'и' => 'i', 'И' => 'I', 'й' => 'y', 'Й' => 'Y',
            'к' => 'k', 'К' => 'K', 'л' => 'l', 'Л' => 'L', 'м' => 'm', 'М' => 'M', 'н' => 'n', 'Н' => 'N',
            'о' => 'o', 'О' => 'O', 'п' => 'p', 'П' => 'P', 'р' => 'r', 'Р' => 'R', 'с' => 's', 'С' => 'S',
            'т' => 't', 'Т' => 'T', 'у' => 'u', 'У' => 'U', 'ф' => 'f', 'Ф' => 'F', 'х' => 'x', 'Х' => 'X',
            'ъ' => "'", 'Ъ' => "'", 'ь' => '', 'Ь' => '', 'э' => 'e', 'Э' => 'E', 'ы' => 'i', 'Ы' => 'I',
        ];
        // "е" so'z boshida va unlidan keyin "ye", aks holda "e"
        $out = preg_replace_callback('/(^|[\s\p{P}аеёиоуўэюяъьАЕЁИОУЎЭЮЯЪЬ])([еЕ])/u', function ($m) {
            return $m[1] . ($m[2] === 'Е' ? 'Ye' : 'ye');
        }, $text);
        $out = strtr($out, $map + ['е' => 'e', 'Е' => 'E']);
        return $cache[$text] = $out;
    }
}
