<?php
/**
 * Eski saytdagi tahririyat a'zolarini OJS 3.5 ga import qiladi.
 *
 *   php ojs/server/import_board.php /home/devuser/ojs_board/board.json [/home/devuser/apps/ojs]
 *
 * board.json — `python manage.py export_board` natijasi.
 * Qayta ishga tushirish xavfsiz: mavjud a'zolar yangilanadi, ikkinchi marta qo'shilmaydi.
 *
 * Nima qiladi (har bir jurnal uchun):
 *   - "Bosh muharrir", "Mas'ul kotib", "Tahririyat hay'ati a'zosi" va h.k. rollarini yaratadi
 *     (Reader huquqi bilan — panelga hech qanday ruxsat bermaydi, faqat saytda ko'rinadi);
 *   - har bir a'zo uchun OJS foydalanuvchisi yaratadi (ism, ish joyi, ma'lumot, rasm);
 *     emaili bo'lmaganlar "boardNN@noreply.tift.uz" bilan, o'chirilgan (disabled) holda — ular tizimga kira olmaydi;
 *   - a'zoni rolga "masthead'da ko'rsatish" belgisi bilan biriktiradi.
 * OJS yadro fayllariga tegmaydi.
 */

if (PHP_SAPI !== 'cli') {
    exit("Faqat CLI\n");
}
$jsonPath = $argv[1] ?? null;
$ojsDir = rtrim($argv[2] ?? '/home/devuser/apps/ojs', '/');
if (!$jsonPath || !is_file($jsonPath)) {
    exit("Foydalanish: php import_board.php <board.json> [ojs-papka]\n");
}
$jsonPath = realpath($jsonPath);
$board = json_decode(file_get_contents($jsonPath), true);
if (!is_array($board)) {
    exit("board.json o'qilmadi\n");
}

require $ojsDir . '/tools/bootstrap.php';

use APP\core\Application;
use APP\facades\Repo;
use Illuminate\Support\Facades\DB;
use PKP\core\Core;
use APP\file\PublicFileManager;
use PKP\security\Role;
use PKP\security\Validation;
use PKP\userGroup\UserGroup;
use PKP\userGroup\relationships\UserUserGroup;

class TiftBoardImport extends \PKP\cliTool\CommandLineTool
{
    public const LOCALES = ['uz' => 'uz_Latn', 'ru' => 'ru', 'en' => 'en'];

    /** Lavozim => [birlik, ko'plik] har tilda. Tartib = saytdagi tartib. */
    public const POSITIONS = [
        'editor_in_chief' => [
            'uz_Latn' => ['Bosh muharrir', 'Bosh muharrir'],
            'ru' => ['Главный редактор', 'Главный редактор'],
            'en' => ['Editor-in-Chief', 'Editor-in-Chief'],
        ],
        'deputy_editor' => [
            'uz_Latn' => ["Bosh muharrir o'rinbosari", "Bosh muharrir o'rinbosarlari"],
            'ru' => ['Заместитель главного редактора', 'Заместители главного редактора'],
            'en' => ['Deputy Editor-in-Chief', 'Deputy Editors-in-Chief'],
        ],
        'secretary' => [
            'uz_Latn' => ["Mas'ul kotib", "Mas'ul kotiblar"],
            'ru' => ['Ответственный секретарь', 'Ответственные секретари'],
            'en' => ['Executive Secretary', 'Executive Secretaries'],
        ],
        'editor' => [
            'uz_Latn' => ['Muharrir', 'Muharrirlar'],
            'ru' => ['Редактор', 'Редакторы'],
            'en' => ['Editor', 'Editors'],
        ],
        'member' => [
            'uz_Latn' => ["Tahririyat hay'ati a'zosi", "Tahririyat hay'ati a'zolari"],
            'ru' => ['Член редакционной коллегии', 'Члены редакционной коллегии'],
            'en' => ['Editorial Board Member', 'Editorial Board'],
        ],
        'reviewer' => [
            'uz_Latn' => ['Taqrizchi', 'Taqrizchilar'],
            'ru' => ['Рецензент', 'Рецензенты'],
            'en' => ['Reviewer', 'Reviewers'],
        ],
    ];

    public function run(array $board, string $baseDir): void
    {
        foreach ($board as $path => $members) {
            $context = Application::getContextDAO()->getByPath($path);
            if (!$context) {
                echo "!! '{$path}' yo'lli jurnal topilmadi — o'tkazib yuborildi\n";
                continue;
            }
            $cid = (int) $context->getId();
            $groups = $this->ensureGroups($cid);
            $this->saveGroupOrder($context, $groups);

            $n = 0;
            foreach ($members as $m) {
                $pos = isset(self::POSITIONS[$m['position']]) ? $m['position'] : 'member';
                $userId = $this->upsertUser($m, $baseDir);
                $groupId = $groups[$pos];
                $exists = UserUserGroup::withUserId($userId)->withUserGroupIds([$groupId])->withActive()->first();
                if ($exists) {
                    if (!$exists->masthead) {
                        Repo::userGroup()->setUserUserGroupMasthead($exists, true);
                    }
                } else {
                    Repo::userGroup()->assignUserToGroup($userId, $groupId, null, null, true);
                }
                $n++;
            }
            \PKP\userGroup\Repository::forgetEditorialCache($cid);
            echo "{$path}: {$n} a'zo joylandi\n";
        }
    }

