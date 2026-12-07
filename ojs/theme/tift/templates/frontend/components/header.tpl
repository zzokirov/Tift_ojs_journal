{**
 * TIFT mavzusi: umumiy sarlavha (journal.tift.uz dagi base.html + themes/{finance,arch}/header.html).
 * Default mavzu sarlavhasining o'rniga ishlatiladi. OJS'ning majburiy qismlari saqlangan:
 * load_header / load_stylesheet (head), load_script va footer hook'lari (footer.tpl).
 *}
{if !$pageTitleTranslated}{capture assign="pageTitleTranslated"}{translate key=$pageTitle}{/capture}{/if}
{assign var=tv value=$tiftVariant|default:'finance'}
<!DOCTYPE html>
<html lang="{$tiftLang|default:'uz'}" xml:lang="{$currentLocale|replace:"_":"-"}">
<head>
	<meta charset="{$defaultCharset|escape}">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<title>{$pageTitleTranslated|strip_tags}{if $requestedPage|escape|default:"index" != 'index' && $currentContext && $currentContext->getLocalizedName()} | {$currentContext->getLocalizedName()}{elseif $currentContext} — TIFT{/if}</title>
	<link rel="icon" type="image/png" href="{$tiftAssets}/images/tift.png?v=3">
	{load_header context="frontend"}
	{load_stylesheet context="frontend"}

	<script src="{$tiftAssets}/js/tailwind.min.js"></script>
	<script>
		window.TIFT_COLORS = {if $tv == 'arch'}{literal}{
			navy: { 50: '#f6f3ee', 100: '#ece6dc', 200: '#d9d0c1', 600: '#4a443c', 700: '#35302a', 800: '#26231f', 900: '#1c1b19' },
			gold: { 400: '#d0764f', 500: '#b5532f', 600: '#9a4425' },
			paper: '#f5f1ea', ink: '#1c1b19', terra: { DEFAULT: '#b5532f', dark: '#9a4425', light: '#f3e3d9' }, stone: '#8a8174', rule: '#d9d2c5'
		}{/literal}{else}{literal}{
			navy: { 50: '#eef6f4', 100: '#d7ebe6', 200: '#b3d9cf', 600: '#14304a', 700: '#10263b', 800: '#0d1b2c', 900: '#0b1220' },
			gold: { 400: '#34d399', 500: '#10b981', 600: '#059669' },
			paper: '#f8fafc', ink: '#0f172a', terra: { DEFAULT: '#059669', dark: '#047857', light: '#d1fae5' }, stone: '#64748b', rule: '#e2e8f0'
		}{/literal}{/if};
	{literal}
		window.TIFT_COLORS.fin = { bg: '#0b1220', panel: '#111a2e', line: '#1f2b45', em: '#10b981', cy: '#22d3ee', mute: '#94a3b8' };
		tailwind.config = {
			darkMode: 'class',
			theme: {
				extend: {
					screens: { '3xl': '1920px', '4xl': '2560px' },
					colors: window.TIFT_COLORS,
					fontFamily: {
						sans: ['Inter', 'sans-serif'],
						serif: ['Playfair Display', 'Georgia', 'serif'],
					},
					animation: { 'fade-in': 'fadeIn 0.5s ease-in-out', 'slide-up': 'slideUp 0.4s ease-out' },
					keyframes: {
						fadeIn: { '0%': { opacity: '0' }, '100%': { opacity: '1' } },
						slideUp: { '0%': { opacity: '0', transform: 'translateY(20px)' }, '100%': { opacity: '1', transform: 'translateY(0)' } },
					}
				}
			}
		}
	</script>
	<style>
		:root { --accent:#16a34a; --accent-dark:#15803d; --accent-soft:#f0fdf4; --accent-line:#bbf7d0; --hero-ink:#0a1628; --surface:#ffffff; --line:#e5e7eb; --muted:#64748b; }
		.theme-arch { --accent:#b5532f; --accent-dark:#9a4425; --accent-soft:#f6ebe3; --accent-line:#e6cbb9; --hero-ink:#1c1b19; --line:#e4dccf; --muted:#7a7166; }
		.theme-finance { --accent:#059669; --accent-dark:#047857; --accent-soft:#ecfdf5; --accent-line:#a7f3d0; --hero-ink:#0b1220; --line:#e2e8f0; }
		.theme-arch main [class*="rounded"] { border-radius: 0 !important; }
		.theme-arch main [class*="shadow"] { box-shadow: none !important; }
		.theme-arch .ad-card { background: transparent; border: 0; border-top: 2px solid var(--hero-ink); border-radius: 0; }
		.theme-arch .ad-btn, .theme-arch .ad-chip, .theme-arch .ad-icon-btn { border-radius: 0; }
		.theme-arch main .bg-white:not(img) { background-color: transparent !important; }
		.theme-arch main [class*="border-dashed"] { border-style: solid !important; border-width: 0 !important; border-top: 1px solid #d9d2c5 !important; }
		html { font-size: clamp(14px, 1.25vw, 24px); }
		body { font-family: 'Inter', sans-serif; font-size: 1rem; line-height: 1.5; margin: 0; }
		a { color: inherit; text-decoration: inherit; }
		.site-container { width: 100%; max-width: 80rem; padding-left: 1rem; padding-right: 1rem; margin-left: auto; margin-right: auto; }
		@media (min-width: 640px) { .site-container { padding-left: 1.5rem; padding-right: 1.5rem; } }
		@media (min-width: 1024px) { .site-container { padding-left: 2rem; padding-right: 2rem; } }
		.card-hover { transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); }
		.card-hover:hover { transform: translateY(-4px); box-shadow: 0 20px 40px rgba(0,0,0,0.12); }
		.nav-link { position: relative; }
		.nav-link::after { content: ''; position: absolute; bottom: -2px; left: 0; width: 0; height: 2px; background: #16a34a; transition: width 0.3s ease; }
		.nav-link:hover::after { width: 100%; }
		.badge { display: inline-flex; align-items: center; padding: 2px 10px; border-radius: 9999px; font-size: 11px; font-weight: 600; letter-spacing: 0.05em; }
		.section-divider { width: 60px; height: 4px; background: linear-gradient(90deg, #16a34a, #22c55e); border-radius: 2px; }
		.scrollbar-hide::-webkit-scrollbar { display: none; }
		.theme-arch .blueprint { background-image: linear-gradient(rgba(28,27,25,.06) 1px, transparent 1px), linear-gradient(90deg, rgba(28,27,25,.06) 1px, transparent 1px); background-size: 28px 28px; }
		.theme-arch main h1, .theme-arch main h2 { font-family: 'Playfair Display', Georgia, serif; }
		.theme-arch .nav-link::after, .theme-arch .section-divider { background: #b5532f; }
		details.journal-switcher[open] .switcher-chevron { transform: rotate(180deg); }
		.theme-finance .blueprint { background-image: linear-gradient(rgba(5,150,105,.07) 1px, transparent 1px), linear-gradient(90deg, rgba(5,150,105,.07) 1px, transparent 1px); background-size: 32px 32px; }
		.theme-finance .num { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-variant-numeric: tabular-nums; }
		.theme-finance .grid-glow { background-image: radial-gradient(circle at 20% 0%, rgba(16,185,129,.18), transparent 45%), radial-gradient(circle at 90% 30%, rgba(34,211,238,.12), transparent 40%), linear-gradient(rgba(148,163,184,.06) 1px, transparent 1px), linear-gradient(90deg, rgba(148,163,184,.06) 1px, transparent 1px); background-size: auto, auto, 40px 40px, 40px 40px; }
		@keyframes ticker { from { transform: translateX(0); } to { transform: translateX(-50%); } }
		.theme-finance .ticker { animation: ticker 40s linear infinite; }
		@media (prefers-reduced-motion: reduce) { .theme-finance .ticker { animation: none; } }
		.theme-arch main [class~="text-green-600"], .theme-arch main [class~="text-green-700"], .theme-arch main [class~="text-blue-600"], .theme-arch main [class~="text-blue-700"], .theme-arch main [class~="text-emerald-600"], .theme-arch main [class~="text-emerald-700"] { color: #b5532f !important; }
		.theme-arch main [class~="bg-green-50"], .theme-arch main [class~="bg-blue-50"], .theme-arch main [class~="bg-emerald-50"], .theme-arch main [class~="bg-emerald-100"] { background-color: #f3e3d9 !important; }
		.theme-arch main [class~="bg-blue-600"], .theme-arch main [class~="bg-emerald-500"], .theme-arch main [class~="bg-emerald-600"] { background-color: #b5532f !important; }
		.theme-arch main [class*="from-[#0f172a]"], .theme-arch main [class*="to-[#1e3a8a]"] { background: #1c1b19 !important; }
		.theme-finance main [class~="text-blue-300"], .theme-finance main [class~="text-blue-400"], .theme-finance main [class~="text-blue-500"], .theme-finance main [class~="text-blue-600"], .theme-finance main [class~="text-blue-700"], .theme-finance main [class~="text-blue-800"], .theme-finance main [class~="text-indigo-300"], .theme-finance main [class~="text-indigo-400"], .theme-finance main [class~="text-indigo-500"], .theme-finance main [class~="text-indigo-600"], .theme-finance main [class~="text-indigo-700"], .theme-finance main [class~="text-indigo-800"] { color: #059669 !important; }
		.theme-finance main [class~="bg-blue-50"], .theme-finance main [class~="bg-blue-100"], .theme-finance main [class~="bg-indigo-50"], .theme-finance main [class~="bg-indigo-100"] { background-color: #ecfdf5 !important; }
		.theme-finance main [class~="bg-blue-500"], .theme-finance main [class~="bg-blue-600"], .theme-finance main [class~="bg-blue-700"], .theme-finance main [class~="bg-indigo-500"], .theme-finance main [class~="bg-indigo-600"], .theme-finance main [class~="bg-indigo-700"] { background-color: #059669 !important; }
		.theme-finance main [class*="from-[#0f172a]"], .theme-finance main [class*="to-[#1e3a8a]"] { background: #0b1220 !important; }

		/* OJS'ning o'zgartirilmagan sahifalari (kirish, ro'yxatdan o'tish, qidiruv, "Jurnal haqida"...) */
		.tift-generic.pkp_structure_main { width: auto !important; float: none !important; margin: 0 !important; padding: 0 !important; }
		.tift-generic.pkp_structure_main:before, .tift-generic.pkp_structure_main:after { display: none !important; }
		.tift-generic h1 { font-size: 1.875rem; font-weight: 700; letter-spacing: -0.025em; margin: .5rem 0 1rem; color: var(--hero-ink); }
		.tift-generic h2 { font-size: 1.35rem; font-weight: 700; margin: 1.5rem 0 .75rem; color: var(--hero-ink); }
		.tift-generic h3 { font-size: 1.1rem; font-weight: 600; margin: 1.25rem 0 .5rem; }
		.tift-generic p { margin: 0 0 1rem; line-height: 1.7; }
		.tift-generic ul, .tift-generic ol { padding-left: 1.5rem; margin: 0 0 1rem; }
		.tift-generic ul { list-style: disc; } .tift-generic ol { list-style: decimal; }
		.tift-generic a { color: var(--accent); }
		.tift-generic a:hover { color: var(--accent-dark); text-decoration: underline; }
		.tift-generic .cmp_breadcrumbs ol { list-style: none; padding: 0; display: flex; flex-wrap: wrap; gap: .4rem; font-size: .8rem; color: var(--muted); }
		.tift-generic .cmp_breadcrumbs li { display: inline; }
		.tift-generic button, .tift-generic .cmp_button, .tift-generic .pkp_button, .tift-generic input[type=submit] { background: var(--accent); color: #fff; border: 0; border-radius: .75rem; padding: .6rem 1.2rem; font-weight: 600; cursor: pointer; }
		.tift-generic input[type=text], .tift-generic input[type=email], .tift-generic input[type=password], .tift-generic input[type=search], .tift-generic select, .tift-generic textarea { border: 1px solid var(--line); border-radius: .6rem; padding: .55rem .8rem; background: #fff; max-width: 100%; }
		.tift-generic fieldset { border: 0; padding: 0; margin: 0 0 1rem; }
		.tift-generic label { display: block; font-size: .9rem; font-weight: 500; }
		.tift-generic img { display: inline-block; }
		.theme-arch .tift-generic h1, .theme-arch .tift-generic h2 { font-family: 'Playfair Display', Georgia, serif; }
	</style>
	{/literal}
</head>
<body class="bg-paper text-ink min-h-screen flex flex-col theme-{$tv} pkp_page_{$requestedPage|escape|default:"index"} pkp_op_{$requestedOp|escape|default:"index"}" dir="{$currentLocaleLangDir|escape|default:"ltr"}">

{if $currentContext}
<header class="sticky top-0 z-40 {if $tv == 'arch'}bg-paper/85{else}bg-white/85{/if} backdrop-blur-md border-b border-rule/80">
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 lg:h-[4.5rem] flex items-center justify-between gap-4">

		{* Logo: bosilganda jurnallar ro'yxati ochiladi *}
		<details class="journal-switcher relative min-w-0">
			<summary class="list-none [&::-webkit-details-marker]:hidden flex items-center gap-3 min-w-0 cursor-pointer select-none rounded-2xl pr-2 -ml-1 pl-1 py-1 hover:bg-ink/5 transition">
				<img src="{$tiftAssets}/images/tift.png" alt="TIFT" class="h-9 w-9 rounded-xl bg-white p-1 ring-1 ring-rule shrink-0">
				<span class="min-w-0 leading-tight">
					<span class="flex items-center gap-1.5 text-base sm:text-lg font-bold tracking-tight text-ink">
						<span class="truncate">{$tiftJournalTitle|escape}</span>
						<i class="fas fa-chevron-down text-[0.6rem] text-stone transition-transform switcher-chevron"></i>
					</span>
					<span class="hidden sm:block text-xs text-stone truncate">{$t.switch}{if $tiftIssn} · ISSN {$tiftIssn|escape}{/if}</span>
				</span>
			</summary>

			<div class="absolute left-0 top-full mt-2 w-[min(22rem,calc(100vw-2rem))] rounded-2xl bg-white shadow-2xl shadow-ink/15 ring-1 ring-rule p-2 z-50">
				<p class="px-3 pt-2 pb-1 text-xs font-semibold text-stone">{$t.tiftJournals}</p>
				<ul>
					{foreach from=$tiftJournals item=j}
					<li>
						<a href="{$j.url}" class="flex items-center gap-3 rounded-xl px-3 py-2.5 transition {if $j.current}bg-terra-light{else}hover:bg-ink/5{/if}">
							<span class="h-11 w-8 shrink-0 overflow-hidden rounded-md bg-rule ring-1 ring-rule">
								{if $j.cover}<img src="{$j.cover|escape}" alt="" class="h-full w-full object-cover" loading="lazy">{/if}
							</span>
							<span class="min-w-0 flex-1">
								<span class="block text-sm font-semibold text-ink truncate">{$j.title|escape}</span>
								{if $j.issn}<span class="block text-xs text-stone">ISSN {$j.issn|escape}</span>{/if}
							</span>
							{if $j.current}<i class="fas fa-check text-xs text-terra"></i>{/if}
						</a>
					</li>
					{/foreach}
				</ul>
				<a href="{$tiftUrls.portal}" class="mt-1 flex items-center justify-between rounded-xl px-3 py-2.5 text-sm font-semibold text-terra hover:bg-terra-light transition border-t border-rule">
					<span><i class="fas fa-grip mr-2"></i>{$t.allJournalsHome}</span>
					<i class="fas fa-arrow-right text-xs"></i>
				</a>
			</div>
		</details>

		{* Asosiy navigatsiya *}
		<nav class="hidden lg:flex items-center gap-0.5 text-[0.9rem] font-medium shrink-0" aria-label="{$t.home}">
			<a href="{$tiftUrls.home}" class="px-3.5 py-2 rounded-full whitespace-nowrap transition {if $tiftPage == 'index'}bg-ink text-paper{else}text-ink/75 hover:text-ink hover:bg-ink/5{/if}">{$t.home}</a>
			<a href="{$tiftUrls.archive}" class="px-3.5 py-2 rounded-full whitespace-nowrap transition {if $tiftPage == 'issue'}bg-ink text-paper{else}text-ink/75 hover:text-ink hover:bg-ink/5{/if}">{$t.archive}</a>
			<a href="{$tiftUrls.board}" class="px-3.5 py-2 rounded-full whitespace-nowrap transition {if $tiftPage == 'about' && $tiftOp == 'editorialMasthead'}bg-ink text-paper{else}text-ink/75 hover:text-ink hover:bg-ink/5{/if}">{$t.board}</a>
			<a href="{$tiftUrls.docs}" class="px-3.5 py-2 rounded-full whitespace-nowrap transition {if $tiftPage == 'about' && $tiftOp == 'submissions'}bg-ink text-paper{else}text-ink/75 hover:text-ink hover:bg-ink/5{/if}">{$t.docs}</a>
			{if $tiftIsMoliya}<a href="{$tiftUrls.conf}" class="px-3.5 py-2 rounded-full whitespace-nowrap transition {if $tiftPage == 'announcement'}bg-ink text-paper{else}text-ink/75 hover:text-ink hover:bg-ink/5{/if}">{$t.conf}</a>{/if}
			<a href="#contact-section" class="px-3.5 py-2 rounded-full whitespace-nowrap text-ink/75 hover:text-ink hover:bg-ink/5 transition">{$t.contact}</a>
		</nav>

		<div class="flex items-center gap-2 sm:gap-3 shrink-0">
			{* Til tanlash *}
			<div class="hidden sm:flex items-center rounded-full bg-white ring-1 ring-rule p-0.5 text-xs font-semibold" role="group" aria-label="Language">
				{foreach from=$tiftLangs key=code item=url}
					<a href="{$url|escape}" class="px-2.5 py-1 rounded-full transition {if $tiftLang == $code}bg-terra text-white{else}text-stone hover:text-ink{/if}">{$code|upper}</a>
				{/foreach}
			</div>

			<a href="{$tiftUrls.submit}" class="hidden md:inline-flex items-center gap-2 rounded-full bg-terra hover:bg-terra-dark text-white px-4 py-2 text-sm font-semibold shadow-sm shadow-terra/30 transition">
				<i class="fas fa-paper-plane text-xs"></i>{$t.submit}
			</a>

			<button id="mobile-menu-btn" type="button" class="lg:hidden inline-flex h-10 w-10 items-center justify-center rounded-full ring-1 ring-rule bg-white text-ink" aria-label="Menu">
				<i class="fas fa-bars"></i>
			</button>
		</div>
	</div>

	{* Mobil menyu *}
	<div id="mobile-menu" class="hidden lg:hidden border-t border-rule bg-paper">
		<div class="max-w-7xl mx-auto px-4 py-3 space-y-1 text-[0.95rem] font-medium">
			<a href="{$tiftUrls.home}" class="flex items-center gap-3 px-3 py-2.5 rounded-xl {if $tiftPage == 'index'}bg-ink text-paper{else}hover:bg-ink/5{/if}"><i class="fas fa-house w-4 text-center opacity-70"></i>{$t.home}</a>
			<a href="{$tiftUrls.archive}" class="flex items-center gap-3 px-3 py-2.5 rounded-xl {if $tiftPage == 'issue'}bg-ink text-paper{else}hover:bg-ink/5{/if}"><i class="fas fa-box-archive w-4 text-center opacity-70"></i>{$t.archive}</a>
			<a href="{$tiftUrls.board}" class="flex items-center gap-3 px-3 py-2.5 rounded-xl {if $tiftPage == 'about' && $tiftOp == 'editorialMasthead'}bg-ink text-paper{else}hover:bg-ink/5{/if}"><i class="fas fa-users w-4 text-center opacity-70"></i>{$t.board}</a>
			<a href="{$tiftUrls.docs}" class="flex items-center gap-3 px-3 py-2.5 rounded-xl {if $tiftPage == 'about' && $tiftOp == 'submissions'}bg-ink text-paper{else}hover:bg-ink/5{/if}"><i class="fas fa-file-lines w-4 text-center opacity-70"></i>{$t.docs}</a>
			{if $tiftIsMoliya}<a href="{$tiftUrls.conf}" class="flex items-center gap-3 px-3 py-2.5 rounded-xl {if $tiftPage == 'announcement'}bg-ink text-paper{else}hover:bg-ink/5{/if}"><i class="fas fa-calendar-days w-4 text-center opacity-70"></i>{$t.conf}</a>{/if}
			<a href="#contact-section" class="flex items-center gap-3 px-3 py-2.5 rounded-xl hover:bg-ink/5"><i class="fas fa-envelope w-4 text-center opacity-70"></i>{$t.contact}</a>
			<a href="{$tiftUrls.submit}" class="mt-2 w-full flex items-center justify-center gap-2 rounded-xl bg-terra text-white px-4 py-3 font-semibold"><i class="fas fa-paper-plane text-sm"></i>{$t.submit}</a>
			<div class="flex items-center justify-between pt-3">
				<a href="{$tiftUrls.portal}" class="text-sm text-stone hover:text-ink">← {$t.allJournals}</a>
				<div class="flex items-center rounded-full bg-white ring-1 ring-rule p-0.5 text-xs font-semibold">
					{foreach from=$tiftLangs key=code item=url}
						<a href="{$url|escape}" class="px-2.5 py-1 rounded-full {if $tiftLang == $code}bg-terra text-white{else}text-stone{/if}">{$code|upper}</a>
					{/foreach}
				</div>
			</div>
		</div>
	</div>
</header>
{else}
{* Sayt (barcha jurnallar) sahifasi: oddiy sarlavha *}
<header class="sticky top-0 z-40 bg-white/95 backdrop-blur-md border-b border-gray-200">
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-20 flex items-center justify-between">
		<a href="{url page="index"}" class="flex items-center gap-3">
			<img src="{$tiftAssets}/images/tift.png" alt="TIFT" class="h-10 w-10 rounded-xl bg-white p-1 ring-1 ring-gray-200">
			<span class="text-2xl sm:text-3xl font-black tracking-tight text-gray-900">TIFT</span>
		</a>
		<div class="flex items-center rounded-full bg-white ring-1 ring-gray-200 p-0.5 text-xs font-semibold">
			{foreach from=$tiftLangs key=code item=url}
				<a href="{$url|escape}" class="px-2.5 py-1 rounded-full {if $tiftLang == $code}bg-emerald-600 text-white{else}text-gray-500{/if}">{$code|upper}</a>
			{/foreach}
		</div>
	</div>
</header>
{/if}

<main class="flex-1" id="pkp_content_main">
{if !$tiftCustom}
	<div class="site-container py-8">
		<div class="pkp_structure_main tift-generic" role="main">
{/if}
