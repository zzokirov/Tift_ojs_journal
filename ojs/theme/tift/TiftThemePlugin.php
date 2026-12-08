<?php

/**
 * TIFT ilmiy jurnallari uchun OJS 3.5 mavzusi.
 *
 * journal.tift.uz (Django) saytining ko'rinishini 1:1 takrorlaydi: o'sha
 * Tailwind sozlamalari, shriftlar, Font Awesome va HTML belgilash
 * (templates/frontend/...). Ma'lumotlar OJS'dan olinadi va shablonlarga
 * tayyor massivlar ko'rinishida beriladi (setupTemplateData).
 *
 * Default mavzu "ota" mavzu bo'lib qoladi: biz qayta yozmagan sahifalar
 * (kirish, ro'yxatdan o'tish, qidiruv, "Jurnal haqida" va h.k.) uning
 * uslublari bilan, lekin bizning header/footer ichida ko'rsatiladi.
 */

namespace APP\plugins\themes\tift;

use APP\core\Application;
use APP\facades\Repo;
use APP\submission\Submission;
use Illuminate\Support\Facades\DB;
use PKP\db\DAORegistry;
use PKP\facades\Locale;
use PKP\plugins\Hook;
use PKP\plugins\ThemePlugin;

class TiftThemePlugin extends ThemePlugin
{
    /** Bizning to'liq qayta yozilgan sahifalarimiz (eski sayt markup'i bilan) */
    public const CUSTOM_TEMPLATES = [
        'frontend/pages/indexJournal.tpl',
        'frontend/pages/issueArchive.tpl',
        'frontend/pages/issue.tpl',
        'frontend/pages/article.tpl',
        'frontend/pages/indexSite.tpl',
        'frontend/pages/editorialMasthead.tpl',
    ];

    public function init()
    {
        $this->setParent('defaultthemeplugin');

        $this->addOption('variant', 'FieldOptions', [
            'type' => 'radio',
            'label' => __('plugins.themes.tift.option.variant.label'),
            'options' => [
                ['value' => 'finance', 'label' => __('plugins.themes.tift.option.variant.finance')],
                ['value' => 'arch', 'label' => __('plugins.themes.tift.option.variant.arch')],
            ],
            'default' => 'finance',
        ]);
        $this->addOption('researchAreas', 'FieldText', [
            'label' => __('plugins.themes.tift.option.researchAreas.label'),
            'description' => __('plugins.themes.tift.option.researchAreas.description'),
            'default' => '',
        ]);
        $this->addOption('frequency', 'FieldText', [
            'label' => __('plugins.themes.tift.option.frequency.label'),
            'default' => 'Yiliga 4 marta',
        ]);

        // Eski saytdagi shriftlar va Font Awesome 6 (Tailwind runtime header.tpl'da yuklanadi)
        $this->addStyle('tift-fonts', 'assets/css/fonts.css');
        $this->addStyle('tift-fa', 'assets/css/fontawesome.min.css');

        Hook::add('TemplateManager::display', [$this, 'setupTemplateData']);
        Hook::add('Locale::translate', [$this, 'translateFallback']);

        $this->defaultToUzbek();
    }

