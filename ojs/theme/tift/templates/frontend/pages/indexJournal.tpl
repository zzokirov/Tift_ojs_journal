{**
 * TIFT mavzusi: jurnal bosh sahifasi (journal.tift.uz dagi themes/finance/index.html va themes/arch/index.html).
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$currentJournal->getLocalizedName()}
{assign var=h value=$tiftHome}
{assign var=latest value=$h.latest}

{if $tiftVariant == 'arch'}
{* ═════════════════════════════ ARXITEKTURA ═════════════════════════════ *}
{literal}
<style>
	.arch-dim { position: relative; }
	.arch-dim-x { height: 1px; left: 0; right: 0; background: #b5532f; position: relative; }
	.arch-dim-x::before, .arch-dim-x::after { content: ''; position: absolute; top: -5px; width: 1px; height: 11px; background: #b5532f; }
	.arch-dim-x::before { left: 0; } .arch-dim-x::after { right: 0; }
	.arch-leader { flex: 1; border-bottom: 1px dotted #c9bfb0; transform: translateY(-4px); min-width: 1.5rem; }
	.arch-smallcaps { font-size: .68rem; font-weight: 700; letter-spacing: .18em; text-transform: uppercase; }
	.arch-titleblock > div + div { border-left: 1px solid #d9d2c5; }
	@media (max-width: 639px) { .arch-titleblock > div:nth-child(odd) { border-left: 0; } .arch-titleblock > div:nth-child(n+3) { border-top: 1px solid #d9d2c5; } }
	.arch-toc { counter-reset: toc; }
	.arch-toc-item { counter-increment: toc; }
	.arch-toc-num::before { content: counter(toc, decimal-leading-zero); }
	.arch-sheet { background-color: #fbf9f5; background-image: linear-gradient(rgba(28,27,25,.05) 1px, transparent 1px), linear-gradient(90deg, rgba(28,27,25,.05) 1px, transparent 1px); background-size: 14px 14px; }
</style>
{/literal}

<!-- 1. HERO: chizma varag'i -->
<section class="relative border-b border-rule overflow-hidden">
	<div class="absolute inset-0 blueprint" aria-hidden="true"></div>
	<svg class="absolute right-0 bottom-0 h-full w-auto opacity-[0.09] hidden lg:block pointer-events-none" viewBox="0 0 520 420" fill="none" stroke="#1c1b19" stroke-width="1.2" aria-hidden="true">
		<path d="M40 400 H500"/><path d="M70 400 V170 L270 60 L470 170 V400"/><path d="M70 170 H470"/>
		<path d="M110 400 V210 H170 V400"/><path d="M370 400 V210 H430 V400"/>
		<path d="M220 400 V250 a50 50 0 0 1 100 0 V400"/>
		<path d="M190 130 H350"/><circle cx="270" cy="115" r="18"/>
		<path d="M110 240 H170 M110 280 H170 M110 320 H170 M110 360 H170"/>
		<path d="M370 240 H430 M370 280 H430 M370 320 H430 M370 360 H430"/>
		<path d="M40 410 V390 M500 410 V390 M40 400 H500" stroke="#b5532f"/>
		<path d="M20 400 V60 M14 60 H26 M14 400 H26" stroke="#b5532f"/>
	</svg>

	<div class="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 lg:py-14 grid grid-cols-1 lg:grid-cols-[1fr_auto] gap-10 lg:gap-16 items-center">
		<div class="min-w-0">
			<p class="arch-smallcaps text-terra">{$t.kicker}</p>
			<h1 class="mt-5 font-serif font-bold text-ink leading-[1.02] tracking-tight" style="font-size:clamp(2.4rem,5.5vw,4.6rem);">{$tiftJournalTitle|escape}</h1>
			<div class="mt-6 max-w-md arch-dim-x" aria-hidden="true"></div>
			<p class="mt-6 text-lg leading-relaxed text-ink/70 max-w-2xl">{$h.description|escape}</p>

			<div class="mt-8 flex flex-wrap gap-3">
				<a href="{$tiftUrls.submit}" class="inline-flex items-center gap-2 rounded-full bg-terra hover:bg-terra-dark text-white px-6 py-3 text-sm font-semibold shadow-lg shadow-terra/25 transition">
					<i class="fas fa-paper-plane text-xs"></i>{$t.submit}
				</a>
				{if $latest}
				<a href="{$latest.url}" class="inline-flex items-center gap-2 rounded-full bg-white/80 ring-1 ring-rule hover:ring-ink px-6 py-3 text-sm font-semibold text-ink transition">
					{$t.currentIssue} <i class="fas fa-arrow-right text-xs"></i>
				</a>
				{/if}
			</div>

			<dl class="arch-titleblock mt-8 grid grid-cols-2 sm:grid-cols-3 max-w-3xl border border-rule bg-white/70 backdrop-blur-sm text-left">
				<div class="px-4 py-3"><dt class="arch-smallcaps text-stone">ISSN</dt><dd class="mt-1 font-semibold text-ink text-sm">{$tiftIssn|default:"—"|escape}</dd></div>
				<div class="px-4 py-3"><dt class="arch-smallcaps text-stone">{$t.frequencyL}</dt><dd class="mt-1 font-semibold text-ink text-sm">{$h.frequency|escape}</dd></div>
				<div class="px-4 py-3"><dt class="arch-smallcaps text-stone">{$t.articles}</dt><dd class="mt-1 font-semibold text-ink text-sm">{$h.totalArticles}</dd></div>
			</dl>
		</div>

		<div class="relative mx-auto w-52 sm:w-60 lg:w-64 pt-6 pr-8 hidden sm:block">
			<div class="absolute top-0 left-0 right-8 arch-dim-x" aria-hidden="true"></div>
			<span class="absolute -top-5 left-1/2 -translate-x-[calc(50%+1rem)] text-[10px] font-mono text-terra" aria-hidden="true">A4 · 210</span>
			<div class="absolute top-6 bottom-0 right-0 w-px bg-terra" aria-hidden="true"></div>
			<div class="aspect-[210/297] overflow-hidden bg-white shadow-2xl shadow-ink/20 ring-1 ring-rule">
				{if $h.journalCover}
					<img src="{$h.journalCover|escape}" alt="{$tiftJournalTitle|escape}" class="w-full h-full object-cover">
				{else}
					<div class="w-full h-full arch-sheet p-5 flex flex-col justify-between">
						<span class="arch-smallcaps text-ink">TIFT</span>
						<div>
							<div class="h-px bg-terra mb-3 w-10"></div>
							<p class="font-serif text-2xl font-bold leading-tight text-ink">{$tiftJournalTitle|escape}</p>
							{if $latest}<p class="mt-3 text-xs text-stone">№ {$latest.number|escape} · {$latest.year|escape}</p>{/if}
						</div>
					</div>
				{/if}
			</div>
		</div>
	</div>
</section>

<!-- 2. JORIY SON MUNDARIJASI -->
<section class="bg-white border-b border-rule">
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 lg:py-14 grid grid-cols-1 lg:grid-cols-[260px_1fr] gap-10 lg:gap-16">
		<div class="lg:sticky lg:top-24 self-start">
			<p class="arch-smallcaps text-terra">{$t.contents}</p>
			{if $latest}
				<p class="mt-3 font-serif font-bold text-ink leading-none" style="font-size:5rem;">№{$latest.number|escape}</p>
				<p class="mt-2 text-stone">{$latest.volYear|escape}</p>
				<a href="{$latest.url}" class="mt-6 inline-flex items-center gap-2 text-sm font-semibold text-terra hover:text-terra-dark">{$t.fullIssue} <i class="fas fa-arrow-right text-xs"></i></a>
			{else}
				<h2 class="mt-3 font-serif text-3xl font-bold text-ink">{$t.articlesH}</h2>
			{/if}
		</div>

		<div class="min-w-0 arch-toc">
		{if $latest && $latest.groups}
			{foreach from=$latest.groups item=group name=groups}
			<div class="{if !$smarty.foreach.groups.first}mt-12{/if}">
				<h3 class="arch-smallcaps text-stone pb-3 border-b border-ink">{$group.title|default:$t.research|escape}</h3>
				<ol>
					{foreach from=$group.articles item=a}
					<li class="border-b border-rule arch-toc-item">
						<a href="{$a.url}" class="group grid grid-cols-[2.5rem_1fr] sm:grid-cols-[3.5rem_1fr_auto] gap-x-4 py-5">
							<span class="font-serif text-2xl sm:text-3xl font-bold text-rule group-hover:text-terra transition leading-none pt-1 arch-toc-num" aria-hidden="true"></span>
							<span class="min-w-0">
								<span class="block font-serif text-lg sm:text-xl font-semibold leading-snug text-ink group-hover:text-terra transition">{$a.title|escape}</span>
								<span class="mt-1.5 block text-sm text-stone">{$a.authors|escape}</span>
							</span>
							{if $a.start && $a.end}
							<span class="col-start-2 sm:col-start-3 mt-2 sm:mt-2 text-sm text-stone whitespace-nowrap font-mono">{$a.start|escape}–{$a.end|escape}</span>
							{/if}
						</a>
					</li>
					{/foreach}
				</ol>
			</div>
			{/foreach}
		{else}
			<div class="border border-dashed border-rule p-10 text-center">
				<i class="far fa-folder-open text-3xl text-stone"></i>
				<p class="mt-3 text-stone">{$t.noArticles}</p>
			</div>
		{/if}
		</div>
	</div>
</section>

<!-- 3. SONLAR: chizma varaqlari -->
<section class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 lg:py-14 w-full">
	<div class="flex items-end justify-between gap-4 mb-6">
		<div>
			<p class="arch-smallcaps text-terra">{$t.archive}</p>
			<h2 class="mt-2 font-serif text-3xl sm:text-4xl font-bold text-ink">{$t.recentIssues}</h2>
		</div>
		<a href="{$tiftUrls.archive}" class="inline-flex items-center gap-2 text-sm font-semibold text-terra hover:text-terra-dark whitespace-nowrap">{$t.allIssues} <i class="fas fa-arrow-right text-xs"></i></a>
	</div>

	{if $h.recent}
	<div class="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-6">
		{foreach from=$h.recent item=is}
		<a href="{$is.url}" class="group block">
			<div class="aspect-[210/297] overflow-hidden ring-1 ring-rule bg-white shadow-sm group-hover:shadow-xl group-hover:-translate-y-1 transition duration-300">
				{if $is.cover}
					<img src="{$is.cover|escape}" alt="№ {$is.number|escape} — {$is.year|escape}" class="w-full h-full object-cover" loading="lazy">
				{else}
					<div class="w-full h-full arch-sheet relative">
						<span class="absolute top-3 left-3 arch-smallcaps text-ink/60">TIFT</span>
						<span class="absolute inset-0 flex items-center justify-center font-serif font-bold text-ink/90 group-hover:text-terra transition" style="font-size:3.5rem;">{$is.number|escape}</span>
						<div class="absolute bottom-0 right-0 border-t border-l border-ink/70 bg-white/90 px-2.5 py-1.5 text-[9px] leading-tight font-mono text-ink/80">VOL {$is.volume|escape}<br>{$is.year|escape}</div>
					</div>
				{/if}
			</div>
			<p class="mt-3 font-semibold text-ink group-hover:text-terra transition">№ {$is.number|escape} · {$is.year|escape}</p>
			<p class="text-sm text-stone">{$is.articleCountText|escape}</p>
		</a>
		{/foreach}
	</div>
	{else}
		<div class="border border-dashed border-rule p-12 text-center text-stone">{$t.noIssues}</div>
	{/if}
</section>

<!-- 4. MUALLIFLARGA -->
<section class="bg-ink text-paper">
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 lg:py-14 grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-16">
		<div class="lg:col-span-4">
			<p class="arch-smallcaps text-terra-light/80">{$t.forAuthors}</p>
			<h2 class="mt-3 font-serif text-3xl sm:text-4xl font-bold leading-tight">{$t.howPublish}</h2>
			<div class="mt-8 flex flex-wrap gap-3">
				<a href="{$tiftUrls.submit}" class="rounded-full bg-terra hover:bg-terra-dark text-white px-5 py-2.5 text-sm font-semibold transition">{$t.submit}</a>
				<a href="{$tiftUrls.docs}" class="rounded-full ring-1 ring-paper/30 hover:bg-paper hover:text-ink px-5 py-2.5 text-sm font-semibold transition">{$t.viewDocs}</a>
			</div>
		</div>
		<ol class="lg:col-span-8 grid grid-cols-1 sm:grid-cols-3 gap-8 sm:gap-6">
			<li class="border-t border-paper/25 pt-5">
				<span class="font-serif text-4xl font-bold text-terra">01</span>
				<p class="mt-3 font-semibold">{$t.step1t}</p>
				<p class="mt-1.5 text-sm text-paper/60 leading-relaxed">{$t.step1d}</p>
			</li>
			<li class="border-t border-paper/25 pt-5">
				<span class="font-serif text-4xl font-bold text-terra">02</span>
				<p class="mt-3 font-semibold">{$t.step2t}</p>
				<p class="mt-1.5 text-sm text-paper/60 leading-relaxed">{$t.step2d}</p>
			</li>
			<li class="border-t border-paper/25 pt-5">
				<span class="font-serif text-4xl font-bold text-terra">03</span>
				<p class="mt-3 font-semibold">{$t.step3t}</p>
				<p class="mt-1.5 text-sm text-paper/60 leading-relaxed">{$t.step3d}</p>
			</li>
		</ol>
	</div>
</section>

<!-- 5. TAHRIRIYAT -->
<section class="bg-white">
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 lg:py-14">
		<div class="flex items-end justify-between gap-4 mb-8">
			<h2 class="font-serif text-3xl sm:text-4xl font-bold text-ink">{$t.board}</h2>
			{if $h.staff}<a href="{$tiftUrls.board}" class="inline-flex items-center gap-2 text-sm font-semibold text-terra hover:text-terra-dark whitespace-nowrap">{$t.boardAll} <i class="fas fa-arrow-right text-xs"></i></a>{/if}
		</div>
		{if $h.staff}
		<ul class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 border-t border-ink">
			{foreach from=$h.staff item=m}
			<li class="flex items-center gap-4 border-b border-rule py-5 sm:pr-6">
				{if $m.photo}
					<img src="{$m.photo|escape}" alt="{$m.name|escape}" class="h-14 w-14 rounded-full object-cover shrink-0 grayscale" loading="lazy">
				{else}
					<span class="h-14 w-14 shrink-0 rounded-full bg-paper ring-1 ring-rule text-terra flex items-center justify-center font-serif text-xl font-bold">{$m.initial|escape}</span>
				{/if}
				<div class="min-w-0">
					<p class="font-serif text-lg font-semibold text-ink leading-snug">{$m.name|escape}</p>
					<p class="text-sm text-stone">{$m.position|escape}</p>
				</div>
			</li>
			{/foreach}
		</ul>
		{else}
			<p class="text-stone">{$t.boardForming}</p>
		{/if}
	</div>
</section>

{else}
{* ═════════════════════════════ MOLIYA ═════════════════════════════ *}
{literal}
<style>
	.fin-mono { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-variant-numeric: tabular-nums; }
	.fin-kicker { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: .7rem; letter-spacing: .14em; text-transform: uppercase; }
	.fin-gradient-text { background: linear-gradient(100deg, #34d399, #22d3ee); -webkit-background-clip: text; background-clip: text; color: transparent; }
	.fin-card { background: rgba(17,26,46,.72); border: 1px solid #1f2b45; border-radius: 1rem; }
	.fin-row:hover .fin-arrow { transform: translateX(3px); color: #10b981; }
</style>
{/literal}

<!-- 1. HERO: qorong'i panel -->
<section class="relative bg-fin-bg text-white overflow-hidden">
	<div class="absolute inset-0 grid-glow" aria-hidden="true"></div>
	<div class="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-10 lg:pt-14 pb-8 grid grid-cols-1 lg:grid-cols-[1.25fr_1fr] gap-10 lg:gap-14 items-center">
		<div class="min-w-0">
			<p class="fin-kicker text-fin-em inline-flex items-center gap-2">
				<span class="h-1.5 w-1.5 rounded-full bg-fin-em animate-pulse"></span>
				{$t.kicker}
			</p>
			<h1 class="mt-5 font-extrabold leading-[1.05] tracking-tight" style="font-size:clamp(2.2rem,4.8vw,3.9rem);">
				<span class="fin-gradient-text">{$tiftJournalTitle|escape}</span>
			</h1>
			<p class="mt-6 text-lg leading-relaxed text-fin-mute max-w-2xl">{$h.description|escape}</p>
			<div class="mt-8 flex flex-wrap gap-3">
				<a href="{$tiftUrls.submit}" class="inline-flex items-center gap-2 rounded-lg bg-fin-em hover:bg-emerald-400 text-fin-bg px-6 py-3 text-sm font-bold shadow-lg shadow-emerald-500/20 transition">
					<i class="fas fa-paper-plane text-xs"></i>{$t.submit}
				</a>
				{if $latest}
				<a href="{$latest.url}" class="inline-flex items-center gap-2 rounded-lg ring-1 ring-fin-line hover:ring-fin-em hover:text-fin-em px-6 py-3 text-sm font-semibold text-white transition">
					{$t.currentIssue} <i class="fas fa-arrow-right text-xs"></i>
				</a>
				{/if}
			</div>
		</div>

		<div class="fin-card p-5 sm:p-6 backdrop-blur">
			<div class="flex items-center justify-between">
				<p class="fin-kicker text-fin-mute">{$t.metrics}</p>
				<span class="fin-mono text-[11px] text-fin-cy">ISSN {$tiftIssn|default:"—"|escape}</span>
			</div>
			<dl class="mt-5 grid grid-cols-2 gap-3">
				<div class="rounded-xl bg-fin-bg/60 ring-1 ring-fin-line p-4">
					<dt class="text-xs text-fin-mute">{$t.articles}</dt>
					<dd class="mt-1 fin-mono text-3xl font-bold text-white">{$h.totalArticles}</dd>
				</div>
				<div class="rounded-xl bg-fin-bg/60 ring-1 ring-fin-line p-4">
					<dt class="text-xs text-fin-mute">{$t.issues}</dt>
					<dd class="mt-1 fin-mono text-3xl font-bold text-white">{$h.issueCount}</dd>
				</div>
				<div class="rounded-xl bg-fin-bg/60 ring-1 ring-fin-line p-4">
					<dt class="text-xs text-fin-mute">{$t.visitors}</dt>
					<dd class="mt-1 fin-mono text-3xl font-bold text-white">{$h.views}</dd>
				</div>
				<div class="rounded-xl bg-fin-bg/60 ring-1 ring-fin-line p-4">
					<dt class="text-xs text-fin-mute">{$t.downloadsM}</dt>
					<dd class="mt-1 fin-mono text-3xl font-bold text-fin-em">{$h.downloads}</dd>
				</div>
			</dl>
			{if $h.week}
			<div class="mt-5">
				<p class="fin-kicker text-fin-mute mb-2">{$t.last7}</p>
				<div class="flex items-end gap-1.5 h-16" id="finWeekBars" data-values="{$h.weekValues|escape}" data-labels="{$h.weekLabels|escape}" role="img" aria-label="{$t.weekAria|escape}"></div>
			</div>
			{/if}
		</div>
	</div>

	{if $h.areas}
	<div class="relative border-t border-fin-line overflow-hidden py-3" aria-hidden="true">
		<div class="ticker flex w-max gap-10 whitespace-nowrap fin-kicker text-fin-mute">
			{section name=rep loop=2}{foreach from=$h.areas item=tag}<span class="inline-flex items-center gap-2"><span class="text-fin-em">▲</span>{$tag|escape}</span>{/foreach}{foreach from=$h.areas item=tag}<span class="inline-flex items-center gap-2"><span class="text-fin-cy">◆</span>{$tag|escape}</span>{/foreach}{/section}
		</div>
	</div>
	{/if}
</section>

<!-- 2. SO'NGGI SON -->
<section class="bg-white border-b border-rule">
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 lg:py-14">
		{if $latest}
		<div class="rounded-2xl bg-fin-bg text-white overflow-hidden relative">
			<div class="absolute inset-0 grid-glow opacity-70" aria-hidden="true"></div>
			<div class="relative flex flex-col sm:flex-row sm:items-center gap-5 p-5 sm:p-6">
				<a href="{$latest.url}" class="w-16 sm:w-20 shrink-0 aspect-[3/4] rounded-lg overflow-hidden ring-1 ring-fin-line bg-fin-panel flex items-end {if !$latest.cover}p-2{/if}">
					{if $latest.cover}<img src="{$latest.cover|escape}" alt="" class="w-full h-full object-cover">
					{else}<span class="fin-mono text-2xl font-bold">{$latest.number02|escape}</span>{/if}
				</a>
				<div class="min-w-0 flex-1">
					<p class="fin-kicker text-fin-em">{$t.latestIssue}</p>
					<h2 class="mt-1 text-2xl sm:text-3xl font-extrabold tracking-tight">{$latest.latestLine|escape}</h2>
					<p class="mt-1 text-sm text-fin-mute">{if $latest.date}{$latest.date|escape} · {/if}{$latest.articleCountText|escape} · {$latest.groupCountText|escape}</p>
				</div>
				<div class="flex flex-wrap gap-2 shrink-0">
					<a href="{$latest.url}" class="inline-flex items-center gap-2 rounded-lg bg-fin-em hover:bg-emerald-400 text-fin-bg px-4 py-2.5 text-sm font-bold transition">{$t.fullIssue} <i class="fas fa-arrow-right text-xs"></i></a>
					{if $latest.pdfUrl}<a href="{$latest.pdfUrl}" class="inline-flex items-center gap-2 rounded-lg ring-1 ring-fin-line hover:ring-fin-em hover:text-fin-em px-4 py-2.5 text-sm font-semibold transition"><i class="fas fa-download text-xs"></i>PDF</a>{/if}
				</div>
			</div>
		</div>
		{else}
		<h2 class="text-3xl sm:text-4xl font-extrabold tracking-tight text-ink">{$t.articlesH}</h2>
		{/if}

		{if $latest && $latest.groups}
		<div class="mt-8 space-y-8">
			{foreach from=$latest.groups item=group}
			<div>
				<div class="flex items-center gap-3 rounded-xl bg-emerald-50 ring-1 ring-emerald-100 border-l-4 border-emerald-500 px-4 py-3">
					<span class="h-2.5 w-2.5 rounded-full bg-emerald-500 shrink-0"></span>
					<h3 class="flex-1 text-lg font-bold text-ink leading-snug">{$group.title|default:$t.research|escape}</h3>
					<span class="fin-mono text-xs text-stone whitespace-nowrap">{$group.countText|escape}</span>
				</div>
				<ul class="divide-y divide-rule">
					{foreach from=$group.articles item=a}
					<li>
						<a href="{$a.url}" class="fin-row group grid grid-cols-[1fr_auto] gap-x-6 items-center py-4 px-1 hover:bg-emerald-50/50 transition">
							<span class="min-w-0">
								<span class="block font-semibold leading-snug text-ink group-hover:text-emerald-700 transition">{$a.title|escape}</span>
								<span class="mt-1 block text-sm text-stone line-clamp-1">{$a.authors|escape}</span>
							</span>
							<span class="flex items-center gap-4 shrink-0">
								{if $a.start && $a.end}<span class="hidden sm:inline fin-mono text-sm text-stone">{$t.pp} {$a.start|escape}–{$a.end|escape}</span>{/if}
								<i class="fin-arrow fas fa-arrow-right text-sm text-slate-300 transition"></i>
							</span>
						</a>
					</li>
					{/foreach}
				</ul>
			</div>
			{/foreach}
		</div>
		{else}
			<div class="mt-8 rounded-2xl border border-dashed border-rule p-10 text-center">
				<i class="far fa-folder-open text-3xl text-stone"></i>
				<p class="mt-3 text-stone">{$t.noArticles}</p>
			</div>
		{/if}
	</div>
</section>

<!-- 3. SONLAR -->
<section class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 lg:py-14 w-full">
	<div class="flex items-end justify-between gap-4 mb-8">
		<h2 class="text-3xl sm:text-4xl font-extrabold tracking-tight text-ink">{$t.recentIssues}</h2>
		<a href="{$tiftUrls.archive}" class="inline-flex items-center gap-2 text-sm font-semibold text-terra hover:text-terra-dark whitespace-nowrap">{$t.allIssues} <i class="fas fa-arrow-right text-xs"></i></a>
	</div>

	{if $h.recent}
	<div class="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-5">
		{foreach from=$h.recent item=is}
		<a href="{$is.url}" class="group block">
			<div class="aspect-[3/4] rounded-xl overflow-hidden ring-1 ring-rule shadow-sm group-hover:shadow-xl group-hover:shadow-emerald-500/10 group-hover:-translate-y-1 transition duration-300">
				{if $is.cover}
					<img src="{$is.cover|escape}" alt="№ {$is.number|escape} — {$is.year|escape}" class="w-full h-full object-cover" loading="lazy">
				{else}
					<div class="w-full h-full bg-fin-bg grid-glow p-4 flex flex-col justify-between text-white">
						<span class="fin-kicker text-fin-em">TIFT · {$is.year|escape}</span>
						<div>
							<span class="fin-mono block text-5xl font-bold leading-none">{$is.number02|escape}</span>
							<span class="mt-2 block fin-kicker text-fin-mute">VOL {$is.volume|escape}</span>
						</div>
					</div>
				{/if}
			</div>
			<p class="mt-3 font-semibold text-ink group-hover:text-terra transition">№ {$is.number|escape} · {$is.year|escape}</p>
			<p class="text-sm text-stone fin-mono">{$is.articleCountText|escape}</p>
		</a>
		{/foreach}
	</div>
	{else}
		<div class="rounded-2xl border border-dashed border-rule p-12 text-center text-stone">{$t.noIssues}</div>
	{/if}
</section>

<!-- 4. MUALLIFLARGA -->
<section class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pb-10 lg:pb-14 w-full">
	<div class="rounded-3xl bg-fin-bg text-white p-8 sm:p-12 relative overflow-hidden">
		<div class="absolute inset-0 grid-glow opacity-80" aria-hidden="true"></div>
		<div class="relative grid grid-cols-1 lg:grid-cols-12 gap-10 items-center">
			<div class="lg:col-span-4">
				<p class="fin-kicker text-fin-em">{$t.forAuthors}</p>
				<h2 class="mt-3 text-3xl sm:text-4xl font-extrabold leading-tight">{$t.howPublish}</h2>
				<div class="mt-6 flex flex-wrap gap-3">
					<a href="{$tiftUrls.submit}" class="rounded-lg bg-fin-em hover:bg-emerald-400 text-fin-bg px-5 py-2.5 text-sm font-bold transition">{$t.submit}</a>
					<a href="{$tiftUrls.docs}" class="rounded-lg ring-1 ring-fin-line hover:ring-fin-em hover:text-fin-em px-5 py-2.5 text-sm font-semibold transition">{$t.viewDocs}</a>
				</div>
			</div>
			<ol class="lg:col-span-8 grid grid-cols-1 sm:grid-cols-3 gap-4">
				<li class="fin-card p-5">
					<span class="fin-mono text-sm text-fin-em">STEP_01</span>
					<p class="mt-3 font-semibold">{$t.step1t}</p>
					<p class="mt-1.5 text-sm text-fin-mute leading-relaxed">{$t.step1d}</p>
				</li>
				<li class="fin-card p-5">
					<span class="fin-mono text-sm text-fin-em">STEP_02</span>
					<p class="mt-3 font-semibold">{$t.step2t}</p>
					<p class="mt-1.5 text-sm text-fin-mute leading-relaxed">{$t.step2d}</p>
				</li>
				<li class="fin-card p-5">
					<span class="fin-mono text-sm text-fin-em">STEP_03</span>
					<p class="mt-3 font-semibold">{$t.step3t}</p>
					<p class="mt-1.5 text-sm text-fin-mute leading-relaxed">{$t.step3d}</p>
				</li>
			</ol>
		</div>
	</div>
</section>

<!-- 5. TAHRIRIYAT -->
<section class="bg-white border-t border-rule">
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-10 lg:py-14">
		<div class="flex items-end justify-between gap-4 mb-8">
			<h2 class="text-3xl sm:text-4xl font-extrabold tracking-tight text-ink">{$t.board}</h2>
			{if $h.staff}<a href="{$tiftUrls.board}" class="inline-flex items-center gap-2 text-sm font-semibold text-terra hover:text-terra-dark whitespace-nowrap">{$t.boardAll} <i class="fas fa-arrow-right text-xs"></i></a>{/if}
		</div>
		{if $h.staff}
		<ul class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
			{foreach from=$h.staff item=m}
			<li class="flex items-center gap-4 rounded-xl ring-1 ring-rule p-4 hover:ring-emerald-300 transition">
				{if $m.photo}
					<img src="{$m.photo|escape}" alt="{$m.name|escape}" class="h-12 w-12 rounded-lg object-cover shrink-0" loading="lazy">
				{else}
					<span class="h-12 w-12 shrink-0 rounded-lg bg-fin-bg text-fin-em flex items-center justify-center fin-mono font-bold">{$m.initial|escape}</span>
				{/if}
				<div class="min-w-0">
					<p class="font-semibold text-ink leading-snug">{$m.name|escape}</p>
					<p class="text-sm text-stone">{$m.position|escape}</p>
				</div>
			</li>
			{/foreach}
		</ul>
		{else}
			<p class="text-stone">{$t.boardForming}</p>
		{/if}
	</div>
</section>

{literal}
<script>
(function () {
	var el = document.getElementById('finWeekBars');
	if (!el) return;
	var vals = (el.dataset.values || '').split(',').map(Number);
	var labels = (el.dataset.labels || '').split(',');
	var max = Math.max.apply(null, vals.concat([1]));
	vals.forEach(function (v, i) {
		var bar = document.createElement('div');
		bar.className = 'flex-1 rounded-sm ' + (i === vals.length - 1 ? 'bg-fin-em' : 'bg-fin-line');
		bar.style.height = Math.max(6, Math.round(v / max * 100)) + '%';
		bar.title = (labels[i] || '') + ': ' + v;
		el.appendChild(bar);
	});
})();
</script>
{/literal}
{/if}

{call_hook name="Templates::Index::journal"}

{include file="frontend/components/footer.tpl"}