    /** @return array<string,int> lavozim => user_group_id */
    protected function ensureGroups(int $contextId): array
    {
        $ids = [];
        foreach (self::POSITIONS as $key => $names) {
            $found = null;
            foreach (UserGroup::withContextIds([$contextId])->withRoleIds([Role::ROLE_ID_READER])->get() as $g) {
                $gn = $g->name;
                $en = is_array($gn) ? ($gn['en'] ?? null) : null;
                if ($en === $names['en'][0]) {
                    $found = $g;
                    break;
                }
            }
            if (!$found) {
                $found = new UserGroup([
                    'roleId' => Role::ROLE_ID_READER,
                    'contextId' => $contextId,
                    'isDefault' => false,
                    'showTitle' => true,
                    'permitSelfRegistration' => false,
                    'permitMetadataEdit' => false,
                    'permitSettings' => false,
                    'masthead' => true,
                    'name' => array_map(fn ($v) => $v[0], $names),
                    'namePlural' => array_map(fn ($v) => $v[1], $names),
                    'abbrev' => array_map(fn ($v) => mb_substr($v[0], 0, 3), $names),
                ]);
                $found->save();
                echo "  + rol yaratildi: {$names['uz_Latn'][0]}\n";
            } elseif (!$found->masthead) {
                $found->masthead = true;
                $found->save();
            }
            // Eloquent konstruktori ko'p tilli sozlamalarni saqlamaydi — to'g'ridan-to'g'ri yozamiz
            foreach ($names as $locale => [$one, $many]) {
                foreach (['name' => $one, 'namePlural' => $many, 'abbrev' => mb_substr($one, 0, 3)] as $setting => $value) {
                    DB::table('user_group_settings')->updateOrInsert(
                        ['user_group_id' => (int) $found->id, 'locale' => $locale, 'setting_name' => $setting],
                        ['setting_value' => $value]
                    );
                }
            }
            $ids[$key] = (int) $found->id;
        }
        return $ids;
    }

    /** Masthead'da rollar tartibi: avval bizning rollar, keyin qolganlari */
    protected function saveGroupOrder($context, array $groups): void
    {
        $current = array_map('intval', (array) $context->getData('mastheadUserGroupIds'));
        $live = DB::table('user_groups')->where('context_id', $context->getId())->pluck('user_group_id')->map(fn ($i) => (int) $i)->all();
        $current = array_values(array_intersect($current, $live));
        $order = array_values(array_unique(array_merge(array_values($groups), $current)));
        DB::table('journal_settings')->updateOrInsert(
            ['journal_id' => $context->getId(), 'locale' => '', 'setting_name' => 'mastheadUserGroupIds'],
            ['setting_value' => json_encode($order)]
        );
        // Tahririyat sahifasi yoqilgan bo'lsin
        if ($context->getData('enableEnrollmentMasthead') === false) {
            DB::table('journal_settings')->updateOrInsert(
                ['journal_id' => $context->getId(), 'locale' => '', 'setting_name' => 'enableEnrollmentMasthead'],
                ['setting_value' => '1']
            );
        }
    }

    protected function loc(array $vals): array
    {
        $out = [];
        foreach ($vals as $lang => $v) {
            if (isset(self::LOCALES[$lang]) && trim((string) $v) !== '') {
                $out[self::LOCALES[$lang]] = trim($v);
            }
        }
        return $out;
    }