    /**
     * Eski saytda birinchi kirishda til o'zbekcha edi. OJS esa brauzer tiliga
     * qaraydi; shuning uchun foydalanuvchi tilni o'zi tanlamagan bo'lsa,
     * birinchi tashrifda uz_Latn o'rnatiladi (keyin tanlovi saqlanadi).
     */
    protected function defaultToUzbek(): void
    {
        try {
            if (PHP_SAPI === 'cli' || isset($_COOKIE['tift_lang_init'])) {
                return;
            }
            $request = Application::get()->getRequest();
            $context = $request->getContext();
            // Jurnal sahifasida jurnal tillari, portalda (kontekstsiz) sayt tillari
            $supported = $context ? (array) $context->getSupportedLocales() : (array) $request->getSite()->getSupportedLocales();
            if (!in_array('uz_Latn', $supported)) {
                return;
            }
            // URL'da til ko'rsatilgan bo'lsa (/{jurnal}/en/...), unga tegmaymiz:
            // aks holda cookie saqlamaydigan mijozlar (botlar) cheksiz redirectga tushadi.
            $path = (string) parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH);
            $segments = array_filter(explode('/', $path), 'strlen');
            if (array_intersect($segments, $supported)) {
                return;
            }
            setcookie('tift_lang_init', '1', ['expires' => time() + 31536000, 'path' => '/', 'samesite' => 'Lax']);
            $_COOKIE['tift_lang_init'] = '1';
            if (isset($_COOKIE['currentLocale'])) {
                return; // foydalanuvchi allaqachon tanlagan
            }
            $request->getSession()->put('currentLocale', 'uz_Latn');
            $request->setCookieVar('currentLocale', 'uz_Latn');
            Locale::setLocale('uz_Latn');
        } catch (\Throwable $e) {
            error_log('TIFT theme: ' . $e->getMessage());
        }
    }

    public function getDisplayName()
    {
        return __('plugins.themes.tift.name');
    }

    public function getDescription()
    {
        return __('plugins.themes.tift.description');
    }

    // ───────────────────────────── Shablon ma'lumotlari ─────────────────────────────

    public function setupTemplateData($hookName, $args)
    {
        $templateMgr = $args[0];
        $template = (string) $args[1];
        if (!str_starts_with($template, 'frontend/')) {
            return false;
        }
        try {
            $this->assignCommon($templateMgr, $template);
        } catch (\Throwable $e) {
            error_log('TIFT theme: ' . $e);
        }
        return false;
    }

    protected function lang(): string
    {
        $locale = Locale::getLocale();
        if (str_starts_with($locale, 'ru')) {
            return 'ru';
        }
        if (str_starts_with($locale, 'en')) {
            return 'en';
        }
        return 'uz';
    }

    protected function assignCommon($templateMgr, string $template): void
    {
        $request = Application::get()->getRequest();
        $context = $request->getContext();
        $lang = $this->lang();
        $t = TiftStrings::get($lang);

        $vars = [
            'tiftLang' => $lang,
            't' => $t,
            'tiftCustom' => in_array($template, self::CUSTOM_TEMPLATES),
            'tiftAssets' => $request->getBaseUrl() . '/' . $this->getPluginPath() . '/assets',
            'tiftPage' => $request->getRequestedPage() ?: 'index',
            'tiftOp' => $request->getRequestedOp() ?: 'index',
            'tiftYear' => date('Y'),
            'tiftUser' => $request->getUser() ? true : false,
        ];

        // Til tugmalari (UZ / RU / EN)
        $source = ($_SERVER['SERVER_NAME'] ?? '') . ($_SERVER['REQUEST_URI'] ?? '/');
        $supported = $context ? (array) $context->getSupportedLocales() : (array) $request->getSite()->getSupportedLocales();
        $langs = [];
        foreach (['uz' => 'uz_Latn', 'ru' => 'ru', 'en' => 'en'] as $code => $loc) {
            if (in_array($loc, $supported)) {
                $langs[$code] = $request->url(null, 'user', 'setLocale', [$loc], ['source' => $source]);
            }
        }
        $vars['tiftLangs'] = $langs;

        if (!$context) {
            if ($template === 'frontend/pages/indexSite.tpl') {
                $vars['tiftPortal'] = $this->portalData($request, $lang);
            }
            $templateMgr->assign($vars);
            return;
        }

        $variant = $this->getOption('variant') === 'arch' ? 'arch' : 'finance';
        $cid = $context->getId();
        $vars += [
            'tiftVariant' => $variant,
            'tiftJournalTitle' => $context->getLocalizedName(),
            'tiftIssn' => $context->getData('printIssn') ?: $context->getData('onlineIssn'),
            'tiftIsMoliya' => str_contains($context->getPath(), 'moliya'),
            'tiftUrls' => [
                'home' => $request->url(null, 'index'),
                'archive' => $request->url(null, 'issue', 'archive'),
                'board' => $request->url(null, 'about', 'editorialMasthead'),
                'docs' => $request->url(null, 'about', 'submissions'),
                'conf' => $request->url(null, 'announcement'),
                'submit' => $request->url(null, 'submission'),
                'login' => $request->url(null, 'login'),
                'logout' => $request->url(null, 'login', 'signOut'),
                'dashboard' => $request->url(null, 'submissions'),
                'portal' => $request->url('index', 'index'),
            ],
            'tiftJournals' => $this->journalList($request, $cid),
        ];

        switch ($template) {
            case 'frontend/pages/indexJournal.tpl':
                $vars['tiftHome'] = $this->homeData($request, $context, $templateMgr, $lang, $t);
                break;
            case 'frontend/pages/issueArchive.tpl':
                $vars['tiftArchive'] = $this->archiveData($request, $context, $lang);
                break;
            case 'frontend/pages/issue.tpl':
                $issue = $templateMgr->getTemplateVars('issue');
                if ($issue) {
                    $vars['tiftIssue'] = $this->issueData($request, $context, $issue, $lang, true);
                }
                break;
            case 'frontend/pages/article.tpl':
                $vars['tiftArticle'] = $this->articleData($request, $context, $templateMgr, $lang);
                break;
            case 'frontend/pages/editorialMasthead.tpl':
                $vars['tiftBoard'] = $this->boardData($context);
                $vars['tiftAreas'] = array_values(array_filter(array_map('trim',
                    explode(',', (string) $this->getOption('researchAreas')))));
                break;
        }

        $templateMgr->assign($vars);
    }

    // ───────────────────────────── Yordamchilar ─────────────────────────────

    protected function journalList($request, int $currentId): array
    {
        $list = [];
        $contexts = Application::getContextDAO()->getAll(true)->toArray();
        foreach ($contexts as $ctx) {
            $cover = null;
            $thumb = $ctx->getLocalizedData('journalThumbnail');
            if (is_array($thumb) && !empty($thumb['uploadName'])) {
                $cover = $request->getBaseUrl() . '/public/journals/' . $ctx->getId() . '/' . rawurlencode($thumb['uploadName']);
            } else {
                $latest = $this->sortedIssues($ctx->getId(), 1);
                $cover = $latest ? $latest[0]->getLocalizedCoverImageUrl() : null;
            }
            $list[] = [
                'title' => $ctx->getLocalizedName(),
                'url' => $request->url($ctx->getPath(), 'index'),
                'issn' => $ctx->getData('printIssn') ?: $ctx->getData('onlineIssn'),
                'cover' => $cover,
                'current' => $ctx->getId() === $currentId,
            ];
        }
        return $list;
    }

    /** Nashr etilgan sonlar: yil va raqam bo'yicha kamayish tartibida (eski saytdagidek) */
    protected function sortedIssues(int $contextId, ?int $limit = null): array
    {
        $issues = Repo::issue()->getCollector()
            ->filterByContextIds([$contextId])
            ->filterByPublished(true)
            ->getMany()
            ->toArray();
        usort($issues, function ($a, $b) {
            return [(int) $b->getYear(), (int) $b->getVolume(), (int) $b->getNumber(), $b->getId()]
                <=> [(int) $a->getYear(), (int) $a->getVolume(), (int) $a->getNumber(), $a->getId()];
        });
        return $limit ? array_slice($issues, 0, $limit) : array_values($issues);
    }

    protected function publishedCount(int $contextId, ?int $issueId = null): int
    {
        $c = Repo::submission()->getCollector()
            ->filterByContextIds([$contextId])
            ->filterByStatus([Submission::STATUS_PUBLISHED]);
        if ($issueId) {
            $c->filterByIssueIds([$issueId]);
        }
        return $c->getCount();
    }

    protected function issueGalleyUrl($request, $issue): ?string
    {
        $galleys = DAORegistry::getDAO('IssueGalleyDAO')->getByIssueId($issue->getId());
        foreach ((array) $galleys as $galley) {
            return $request->url(null, 'issue', 'download', [$issue->getBestIssueId(), $galley->getBestGalleyId()]);
        }
        return null;
    }

    protected function pagesOf(?string $pages): array
    {
        $pages = trim((string) $pages);
        if ($pages === '') {
            return [null, null];
        }
        $parts = preg_split('/\s*[-–—]\s*/u', $pages);
        return [$parts[0] ?? null, $parts[1] ?? null];
    }

    protected function plainText(?string $html): string
    {
        $text = html_entity_decode(strip_tags((string) $html), ENT_QUOTES | ENT_HTML5, 'UTF-8');
        return trim(preg_replace('/\s+/u', ' ', $text));
    }

    protected function truncateWords(string $text, int $words): string
    {
        $parts = preg_split('/\s+/u', $text, -1, PREG_SPLIT_NO_EMPTY);
        if (count($parts) <= $words) {
            return $text;
        }
        return implode(' ', array_slice($parts, 0, $words)) . ' …';
    }

    protected function issueSummary($request, $context, $issue, string $lang): array
    {
        $year = $issue->getYear();
        $vol = $issue->getVolume();
        $num = $issue->getNumber();
        $date = $issue->getDatePublished();
        $count = $this->publishedCount($context->getId(), $issue->getId());
        return [
            'id' => $issue->getId(),
            'url' => $request->url(null, 'issue', 'view', [$issue->getBestIssueId()]),
            'cover' => $issue->getLocalizedCoverImageUrl(),
            'year' => $year,
            'volume' => $vol,
            'number' => $num,
            'number02' => is_numeric($num) ? sprintf('%02d', (int) $num) : $num,
            'title' => $issue->getLocalizedTitle(),
            'date' => $date ? date('d.m.Y', strtotime($date)) : '',
            'articleCount' => $count,
            'articleCountText' => TiftStrings::nArticles($lang, $count),
            'issueTitle' => TiftStrings::issueTitle($lang, $year, $num),
            'volIssue' => TiftStrings::volIssue($lang, $vol, $num),
            'volIssueYear' => TiftStrings::volIssue($lang, $vol, $num) . ', ' . $year,
            'latestLine' => TiftStrings::latestLine($lang, $year, $vol, $num),
            'archLine' => TiftStrings::archLine($lang, $vol, $num),
            'volYear' => TiftStrings::volYear($lang, $vol, $year),
            'volOnly' => TiftStrings::volOnly($lang, $vol),
            'fullIssueOf' => TiftStrings::fullIssueOf($lang, $year, $num),
            'pdfUrl' => $this->issueGalleyUrl($request, $issue),
        ];
    }

    /** Son ma'lumoti + bo'limlar bo'yicha guruhlangan maqolalar */
    protected function issueData($request, $context, $issue, string $lang, bool $withGroups): array
    {
        $data = $this->issueSummary($request, $context, $issue, $lang);
        if (!$withGroups) {
            return $data;
        }
        $submissions = Repo::submission()->getCollector()
            ->filterByContextIds([$context->getId()])
            ->filterByIssueIds([$issue->getId()])
            ->filterByStatus([Submission::STATUS_PUBLISHED])
            ->orderBy(\APP\submission\Collector::ORDERBY_SEQUENCE, \APP\submission\Collector::ORDER_DIR_ASC)
            ->getMany();

        $groups = [];
        foreach (Repo::section()->getByIssueId($issue->getId()) as $section) {
            $groups[$section->getId()] = [
                'title' => $section->getLocalizedTitle(),
                'articles' => [],
            ];
        }
        foreach ($submissions as $submission) {
            $pub = $submission->getCurrentPublication();
            $sid = $pub->getData('sectionId');
            if (!isset($groups[$sid])) {
                $groups[$sid] = ['title' => null, 'articles' => []];
            }
            $groups[$sid]['articles'][] = $this->articleRow($request, $submission, $pub, $lang);
        }
        $groups = array_values(array_filter($groups, fn ($g) => count($g['articles']) > 0));
        foreach ($groups as &$g) {
            $g['countText'] = count($g['articles']) . ' ' . TiftStrings::get($lang)['papers'];
        }
        unset($g);
        $data['groups'] = $groups;
        $data['groupCountText'] = TiftStrings::nSections($lang, count($groups));
        return $data;
    }

    protected function authorNames($pub): array
    {
        $names = [];
        foreach ($pub->getData('authors') ?? [] as $author) {
            $names[] = trim($author->getFullName(false));
        }
        return array_values(array_filter($names));
    }

    protected function pdfGalley($pub)
    {
        $first = null;
        foreach ($pub->getData('galleys') ?? [] as $galley) {
            if ($galley->getData('urlRemote')) {
                continue;
            }
            if ($galley->isPdfGalley()) {
                return $galley;
            }
            $first ??= $galley;
        }
        return $first;
    }

    protected function articleRow($request, $submission, $pub, string $lang): array
    {
        $best = $submission->getBestId();
        [$start, $end] = $this->pagesOf($pub->getData('pages'));
        $galley = $this->pdfGalley($pub);
        return [
            'title' => $this->plainText($pub->getLocalizedFullTitle(null, 'html')),
            'url' => $request->url(null, 'article', 'view', [$best]),
            'authors' => implode(', ', $this->authorNames($pub)),
            'start' => $start,
            'end' => $end,
            'pdfUrl' => $galley ? $request->url(null, 'article', 'download', [$best, $galley->getBestGalleyId()]) : null,
            'betlar' => $start && $end ? TiftStrings::betlar($lang, $start, $end) : null,
        ];
    }

    protected function metricSum(int $contextId, ?int $submissionId, int $assocType, ?string $since = null): int
    {
        try {
            $q = DB::table('metrics_submission')->where('context_id', $contextId)->where('assoc_type', $assocType);
            if ($submissionId) {
                $q->where('submission_id', $submissionId);
            }
            if ($since) {
                $q->where('date', '>=', $since);
            }
            return (int) $q->sum('metric');
        } catch (\Throwable $e) {
            return 0;
        }
    }

    protected function homeData($request, $context, $templateMgr, string $lang, array $t): array
    {
        $cid = $context->getId();
        $issues = $this->sortedIssues($cid);
        $current = $templateMgr->getTemplateVars('issue');

        $latest = null;
        if ($current) {
            $latest = $this->issueData($request, $context, $current, $lang, true);
        } elseif ($issues) {
            $latest = $this->issueData($request, $context, $issues[0], $lang, true);
        }

        $recent = [];
        foreach (array_slice($issues, 0, 5) as $issue) {
            $recent[] = $this->issueSummary($request, $context, $issue, $lang);
        }

        // Ko'rsatkichlar: maqola sahifasi ko'rishlari va so'nggi 7 kun
        $views = $this->metricSum($cid, null, Application::ASSOC_TYPE_SUBMISSION);
        $downloads = $this->metricSum($cid, null, Application::ASSOC_TYPE_SUBMISSION_FILE);
        $week = [];
        try {
            $rows = DB::table('metrics_submission')
                ->where('context_id', $cid)
                ->where('assoc_type', Application::ASSOC_TYPE_SUBMISSION)
                ->where('date', '>=', date('Y-m-d', strtotime('-6 days')))
                ->groupBy('date')
                ->select('date', DB::raw('SUM(metric) AS total'))
                ->pluck('total', 'date')
                ->toArray();
            for ($i = 6; $i >= 0; $i--) {
                $d = date('Y-m-d', strtotime("-{$i} days"));
                $week[] = ['label' => date('d.m', strtotime($d)), 'value' => (int) ($rows[$d] ?? 0)];
            }
        } catch (\Throwable $e) {
            $week = [];
        }

        $areas = array_values(array_filter(array_map('trim', explode(',', (string) $this->getOption('researchAreas')))));

        $thumb = $context->getLocalizedData('journalThumbnail');
        $journalCover = (is_array($thumb) && !empty($thumb['uploadName']))
            ? $request->getBaseUrl() . '/public/journals/' . $cid . '/' . rawurlencode($thumb['uploadName'])
            : ($issues ? $issues[0]->getLocalizedCoverImageUrl() : null);

        return [
            'description' => $this->truncateWords($this->plainText($context->getLocalizedData('description')), 40),
            'totalArticles' => $this->publishedCount($cid),
            'issueCount' => count($issues),
            'views' => $views,
            'downloads' => $downloads,
            'week' => $week,
            'weekValues' => implode(',', array_column($week, 'value')),
            'weekLabels' => implode(',', array_column($week, 'label')),
            'latest' => $latest,
            'recent' => $recent,
            'areas' => $areas,
            'frequency' => TiftStrings::frequency($lang, (string) $this->getOption('frequency')),
            'journalCover' => $journalCover,
            'staff' => $this->mastheadStaff($context, 6),
        ];
    }

    /** Rahbariyat kartochkalarida ko'rsatiladigan rollar (import_board.php nomlari, inglizcha) */
    public const LEADERSHIP_ROLES = ['Editor-in-Chief', 'Deputy Editor-in-Chief', 'Executive Secretary'];

    protected function mastheadStaff($context, int $limit): array
    {
        $all = $this->boardData($context);
        $list = array_merge($all['leadership'], $all['members']);
        usort($list, fn ($a, $b) => [$a['order'], $a['name']] <=> [$b['order'], $b['name']]);
        return array_slice($list, 0, $limit);
    }

    /**
     * Tahririyat: masthead rollaridagi foydalanuvchilar, eski saytdagi tartibda.
     * @return array{leadership: array, members: array}
     */
    protected function boardData($context): array
    {
        static $cache = [];
        $cid = (int) $context->getId();
        if (isset($cache[$cid])) {
            return $cache[$cid];
        }
        $leadership = $members = [];
        try {
            $request = Application::get()->getRequest();
            $publicDir = $request->getBaseUrl() . '/' . (new \PKP\file\PublicFileManager())->getSiteFilesPath();
            $locale = Locale::getLocale();
            $roles = Repo::userGroup()->getSortedMastheadUserGroups($context);
            $ids = Repo::userGroup()->getMastheadUserIdsByRoleIds($roles->all(), $cid);
            $userIds = array_merge([], ...array_values(array_map('array_values', $ids)));
            $extra = [];
            if ($userIds) {
                foreach (DB::table('user_settings')->whereIn('user_id', $userIds)
                    ->whereIn('setting_name', ['tiftBoardOrder', 'tiftDegree', 'tiftShowEmail'])->get() as $row) {
                    $extra[$row->user_id][$row->setting_name][$row->locale] = $row->setting_value;
                }
            }
            $seen = [];
            $rank = 0;
            foreach ($roles as $groupId => $group) {
                $rank++;
                $groupName = $group->name;
                $en = is_array($groupName) ? ($groupName['en'] ?? '') : '';
                $isLead = in_array($en, self::LEADERSHIP_ROLES, true);
                foreach ($ids[$groupId] ?? [] as $userId) {
                    if (isset($seen[$userId])) {
                        continue;
                    }
                    $user = Repo::user()->get($userId, true);
                    if (!$user || $user->getUsername() === 'admin') {
                        continue;
                    }
                    $seen[$userId] = true;
                    $name = (string) ($user->getLocalizedData('preferredPublicName') ?: $user->getFullName());
                    $img = $user->getData('profileImage');
                    $x = $extra[$userId] ?? [];
                    $deg = $x['tiftDegree'] ?? [];
                    $row = [
                        'name' => $name,
                        'initial' => mb_substr($name, 0, 1),
                        'position' => (string) $group->getLocalizedData('name'),
                        'roleKey' => $en,
                        'isMember' => $en === 'Editorial Board Member',
                        'photo' => !empty($img['uploadName']) ? $publicDir . '/' . $img['uploadName'] : null,
                        'degree' => $deg[$locale] ?? ($deg ? reset($deg) : ''),
                        'bio' => $this->plainText((string) $user->getLocalizedData('biography')),
                        'workplace' => (string) $user->getLocalizedData('affiliation'),
                        'email' => !empty($x['tiftShowEmail']) ? $user->getEmail() : '',
                        'order' => isset($x['tiftBoardOrder']['']) ? (int) $x['tiftBoardOrder'][''] : 1000 + $rank,
                    ];
                    if ($isLead) {
                        $leadership[] = $row;
                    } else {
                        $members[] = $row;
                    }
                }
            }
            $sort = fn ($a, $b) => [$a['order'], $a['name']] <=> [$b['order'], $b['name']];
            usort($leadership, $sort);
            usort($members, $sort);
        } catch (\Throwable $e) {
            error_log('TIFT theme (board): ' . $e->getMessage());
        }
        return $cache[$cid] = ['leadership' => $leadership, 'members' => $members];
    }

    protected function archiveData($request, $context, string $lang): array
    {
        $items = [];
        $prevYear = null;
        foreach ($this->sortedIssues($context->getId()) as $issue) {
            $row = $this->issueSummary($request, $context, $issue, $lang);
            $row['newYear'] = $row['year'] !== $prevYear;
            $prevYear = $row['year'];
            $items[] = $row;
        }
        return [
            'issues' => $items,
            'countText' => TiftStrings::nIssues($lang, count($items)),
            'countAvailText' => TiftStrings::nIssuesAvail($lang, count($items)),
        ];
    }

    protected function articleData($request, $context, $templateMgr, string $lang): array
    {
        $article = $templateMgr->getTemplateVars('article');
        $pub = $templateMgr->getTemplateVars('publication') ?: $article->getCurrentPublication();
        $issue = $templateMgr->getTemplateVars('issue');
        $section = $templateMgr->getTemplateVars('section');
        $best = $article->getBestId();

        $names = $this->authorNames($pub);
        $institutions = [];
        foreach ($pub->getData('authors') ?? [] as $author) {
            $aff = trim((string) $author->getLocalizedAffiliationNamesAsString(null, ', '));
            if ($aff !== '' && !in_array($aff, $institutions)) {
                $institutions[] = $aff;
            }
        }

        $keywords = [];
        foreach ((array) $pub->getLocalizedData('keywords') as $kw) {
            $keywords[] = is_array($kw) ? ($kw['name'] ?? '') : (string) $kw;
        }
        $keywords = array_values(array_filter(array_map('trim', $keywords)));

        [$start, $end] = $this->pagesOf($pub->getData('pages'));
        $galley = $this->pdfGalley($pub);
        $published = $pub->getData('datePublished');
        $title = $this->plainText($pub->getLocalizedFullTitle(null, 'html'));
        $authorString = implode(', ', $names);

        $issueInfo = $issue ? $this->issueSummary($request, $context, $issue, $lang) : null;

        $cite = [
            'authors' => $authorString,
            'title' => $title,
            'journal' => $context->getLocalizedName(),
            'year' => $published ? date('Y', strtotime($published)) : ($issue ? (string) $issue->getYear() : date('Y')),
            'volume' => $issue ? (string) $issue->getVolume() : '1',
            'number' => $issue ? (string) $issue->getNumber() : '1',
            'pages' => $start && $end ? "{$start}-{$end}" : '',
            'pk' => (string) $article->getId(),
        ];

        return [
            'title' => $title,
            'isUpper' => $title === mb_strtoupper($title),
            'authors' => $authorString,
            'institution' => implode('; ', $institutions),
            'initial' => $authorString !== '' ? mb_substr($authorString, 0, 1) : 'M',
            'abstract' => $pub->getLocalizedData('abstract'),
            'keywords' => $keywords,
            'section' => $section ? $section->getLocalizedTitle() : null,
            'issue' => $issueInfo,
            'start' => $start,
            'end' => $end,
            'pagesS' => $start && $end ? TiftStrings::pagesS($lang, $start, $end) : null,
            'published' => $published ? date('d.m.Y', strtotime($published)) : null,
            'pdfUrl' => $galley ? $request->url(null, 'article', 'download', [$best, $galley->getBestGalleyId()]) : null,
            'viewUrl' => $galley ? $request->url(null, 'article', 'view', [$best, $galley->getBestGalleyId()]) : null,
            'views' => $this->metricSum($context->getId(), $article->getId(), Application::ASSOC_TYPE_SUBMISSION),
            'downloads' => $this->metricSum($context->getId(), $article->getId(), Application::ASSOC_TYPE_SUBMISSION_FILE),
            'shareUrl' => $request->url(null, 'article', 'view', [$best]),
            'citeJson' => json_encode($cite, JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT),
            'journalCover' => null,
        ];
    }

    // ───────────────────────────── Portal (barcha jurnallar) ─────────────────────────────

    protected function contextCover($request, $ctx): ?string
    {
        $thumb = $ctx->getLocalizedData('journalThumbnail');
        if (is_array($thumb) && !empty($thumb['uploadName'])) {
            return $request->getBaseUrl() . '/public/journals/' . $ctx->getId() . '/' . rawurlencode($thumb['uploadName']);
        }
        $latest = $this->sortedIssues($ctx->getId(), 1);
        return $latest ? $latest[0]->getLocalizedCoverImageUrl() : null;
    }

    protected function contextVariant(int $contextId): string
    {
        return $this->getSetting($contextId, 'variant') === 'arch' ? 'arch' : 'finance';
    }

    protected function portalData($request, string $lang): array
    {
        $q = trim((string) ($_GET['q'] ?? ''));
        $all = Application::getContextDAO()->getAll(true)->toArray();
        $journals = [];
        $titles = [];
        $totalIssues = 0;
        $totalArticles = 0;
        foreach ($all as $ctx) {
            $cid = $ctx->getId();
            $issueCount = Repo::issue()->getCollector()->filterByContextIds([$cid])->filterByPublished(true)->getCount();
            $articleCount = $this->publishedCount($cid);
            $totalIssues += $issueCount;
            $totalArticles += $articleCount;
            $titles[$cid] = $ctx->getLocalizedName();
            $desc = $this->plainText($ctx->getLocalizedData('description'));
            $areas = (string) $this->getSetting($cid, 'researchAreas');
            $issn = $ctx->getData('printIssn') ?: $ctx->getData('onlineIssn');
            if ($q !== '') {
                $hay = mb_strtolower(implode(' ', [$ctx->getLocalizedName(), $ctx->getData('acronym', null) ? implode(' ', (array) $ctx->getData('acronym')) : '', $issn, $desc, $areas]));
                if (!str_contains($hay, mb_strtolower($q))) {
                    continue;
                }
            }
            $freq = (string) $this->getSetting($cid, 'frequency');
            $journals[] = [
                'title' => $ctx->getLocalizedName(),
                'url' => $request->url($ctx->getPath(), 'index'),
                'cover' => $this->contextCover($request, $ctx),
                'description' => $this->truncateWords($desc, 60),
                'issn' => $issn,
                'frequency' => $freq !== '' ? TiftStrings::frequency($lang, $freq) : null,
                'countsText' => TiftStrings::portalCounts($lang, $articleCount, $issueCount),
            ];
        }

        $latest = [];
        if ($q === '' && $all) {
            try {
                $subs = Repo::submission()->getCollector()
                    ->filterByContextIds(array_keys($titles))
                    ->filterByStatus([Submission::STATUS_PUBLISHED])
                    ->orderBy(\PKP\submission\Collector::ORDERBY_DATE_PUBLISHED, \PKP\submission\Collector::ORDER_DIR_DESC)
                    ->limit(6)
                    ->getMany();
                $paths = [];
                foreach ($all as $ctx) {
                    $paths[$ctx->getId()] = $ctx->getPath();
                }
                foreach ($subs as $sub) {
                    $pub = $sub->getCurrentPublication();
                    $cid = $sub->getData('contextId');
                    $date = $pub->getData('datePublished');
                    $latest[] = [
                        'journal' => $titles[$cid] ?? '',
                        'theme' => $this->contextVariant($cid),
                        'date' => $date ? date('d.m.Y', strtotime($date)) : '',
                        'title' => $this->plainText($pub->getLocalizedFullTitle(null, 'html')),
                        'authors' => implode(', ', $this->authorNames($pub)),
                        'url' => $request->url($paths[$cid] ?? null, 'article', 'view', [$sub->getBestId()]),
                    ];
                }
            } catch (\Throwable $e) {
                error_log('TIFT theme (portal): ' . $e->getMessage());
            }
        }

        $n = count($journals);
        return [
            'q' => $q,
            'journals' => $journals,
            'chips' => array_slice($journals, 0, 4),
            'gridClass' => $n === 1 ? 'max-w-3xl' : ($n === 2 ? 'md:grid-cols-2' : ($n === 4 ? 'md:grid-cols-2 xl:grid-cols-4' : 'md:grid-cols-2 lg:grid-cols-3')),
            'latest' => $latest,
            'stats' => ['journals' => count($all), 'issues' => $totalIssues, 'articles' => $totalArticles],
            'searchUrl' => $request->url('index', 'index'),
        ];
    }

    // ───────────────────────────── Tarjima zaxirasi ─────────────────────────────

    /**
     * OJS'da uz_Latn tarjimalari deyarli yo'q, shuning uchun interfeysda "##user.login##"
     * kabi kalitlar chiqadi. Topilmagan kalit uchun: avval OJS'ning o'zbekcha (kirill, "uz")
     * tarjimasi lotinga o'girib olinadi, u ham bo'lmasa inglizcha matn ko'rsatiladi.
     */
    public function translateFallback($hookName, $args)
    {
        $value = &$args[0];
        [, $key, $params, $number, $locale] = $args;
        if ($value !== null || $locale === 'en') {
            return false;
        }
        static $busy = false;
        if ($busy) {
            return false;
        }
        $busy = true;
        try {
            if ($locale === 'uz_Latn') {
                $uz = Locale::getBundle('uz');
                $v = $number === null ? $uz->translateSingular($key, $params) : $uz->translatePlural($key, $number, $params);
                if ($v !== null && $v !== '') {
                    $value = TiftStrings::cyrToLat($v);
                    return true;
                }
            }
            // Inglizcha to'plam keshi plaginlar (masalan Default mavzu) yuklanmasidan oldin
            // tuzilgan bo'lishi mumkin; topilmasa, yangidan (keshsiz) tuzilgan to'plamdan qidiramiz.
            static $freshEn = null;
            foreach ([Locale::getBundle('en'), $freshEn ??= Locale::getBundle('en', false)] as $en) {
                $v = $number === null ? $en->translateSingular($key, $params) : $en->translatePlural($key, $number, $params);
                if ($v !== null) {
                    $value = $v;
                    return true;
                }
            }
        } catch (\Throwable $e) {
            error_log('TIFT theme (translate): ' . $e->getMessage());
        } finally {
            $busy = false;
        }
        return false;
    }
}
