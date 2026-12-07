{**
 * TIFT mavzusi: portal bosh sahifasi (journal.tift.uz dagi portal_home.html).
 *}
{assign var=L value=$tiftLang|default:'uz'}{assign var=P value=$tiftPortal}
<!DOCTYPE html>
<html lang="{$L}" class="scroll-smooth">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{if $L == 'ru'}Научные журналы TIFT — портал изданий{elseif $L == 'en'}TIFT Scientific Journals — publishing portal{else}TIFT ilmiy jurnallari — nashrlar portali{/if}</title>
    <meta name="description" content="{if $L == 'ru'}Научные журналы Ташкентского международного университета финансового управления и технологий: статьи, архив выпусков и подача рукописей.{elseif $L == 'en'}Scientific journals of Tashkent International University of Financial Management and Technologies: articles, issue archive and online submission.{else}Toshkent xalqaro moliyaviy boshqaruv va texnologiyalar universiteti ilmiy jurnallari: maqolalar, sonlar arxivi va maqola yuborish.{/if}">
    <meta property="og:title" content="{if $L == 'ru'}Научные журналы TIFT{elseif $L == 'en'}TIFT Scientific Journals{else}TIFT ilmiy jurnallari{/if}">
    <meta property="og:type" content="website">
        <link rel="icon" type="image/png" href="{$tiftAssets}/images/tift.png?v=3">

    {load_header context="frontend"}
    {load_stylesheet context="frontend"}
    <script src="{$tiftAssets}/js/tailwind.min.js"></script>
    {literal}
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    colors: {
                        navy: { 800: '#14253d', 900: '#0B1727', 950: '#060d17' },
                        brand: { DEFAULT: '#1B5B9E', dark: '#0e2a47', light: '#e8f0fa' },
                    },
                    fontFamily: { sans: ['Inter', 'system-ui', 'sans-serif'] },
                }
            }
        }
    </script>
    <style>
        .jc-blueprint { background-image: linear-gradient(rgba(28,27,25,.06) 1px, transparent 1px), linear-gradient(90deg, rgba(28,27,25,.06) 1px, transparent 1px); background-size: 22px 22px; }
        .jc-glow { background-image: radial-gradient(circle at 15% 0%, rgba(16,185,129,.22), transparent 45%), radial-gradient(circle at 95% 40%, rgba(34,211,238,.14), transparent 40%), linear-gradient(rgba(148,163,184,.07) 1px, transparent 1px), linear-gradient(90deg, rgba(148,163,184,.07) 1px, transparent 1px); background-size: auto, auto, 32px 32px, 32px 32px; }
        .mono { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-variant-numeric: tabular-nums; }
        .serif { font-family: 'Playfair Display', Georgia, serif; }
        /* ── Cover Reveal ── */
        #site-header { transition: background-color .35s ease, box-shadow .35s ease, color .35s ease, backdrop-filter .35s ease; }
        #site-header .hdr-link { color: rgba(255,255,255,.82); }
        #site-header .hdr-link:hover { color: #fff; background: rgba(255,255,255,.12); }
        #site-header .hdr-active { background: rgba(255,255,255,.16); color: #fff; }
        #site-header .hdr-brand-sub { color: rgba(255,255,255,.7); }
        #site-header .hdr-pill { background: rgba(255,255,255,.12); color: #fff; }
        #site-header .hdr-pill a.is-on { background: #fff; color: #0B1727; }
        #site-header .hdr-btn { border-color: rgba(255,255,255,.5); color: #fff; }
        #site-header.is-solid { background: rgba(255,255,255,.92); box-shadow: 0 1px 0 rgba(15,23,42,.08), 0 8px 24px -12px rgba(15,23,42,.18); -webkit-backdrop-filter: blur(12px); backdrop-filter: blur(12px); color: #0B1727; }
        #site-header.is-solid .hdr-link { color: #475569; }
        #site-header.is-solid .hdr-link:hover { color: #0B1727; background: #f1f5f9; }
        #site-header.is-solid .hdr-active { background: #0B1727; color: #fff; }
        #site-header.is-solid .hdr-brand-sub { color: #64748b; }
        #site-header.is-solid .hdr-pill { background: #f1f5f9; color: #64748b; }
        #site-header.is-solid .hdr-pill a.is-on { background: #fff; color: #1B5B9E; box-shadow: 0 1px 2px rgba(0,0,0,.08); }
        #site-header.is-solid .hdr-btn { border-color: #cbd5e1; color: #0B1727; }
        .hero-img { -webkit-mask-image: linear-gradient(to bottom, transparent 0%, #000 42%); mask-image: linear-gradient(to bottom, transparent 0%, #000 42%); }
        @keyframes cue { 0%,100% { transform: translateY(0); opacity: .9 } 50% { transform: translateY(6px); opacity: .55 } }
        .scroll-cue-icon { animation: cue 1.8s ease-in-out infinite; }
        .reveal { opacity: 0; transform: translateY(28px) scale(.985); transition: opacity .7s cubic-bezier(.2,.7,.2,1), transform .7s cubic-bezier(.2,.7,.2,1); }
        .reveal.is-visible { opacity: 1; transform: none; }
        @media (prefers-reduced-motion: reduce) {
            .scroll-cue-icon { animation: none; }
            .reveal { opacity: 1; transform: none; transition: none; }
        }
        .grid-bg { background-image: linear-gradient(rgba(27,91,158,.07) 1px, transparent 1px), linear-gradient(90deg, rgba(27,91,158,.07) 1px, transparent 1px); background-size: 32px 32px; }
        html { font-size: 16px; } body { margin: 0; font-size: 1rem; line-height: 1.5; } a { color: inherit; text-decoration: inherit; }
    </style>
    {/literal}
</head>
<body class="bg-white text-slate-800 antialiased font-sans">

    <!-- ═══ HEADER: hero ustida shaffof, pastga tushganda oq ═══ -->
    <header id="site-header" class="fixed inset-x-0 top-0 z-50 text-white">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-20 flex items-center justify-between gap-4">
            <a href="{$P.searchUrl}" class="flex items-center gap-3 min-w-0">
                <img src="{$tiftAssets}/images/tift.png" alt="TIFT" class="h-11 w-11 rounded-xl bg-white p-1.5 shadow-sm shrink-0">
                <span class="leading-tight min-w-0">
                    <span class="block text-lg font-extrabold tracking-tight">TIFT</span>
                    <span class="hdr-brand-sub block text-xs truncate max-w-[11rem]">{if $L == 'ru'}Научные журналы{elseif $L == 'en'}Scientific journals{else}Ilmiy jurnallar{/if}</span>
                </span>
            </a>

            <nav class="hidden lg:flex items-center gap-1 text-[0.95rem] font-medium" aria-label="Menu">
                <a href="{$P.searchUrl}" class="hdr-active px-4 py-2 rounded-full transition">{$t.home}</a>
                <a href="#journals-section" class="hdr-link px-4 py-2 rounded-full transition">{$t.journals}</a>
                <a href="#authors-section" class="hdr-link px-4 py-2 rounded-full transition">{$t.forAuthors2}</a>
                <a href="#about-section" class="hdr-link px-4 py-2 rounded-full transition">{$t.about}</a>
                <a href="#contact-section" class="hdr-link px-4 py-2 rounded-full transition">{$t.contact}</a>
            </nav>

            <div class="flex items-center gap-2">
                <div class="hdr-pill hidden sm:flex items-center rounded-full p-1 text-xs font-semibold transition" role="group" aria-label="Language">
                    <a href="{$tiftLangs.uz|escape}" class="px-2.5 py-1.5 rounded-full transition {if $L == 'uz'}is-on{/if}">UZ</a>
                    <a href="{$tiftLangs.ru|escape}" class="px-2.5 py-1.5 rounded-full transition {if $L == 'ru'}is-on{/if}">RU</a>
                    <a href="{$tiftLangs.en|escape}" class="px-2.5 py-1.5 rounded-full transition {if $L == 'en'}is-on{/if}">EN</a>
                </div>
                <a href="#journals-section" class="hidden sm:inline-flex items-center gap-2 rounded-full bg-brand hover:bg-brand-dark text-white px-4 py-2.5 text-sm font-semibold shadow-lg shadow-blue-900/30 transition whitespace-nowrap">
                    <i class="fas fa-paper-plane text-xs" aria-hidden="true"></i>{$t.submit}
                </a>
                <button id="mobile-menu-btn" class="hdr-btn lg:hidden inline-flex h-11 w-11 items-center justify-center rounded-full border transition" aria-label="Menu" aria-expanded="false" aria-controls="mobile-menu">
                    <i class="fas fa-bars"></i>
                </button>
            </div>
        </div>
        <div id="mobile-menu" class="hidden lg:hidden mx-4 mb-3 rounded-2xl bg-white text-slate-700 shadow-xl ring-1 ring-slate-200 p-3 space-y-1 text-[0.95rem] font-medium">
            <a href="{$P.searchUrl}" class="block px-3 py-2.5 rounded-xl bg-navy-900 text-white">{$t.home}</a>
            <a href="#journals-section" class="block px-3 py-2.5 rounded-xl hover:bg-slate-100">{$t.journals}</a>
            <a href="#authors-section" class="block px-3 py-2.5 rounded-xl hover:bg-slate-100">{$t.forAuthors2}</a>
            <a href="#about-section" class="block px-3 py-2.5 rounded-xl hover:bg-slate-100">{$t.about}</a>
            <a href="#contact-section" class="block px-3 py-2.5 rounded-xl hover:bg-slate-100">{$t.contact}</a>
            <div class="flex items-center justify-between gap-2 pt-2 mt-1 border-t border-slate-100">
                <div class="flex items-center gap-1 text-xs font-semibold">
                    <a href="{$tiftLangs.uz|escape}" class="px-2.5 py-1.5 rounded-full {if $L == 'uz'}bg-navy-900 text-white{else}bg-slate-100{/if}">UZ</a>
                    <a href="{$tiftLangs.ru|escape}" class="px-2.5 py-1.5 rounded-full {if $L == 'ru'}bg-navy-900 text-white{else}bg-slate-100{/if}">RU</a>
                    <a href="{$tiftLangs.en|escape}" class="px-2.5 py-1.5 rounded-full {if $L == 'en'}bg-navy-900 text-white{else}bg-slate-100{/if}">EN</a>
                </div>
                <a href="#journals-section" class="inline-flex items-center gap-2 px-3 py-2 rounded-xl bg-brand text-white text-sm font-semibold"><i class="fas fa-paper-plane text-xs"></i>{$t.submit}</a>
            </div>
        </div>
    </header>

    <!-- ═══ HERO COVER (100vh, sticky: katalog uning ustiga chiqadi) ═══ -->
    <section id="hero" class="sticky top-0 z-0 min-h-[100svh] overflow-hidden bg-[#071426] text-white" aria-label="{$t.tiftJ}">
        <div id="hero-bg" class="absolute inset-0 will-change-transform" aria-hidden="true">
            <div class="absolute inset-0 bg-gradient-to-b from-[#071426] via-[#0d2547] to-[#14366a]"></div>
            <div class="absolute -top-40 right-[-10%] h-[38rem] w-[38rem] rounded-full bg-sky-400/20 blur-3xl"></div>
            <div class="absolute bottom-[-20%] left-[-10%] h-[30rem] w-[30rem] rounded-full bg-blue-500/20 blur-3xl"></div>
            <img src="{$tiftAssets}/images/hero_tift_building.jpg" alt="" class="hero-img absolute bottom-0 right-0 w-full lg:w-[82%] h-[48%] sm:h-[58%] object-cover object-[75%_bottom] opacity-70 mix-blend-luminosity">
            <div class="absolute inset-0 bg-gradient-to-r from-[#071426] via-[#071426]/75 to-transparent"></div>
            <div class="absolute inset-x-0 bottom-0 h-40 bg-gradient-to-t from-[#071426]/80 to-transparent"></div>
        </div>

        <div id="hero-content" class="relative min-h-[100svh] max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 flex flex-col justify-center pt-28 pb-28 will-change-transform">
            <h1 class="font-extrabold tracking-tight leading-[1.05] lg:whitespace-nowrap" style="font-size:clamp(2.3rem,4.6vw,4.1rem);">
                {if $L == 'ru'}Научные журналы <span class="text-sky-300">TIFT</span>{elseif $L == 'en'}<span class="text-sky-300">TIFT</span> Scientific Journals{else}<span class="text-sky-300">TIFT</span> ilmiy jurnallari{/if}
            </h1>
            <p class="mt-5 max-w-xl min-h-[3.25em] text-base sm:text-lg text-slate-200/90 leading-relaxed">
                {if $L == 'ru'}Платформа для науки, инноваций и международного научного сотрудничества.{elseif $L == 'en'}A platform for science, innovation and international academic collaboration.{else}Ilm-fan, innovatsiya va xalqaro ilmiy hamkorlik platformasi.{/if}
            </p>

            <form method="get" action="{$P.searchUrl}#journals-section" class="mt-8 max-w-xl" role="search">
                <div class="flex items-center gap-2 rounded-2xl bg-white p-1.5 shadow-2xl shadow-black/30 focus-within:ring-4 focus-within:ring-sky-300/40 transition">
                    <i class="fas fa-search text-slate-400 ml-3" aria-hidden="true"></i>
                    <label for="hero-q" class="sr-only">{$t.search}</label>
                    <input id="hero-q" type="text" name="q" value="{$P.q|escape}"
                           placeholder="{if $L == 'ru'}Название журнала, ISSN или направление{elseif $L == 'en'}Journal title, ISSN or research area{else}Jurnal nomi, ISSN yoki yo'nalish{/if}"
                           class="w-full min-w-0 bg-transparent px-2 py-2.5 text-sm sm:text-base text-slate-800 placeholder-slate-400 focus:outline-none">
                    <button type="submit" class="shrink-0 rounded-xl bg-brand hover:bg-brand-dark text-white text-sm font-semibold px-5 py-3 transition">
                        {if $L == 'ru'}Найти{elseif $L == 'en'}Search{else}Qidirish{/if}
                    </button>
                </div>
            </form>

            {if $P.chips}
            <div class="mt-5 flex flex-wrap gap-2">
                {foreach from=$P.chips item=journal}
                <a href="{$journal.url}" class="inline-flex items-center gap-2 whitespace-nowrap rounded-full bg-white/10 hover:bg-white/20 ring-1 ring-white/15 px-3.5 py-1.5 text-xs sm:text-sm text-white/90 transition">
                    <i class="far fa-bookmark text-[0.7rem] text-sky-300" aria-hidden="true"></i>{$journal.title|escape}
                </a>
                {/foreach}
            </div>
            {/if}

            <dl class="mt-10 hidden sm:grid grid-cols-3 max-w-md divide-x divide-white/15">
                <div class="pr-5"><dt class="text-xs text-slate-300">{if $L == 'ru'}Журналов{elseif $L == 'en'}Journals{else}Jurnallar{/if}</dt><dd class="text-3xl font-extrabold">{$P.stats.journals}</dd></div>
                <div class="px-5"><dt class="text-xs text-slate-300">{if $L == 'ru'}Выпусков{elseif $L == 'en'}Issues{else}Sonlar{/if}</dt><dd class="text-3xl font-extrabold">{$P.stats.issues}</dd></div>
                <div class="pl-5"><dt class="text-xs text-slate-300">{if $L == 'ru'}Статей{elseif $L == 'en'}Articles{else}Maqolalar{/if}</dt><dd class="text-3xl font-extrabold">{$P.stats.articles}</dd></div>
            </dl>
        </div>

        <a href="#journals-section" id="scroll-cue" class="absolute bottom-6 left-1/2 -translate-x-1/2 flex flex-col items-center gap-2 text-xs font-medium text-white/75 hover:text-white transition">
            <span class="scroll-cue-icon inline-flex h-10 w-10 items-center justify-center rounded-full ring-1 ring-white/40 bg-white/5 backdrop-blur"><i class="fas fa-chevron-down"></i></span>
            {if $L == 'ru'}Прокрутите вниз{elseif $L == 'en'}Scroll down{else}Pastga siljiting{/if}
        </a>
    </section>

    <!-- ═══ KATALOG: hero ustidan pastdan ochiladigan oq varaq ═══ -->
    <main id="catalog" class="relative z-10 bg-white rounded-t-[2rem] sm:rounded-t-[2.5rem] shadow-[0_-30px_60px_-30px_rgba(2,8,23,.55)]">

        <section id="journals-section" class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-12 sm:pt-16 pb-12 scroll-mt-20">
            <div class="flex flex-wrap items-end justify-between gap-4 mb-8 reveal">
                <div>
                    <p class="inline-flex items-center gap-2 rounded-full bg-brand-light text-brand text-xs font-semibold px-3 py-1">{if $L == 'ru'}Каталог журналов{elseif $L == 'en'}Journal catalog{else}Jurnal katalogi{/if}</p>
                    <h2 class="mt-3 text-3xl sm:text-4xl font-extrabold tracking-tight text-navy-900">{if $L == 'ru'}Научные журналы{elseif $L == 'en'}Scientific journals{else}Ilmiy jurnallar{/if}</h2>
                    <p class="mt-1.5 text-slate-500">{if $L == 'ru'}Знакомьтесь с научными изданиями университета TIFT{elseif $L == 'en'}Explore the scientific publications of TIFT University{else}TIFT universitetining ilmiy nashrlari bilan tanishing{/if}</p>
                </div>
                {if $P.q}
                <p class="text-sm text-slate-600">
                    {if $L == 'ru'}Результаты по запросу{elseif $L == 'en'}Results for{else}Qidiruv natijasi:{/if} «{$P.q|escape}» ·
                    <a href="{$P.searchUrl}#journals-section" class="text-brand font-medium hover:underline">{if $L == 'ru'}сбросить{elseif $L == 'en'}clear{else}tozalash{/if}</a>
                </p>
                {/if}
            </div>

            {if $P.journals}
            <div class="grid grid-cols-1 gap-6 {$P.gridClass}">
                {foreach from=$P.journals item=journal name=jl}
                <div class="reveal" style="transition-delay:{$smarty.foreach.jl.index*80}ms">
                <article class="group h-full flex gap-5 rounded-2xl bg-white ring-1 ring-slate-200 p-5 shadow-sm hover:shadow-xl hover:shadow-slate-300/50 hover:-translate-y-1 hover:ring-brand/30 transition duration-300">
                    <a href="{$journal.url}" class="w-28 sm:w-32 shrink-0" tabindex="-1" aria-hidden="true">
                        <div class="aspect-[3/4] overflow-hidden rounded-xl bg-slate-100 shadow-lg shadow-slate-900/15 ring-1 ring-black/5 group-hover:shadow-xl transition">
                            {if $journal.cover}
                                <img src="{$journal.cover|escape}" alt="" class="w-full h-full object-cover group-hover:scale-[1.04] transition duration-500" loading="lazy">
                            {else}
                                <div class="w-full h-full bg-gradient-to-br from-[#0d2547] to-brand p-3 text-white flex flex-col justify-between">
                                    <span class="text-[10px] font-black tracking-wider text-sky-200">TIFT</span>
                                    <p class="text-xs font-bold leading-tight break-words line-clamp-5">{$journal.title|escape}</p>
                                </div>
                            {/if}
                        </div>
                    </a>
                    <div class="min-w-0 flex-1 flex flex-col">
                        <h3 class="text-lg font-bold leading-snug text-navy-900" style="text-wrap:balance;">
                            <a href="{$journal.url}" class="hover:text-brand transition">{$journal.title|escape}</a>
                        </h3>
                        {if $journal.description}<p class="mt-2 text-sm text-slate-600 leading-relaxed line-clamp-3">{$journal.description|escape}</p>{/if}
                        <ul class="mt-3 space-y-1 text-xs text-slate-500">
                            {if $journal.issn}<li class="flex items-center gap-2"><i class="far fa-file-alt w-3 text-brand" aria-hidden="true"></i>ISSN {$journal.issn|escape}</li>{/if}
                            {if $journal.frequency}<li class="flex items-center gap-2"><i class="far fa-calendar w-3 text-brand" aria-hidden="true"></i>{$journal.frequency|escape}</li>{/if}
                            <li class="flex items-center gap-2"><i class="far fa-newspaper w-3 text-brand" aria-hidden="true"></i>{$journal.countsText|escape}</li>
                        </ul>
                        <a href="{$journal.url}" class="mt-auto pt-4 inline-flex">
                            <span class="inline-flex items-center gap-2 rounded-full bg-brand group-hover:bg-brand-dark text-white text-sm font-semibold px-4 py-2 transition">
                                {if $L == 'ru'}Открыть журнал{elseif $L == 'en'}View journal{else}Jurnalni ko'rish{/if}
                                <i class="fas fa-arrow-right text-xs group-hover:translate-x-0.5 transition-transform" aria-hidden="true"></i>
                            </span>
                        </a>
                    </div>
                </article>
                </div>
                {/foreach}
            </div>
            {else}
            <div class="rounded-3xl border border-dashed border-slate-300 bg-white p-12 text-center">
                <i class="far fa-folder-open text-4xl text-slate-300"></i>
                <h3 class="mt-3 font-semibold text-slate-700">{if $L == 'ru'}Журналы не найдены{elseif $L == 'en'}No journals found{else}Hozircha nashrga joylashtirilgan jurnallar mavjud emas{/if}</h3>
                <p class="mt-1 text-sm text-slate-500">{if $L == 'ru'}Попробуйте изменить запрос.{elseif $L == 'en'}Try a different search.{else}Boshqa so'z bilan qidirib ko'ring.{/if}</p>
            </div>
            {/if}
        </section>

        <!-- ═══ SO'NGGI MAQOLALAR (barcha jurnallardan) ═══ -->
        {if $P.latest}
        <section class="bg-white border-y border-slate-200/80">
            <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10">
                <div class="mb-6">
                    <h2 class="text-2xl sm:text-3xl font-extrabold tracking-tight text-navy-900">{if $L == 'ru'}Новые статьи{elseif $L == 'en'}Latest articles{else}So'nggi maqolalar{/if}</h2>
                    <p class="mt-1 text-slate-500">{if $L == 'ru'}Недавно опубликованные работы во всех журналах.{elseif $L == 'en'}Recently published work across all journals.{else}Barcha jurnallarda yaqinda chop etilgan ishlar.{/if}</p>
                </div>
                <ul class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-x-8 gap-y-2">
                    {foreach from=$P.latest item=a}
                    <li>
                        <a href="{$a.url}" class="group block h-full border-t-2 py-5 {if $a.theme == 'arch'}border-[#b5532f]{elseif $a.theme == 'finance'}border-emerald-500{else}border-brand{/if}">
                            <p class="text-xs font-semibold {if $a.theme == 'arch'}text-[#b5532f]{elseif $a.theme == 'finance'}text-emerald-700{else}text-brand{/if}">{$a.journal|escape}{if $a.date} · <span class="font-normal text-slate-500">{$a.date}</span>{/if}</p>
                            <h3 class="mt-2 font-semibold leading-snug text-navy-900 group-hover:underline decoration-1 underline-offset-4 line-clamp-3 {if $a.theme == 'arch'}serif text-lg{/if}">{$a.title|escape}</h3>
                            {if $a.authors}<p class="mt-2 text-sm text-slate-500 line-clamp-1">{$a.authors|escape}</p>{/if}
                        </a>
                    </li>
                    {/foreach}
                </ul>
            </div>
        </section>
        <div class="h-10" aria-hidden="true"></div>
        {/if}

        <!-- ═══ MUALLIFLAR UCHUN: 3 qadam ═══ -->
        <section id="authors-section" class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pb-10 scroll-mt-24">
            <div class="rounded-3xl bg-navy-900 text-white p-8 sm:p-10 relative overflow-hidden">
                <div class="absolute -right-20 -top-20 h-64 w-64 rounded-full bg-brand/40 blur-3xl" aria-hidden="true"></div>
                <div class="relative">
                    <h2 class="text-2xl sm:text-3xl font-extrabold tracking-tight">{$t.forAuthors2}</h2>
                    <p class="mt-2 text-slate-300">{if $L == 'ru'}Публикация статьи — в три простых шага.{elseif $L == 'en'}Publishing your paper takes three simple steps.{else}Maqolani chop etish — uchta oddiy qadam.{/if}</p>
                    <ol class="mt-8 grid grid-cols-1 sm:grid-cols-3 gap-4">
                        <li class="rounded-2xl bg-white/5 ring-1 ring-white/10 p-5">
                            <span class="inline-flex h-9 w-9 items-center justify-center rounded-full bg-brand font-bold">1</span>
                            <p class="mt-4 font-semibold">{if $L == 'ru'}Выберите журнал{elseif $L == 'en'}Choose a journal{else}Jurnalni tanlang{/if}</p>
                            <p class="mt-1 text-sm text-slate-400">{if $L == 'ru'}Найдите журнал по своему научному направлению.{elseif $L == 'en'}Find the journal that matches your field.{else}Ilmiy yo'nalishingizga mos jurnalni toping.{/if}</p>
                        </li>
                        <li class="rounded-2xl bg-white/5 ring-1 ring-white/10 p-5">
                            <span class="inline-flex h-9 w-9 items-center justify-center rounded-full bg-brand font-bold">2</span>
                            <p class="mt-4 font-semibold">{if $L == 'ru'}Изучите требования{elseif $L == 'en'}Read the guidelines{else}Talablar bilan tanishing{/if}</p>
                            <p class="mt-1 text-sm text-slate-400">{if $L == 'ru'}Требования и шаблон есть на странице журнала.{elseif $L == 'en'}Guidelines and template are on the journal page.{else}Talablar va andoza jurnal sahifasida.{/if}</p>
                        </li>
                        <li class="rounded-2xl bg-white/5 ring-1 ring-white/10 p-5">
                            <span class="inline-flex h-9 w-9 items-center justify-center rounded-full bg-brand font-bold">3</span>
                            <p class="mt-4 font-semibold">{if $L == 'ru'}Отправьте статью{elseif $L == 'en'}Submit your paper{else}Maqolani yuboring{/if}</p>
                            <p class="mt-1 text-sm text-slate-400">{if $L == 'ru'}После рецензирования статья выходит в ближайшем выпуске.{elseif $L == 'en'}After peer review it appears in the next issue.{else}Taqrizdan so'ng maqola navbatdagi sonda chiqadi.{/if}</p>
                        </li>
                    </ol>
                    <a href="#journals-section" class="mt-8 inline-flex items-center gap-2 rounded-full bg-white text-navy-900 hover:bg-brand-light px-5 py-2.5 text-sm font-semibold transition">
                        {if $L == 'ru'}Выбрать журнал{elseif $L == 'en'}Choose a journal{else}Jurnal tanlash{/if} <i class="fas fa-arrow-up text-xs"></i>
                    </a>
                </div>
            </div>
        </section>

        <!-- ═══ BIZ HAQIMIZDA ═══ -->
        <section id="about-section" class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pb-12 scroll-mt-24">
            <div class="rounded-3xl bg-white ring-1 ring-slate-200 p-8 sm:p-10 grid grid-cols-1 lg:grid-cols-3 gap-8 items-center">
                <div class="lg:col-span-2">
                    <h2 class="text-2xl sm:text-3xl font-extrabold tracking-tight text-navy-900">{$t.about}</h2>
                    <p class="mt-3 text-slate-600 leading-relaxed">
                        {if $L == 'ru'}Портал научных изданий Ташкентского международного университета финансового управления и технологий (TIFT) помогает преподавателям, докторантам, исследователям и одарённым студентам публиковать результаты исследований по международным стандартам.
                        {elseif $L == 'en'}The publishing portal of Tashkent International University of Financial Management and Technologies (TIFT) helps faculty, doctoral students, researchers and talented students publish their research to international standards.
                        {else}Toshkent xalqaro moliyaviy boshqaruv va texnologiyalar universiteti (TIFT) ilmiy nashrlar portali professor-o'qituvchilar, doktorantlar, izlanuvchilar va iqtidorli talabalarga tadqiqot natijalarini xalqaro standartlar asosida chop etishda yordam beradi.{/if}
                    </p>
                </div>
                <ul class="grid grid-cols-1 gap-3 text-sm">
                    <li class="flex items-center gap-3 rounded-2xl bg-slate-50 p-4"><i class="fas fa-user-shield text-brand"></i>{if $L == 'ru'}Двойное слепое рецензирование{elseif $L == 'en'}Double-blind peer review{else}Ikki tomonlama yashirin taqriz{/if}</li>
                    <li class="flex items-center gap-3 rounded-2xl bg-slate-50 p-4"><i class="fas fa-language text-brand"></i>{if $L == 'ru'}Узбекский, русский, английский{elseif $L == 'en'}Uzbek, Russian, English{else}O'zbek, rus, ingliz tillarida{/if}</li>
                    <li class="flex items-center gap-3 rounded-2xl bg-slate-50 p-4"><i class="fas fa-unlock text-brand"></i>{if $L == 'ru'}Открытый доступ к статьям{elseif $L == 'en'}Open access to articles{else}Maqolalarga ochiq kirish{/if}</li>
                </ul>
            </div>
        </section>
    </main>

    <!-- ═══ FOOTER ═══ -->
    <footer id="contact-section" class="relative z-10 bg-navy-900 text-white">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
            <div class="grid grid-cols-1 md:grid-cols-3 gap-10">
                <div>
                    <div class="flex items-center gap-3">
                        <img src="{$tiftAssets}/images/tift.png" alt="TIFT" class="h-10 w-10 rounded-xl bg-white p-1">
                        <span class="leading-tight">
                            <span class="block font-extrabold">TIFT</span>
                            <span class="block text-xs text-slate-400">{if $L == 'ru'}Научные журналы{elseif $L == 'en'}Scientific journals{else}Ilmiy jurnallar{/if}</span>
                        </span>
                    </div>
                    <p class="mt-4 text-sm text-slate-400 leading-relaxed max-w-xs">{if $L == 'ru'}Ташкентский международный университет финансового управления и технологий{elseif $L == 'en'}Tashkent International University of Financial Management and Technologies{else}Toshkent xalqaro moliyaviy boshqaruv va texnologiyalar universiteti{/if}</p>
                </div>
                <div>
                    <p class="font-semibold mb-4">{$t.journals}</p>
                    <ul class="space-y-2.5 text-sm text-slate-400">
                        {foreach from=$P.journals item=journal name=fj}{if $smarty.foreach.fj.index < 5}
                        <li><a href="{$journal.url}" class="hover:text-white transition">{$journal.title|escape}</a></li>
                        {/if}{/foreach}
                    </ul>
                </div>
                <div>
                    <p class="font-semibold mb-4">{$t.contact}</p>
                    <ul class="space-y-2.5 text-sm text-slate-400">
                        <li class="flex items-start gap-2"><i class="fas fa-location-dot mt-0.5 text-blue-400"></i>{$t.address}</li>
                        <li class="flex items-start gap-2"><i class="fas fa-envelope mt-0.5 text-blue-400"></i><a href="mailto:s.zokirov@tift.uz" class="hover:text-white transition">s.zokirov@tift.uz</a></li>
                        <li class="flex items-start gap-2"><i class="fab fa-telegram mt-0.5 text-blue-400"></i><a href="https://t.me/zokirovsanjar" target="_blank" rel="noopener" class="hover:text-white transition">@zokirovsanjar</a></li>
                        <li class="flex items-start gap-2"><i class="fas fa-phone mt-0.5 text-blue-400"></i><a href="tel:+998934029927" class="hover:text-white transition">+998 93 402 99 27</a></li>
                    </ul>
                </div>
            </div>
            <div class="mt-10 pt-6 border-t border-white/10 flex flex-col sm:flex-row items-center justify-between gap-3 text-sm text-slate-500">
                <p>© {$tiftYear} TIFT. {if $L == 'ru'}Все права защищены.{elseif $L == 'en'}All rights reserved.{else}Barcha huquqlar himoyalangan.{/if}</p>
                <div class="flex items-center gap-2 text-xs">
                    <a href="{$tiftLangs.uz|escape}" class="px-2 py-1 rounded {if $L == 'uz'}bg-white/10 text-white{else}hover:text-white{/if}">O'zbekcha</a>
                    <a href="{$tiftLangs.ru|escape}" class="px-2 py-1 rounded {if $L == 'ru'}bg-white/10 text-white{else}hover:text-white{/if}">Русский</a>
                    <a href="{$tiftLangs.en|escape}" class="px-2 py-1 rounded {if $L == 'en'}bg-white/10 text-white{else}hover:text-white{/if}">English</a>
                </div>
            </div>
        </div>
    </footer>

    {literal}
    <script>
    (function () {
        // Mobil menyu
        var btn = document.getElementById('mobile-menu-btn');
        var menu = document.getElementById('mobile-menu');
        var header = document.getElementById('site-header');
        if (btn && menu) {
            btn.addEventListener('click', function () {
                var open = menu.classList.toggle('hidden') === false;
                btn.setAttribute('aria-expanded', open);
                if (open) header.classList.add('is-solid'); else onScroll();
            });
            menu.querySelectorAll('a').forEach(function (a) { a.addEventListener('click', function () { menu.classList.add('hidden'); btn.setAttribute('aria-expanded', 'false'); }); });
        }

        // Cover reveal: hero parallax + header holati (scroll'ni boshqarmaymiz, faqat kuzatamiz)
        var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        var heroBg = document.getElementById('hero-bg');
        var heroContent = document.getElementById('hero-content');
        var cue = document.getElementById('scroll-cue');
        var ticking = false;
        function onScroll() {
            var vh = window.innerHeight || 800;
            var y = window.scrollY || window.pageYOffset;
            var p = Math.min(Math.max(y / vh, 0), 1);
            if (!reduce && heroContent && heroBg) {
                heroContent.style.transform = 'translate3d(0,' + (-p * 90) + 'px,0) scale(' + (1 - p * 0.06) + ')';
                heroContent.style.opacity = String(Math.max(1 - p * 1.25, 0));
                heroBg.style.transform = 'translate3d(0,' + (p * 70) + 'px,0) scale(' + (1.04 + p * 0.06) + ')';
            }
            if (cue) cue.style.opacity = String(Math.max(1 - p * 4, 0));
            if (menu && !menu.classList.contains('hidden')) return;
            header.classList.toggle('is-solid', y > vh - 90);
        }
        window.addEventListener('scroll', function () {
            if (!ticking) { window.requestAnimationFrame(function () { onScroll(); ticking = false; }); ticking = true; }
        }, { passive: true });
        window.addEventListener('resize', onScroll, { passive: true });
        onScroll();

        // Kartalar va bo'limlar pastdan paydo bo'ladi
        var items = document.querySelectorAll('.reveal');
        if ('IntersectionObserver' in window && !reduce) {
            var io = new IntersectionObserver(function (entries) {
                entries.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('is-visible'); io.unobserve(e.target); } });
            }, { rootMargin: '0px 0px -8% 0px', threshold: 0.08 });
            items.forEach(function (el) { io.observe(el); });
        } else {
            items.forEach(function (el) { el.classList.add('is-visible'); });
        }

        // Qidiruvdan keyin to'g'ridan-to'g'ri natijalarga
        if (/[?&]q=/.test(location.search)) { var target = document.getElementById('journals-section'); if (target) target.scrollIntoView(); }
    })();
    </script>
    {/literal}
    {load_script context="frontend"}
    {call_hook name="Templates::Common::Footer::PageFooter"}
</body>
</html>