    protected function upsertUser(array $m, string $baseDir): int
    {
        $username = 'board' . (int) $m['id'];
        $realEmail = filter_var(trim($m['email'] ?? ''), FILTER_VALIDATE_EMAIL) ?: null;

        $user = Repo::user()->getByUsername($username, true);
        if (!$user && $realEmail) {
            $user = Repo::user()->getByEmail($realEmail, true);
        }
        $isNew = !$user;
        if ($isNew) {
            $user = Repo::user()->newDataObject();
            $user->setUsername($username);
            $user->setEmail($realEmail ?: "{$username}@noreply.tift.uz");
            $user->setPassword(Validation::encryptCredentials($username, Validation::generatePassword(24)));
            $user->setMustChangePassword(true);
            $user->setDateRegistered(Core::getCurrentDate());
            $user->setDisabled($realEmail === null);
            if ($realEmail === null) {
                $user->setDisabledReason("Tahririyat a'zosi (faqat saytda ko'rsatish uchun)");
            }
        }

        // Ism: eski saytda "Familiya Ism Otasining ismi" ko'rinishida — shundayligicha ko'rsatamiz
        $full = $this->loc($m['full_name'] ?? []);
        if (!$full) {
            $full = ['uz_Latn' => $username];
        }
        $given = $family = [];
        foreach ($full as $loc => $name) {
            $parts = preg_split('/\s+/u', $name, 2);
            $family[$loc] = $parts[0];
            $given[$loc] = $parts[1] ?? $parts[0];
        }
        $user->setData('givenName', $given);
        $user->setData('familyName', $family);
        $user->setData('preferredPublicName', $full);

        $aff = $this->loc($m['workplace'] ?? []) ?: $this->loc($m['institution'] ?? []);
        $user->setData('affiliation', $aff ?: null);

        $bio = [];
        foreach ($this->loc($m['bio'] ?? []) as $loc => $text) {
            $bio[$loc] = '<p>' . htmlspecialchars($text, ENT_QUOTES, 'UTF-8') . '</p>';
        }
        $user->setData('biography', $bio ?: null);
        $user->setData('locales', array_keys($full));

        if ($isNew) {
            $userId = Repo::user()->add($user);
            $user = Repo::user()->get($userId, true);
        } else {
            Repo::user()->edit($user);
            $userId = (int) $user->getId();
        }

        // Rasm
        if (!empty($m['photo'])) {
            $src = $m['photo'][0] === '/' ? $m['photo'] : $baseDir . '/' . $m['photo'];
            if (is_file($src)) {
                $this->setPhoto($user, $src);
            }
        }

        // Saytdagi tartib va ilmiy daraja/unvon (mavzu shular bo'yicha ko'rsatadi)
        $this->setExtra($userId, 'tiftBoardOrder', '', (string) (int) ($m['order'] ?? 0));
        $degrees = $this->loc($m['academic_degree'] ?? []);
        $titles = $this->loc($m['academic_title'] ?? []);
        foreach (array_unique(array_merge(array_keys($degrees), array_keys($titles))) as $loc) {
            $line = implode(', ', array_filter([$degrees[$loc] ?? '', $titles[$loc] ?? '']));
            $this->setExtra($userId, 'tiftDegree', $loc, $line);
        }
        if (!empty($m['show_email']) && $realEmail) {
            $this->setExtra($userId, 'tiftShowEmail', '', '1');
        }
        return $userId;
    }

    protected function setExtra(int $userId, string $name, string $locale, string $value): void
    {
        DB::table('user_settings')->updateOrInsert(
            ['user_id' => $userId, 'locale' => $locale, 'setting_name' => $name],
            ['setting_value' => $value]
        );
    }

    protected function setPhoto($user, string $src): void
    {
        $info = @getimagesize($src);
        if (!$info) {
            return;
        }
        $ext = match ($info[2]) {
            IMAGETYPE_PNG => '.png',
            IMAGETYPE_WEBP => '.webp',
            default => '.jpg',
        };
        $fm = new PublicFileManager();
        $dir = $fm->getSiteFilesPath();
        $uploadName = 'profileImage-' . (int) $user->getId() . $ext;
        $dest = $dir . '/' . $uploadName;
        [$w, $h] = $info;

        // 300x400 dan kattasini kichraytiramiz (GD bo'lsa)
        $scale = min(1, 300 / max(1, $w), 400 / max(1, $h));
        if ($scale < 1 && function_exists('imagecreatefromstring')) {
            $img = imagecreatefromstring(file_get_contents($src));
            if ($img) {
                $nw = (int) round($w * $scale);
                $nh = (int) round($h * $scale);
                $dst = imagecreatetruecolor($nw, $nh);
                imagealphablending($dst, false);
                imagesavealpha($dst, true);
                imagecopyresampled($dst, $img, 0, 0, 0, 0, $nw, $nh, $w, $h);
                $ok = match ($ext) {
                    '.png' => imagepng($dst, $dest),
                    '.webp' => imagewebp($dst, $dest, 85),
                    default => imagejpeg($dst, $dest, 85),
                };
                if ($ok) {
                    [$w, $h] = [$nw, $nh];
                }
            }
        }
        if (!is_file($dest) || $scale >= 1 || !function_exists('imagecreatefromstring')) {
            copy($src, $dest);
            [$w, $h] = $info;
        }
        $user->setData('profileImage', [
            'name' => basename($src),
            'uploadName' => $uploadName,
            'width' => $w,
            'height' => $h,
            'dateUploaded' => Core::getCurrentDate(),
            'altText' => [],
        ]);
        Repo::user()->edit($user, ['profileImage']);
    }
}

$tool = new TiftBoardImport([$argv[0]]);
$tool->run($board, dirname($jsonPath));
echo "Tayyor.\n";
