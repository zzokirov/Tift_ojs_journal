{**
 * TIFT mavzusi: arxiv (Moliya: templates/archive.html, Arxitektura: themes/arch/archive.html).
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$t.archive}
{assign var=ar value=$tiftArchive}

{if $tiftVariant == 'arch'}
{literal}
<style>
	.arch-smallcaps { font-family: Inter, sans-serif; font-size: .68rem; font-weight: 700; letter-spacing: .18em; text-transform: uppercase; }
	.arch-sheet { background-color: #fbf9f5; background-image: linear-gradient(rgba(28,27,25,.05) 1px, transparent 1px), linear-gradient(90deg, rgba(28,27,25,.05) 1px, transparent 1px); background-size: 14px 14px; }
</style>
{/literal}
<section class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-8 pb-12 w-full">
	<div class="flex flex-wrap items-end justify-between gap-3 border-b-2 border-ink pb-4">
		<div>
			<p class="arch-smallcaps text-terra">{$tiftJournalTitle|escape}</p>
			<h1 class="mt-1 font-serif text-3xl sm:text-4xl font-bold text-ink">{$t.archive}</h1>
		</div>
		<p class="text-sm text-stone">{$ar.countText|escape}</p>
	</div>

	{if $ar.issues}
	<ol>
		{foreach from=$ar.issues item=is}
		{if $is.newYear}
		<li class="pt-6 pb-2"><span class="arch-smallcaps text-stone">{$is.year|escape}</span></li>
		{/if}
		<li class="border-b border-rule">
			<a href="{$is.url}" class="group grid grid-cols-[3.25rem_1fr_auto] sm:grid-cols-[3.25rem_4.5rem_1fr_auto] items-center gap-4 sm:gap-6 py-4">
				<span class="font-serif text-4xl font-bold leading-none text-rule group-hover:text-terra transition">{$is.number|escape}</span>
				<span class="hidden sm:block w-[4.5rem] aspect-[210/297] ring-1 ring-rule overflow-hidden bg-white">
					{if $is.cover}<img src="{$is.cover|escape}" alt="" class="w-full h-full object-cover" loading="lazy">
					{else}<span class="block w-full h-full arch-sheet"></span>{/if}
				</span>
				<span class="min-w-0">
					<span class="block font-serif text-lg sm:text-xl font-semibold text-ink group-hover:text-terra transition">{$is.archLine|escape}{if $is.title} — {$is.title|escape}{/if}</span>
					<span class="mt-1 block text-sm text-stone">{if $is.date}{$is.date|escape} · {/if}{$is.articleCountText|escape}</span>
				</span>
				<i class="fas fa-arrow-right text-sm text-stone group-hover:text-terra group-hover:translate-x-1 transition"></i>
			</a>
		</li>
		{/foreach}
	</ol>
	{else}
		<p class="py-12 text-stone">{$t.noIssues}</p>
	{/if}
</section>

{else}
{* Moliya: umumiy archive.html *}
<div class="site-container pt-6 sm:pt-8">
	<div class="mt-2 flex flex-wrap items-baseline gap-x-4 gap-y-1">
		<h1 class="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">{$t.archive}</h1>
		<span class="text-sm text-gray-500">{$ar.countAvailText|escape}</span>
	</div>
</div>

<div class="site-container py-6">
	{if $ar.issues}
		<div class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 xl:grid-cols-6 gap-3.5 sm:gap-4">
			{foreach from=$ar.issues item=is}
				<a href="{$is.url}" class="bg-white rounded-2xl border border-gray-200 shadow-sm hover:shadow-xl transition-all duration-300 overflow-hidden group block hover:-translate-y-1.5">
					<div class="h-1.5 {if $tiftIsMoliya}bg-gradient-to-r from-emerald-600 to-teal-400{else}bg-gradient-to-r from-blue-700 to-indigo-500{/if}"></div>
					<div class="p-2.5 sm:p-3">
						<div class="relative w-full rounded-lg overflow-hidden bg-gray-100 shadow-xs mb-2.5 border border-gray-100" style="aspect-ratio: 3 / 4;">
							{if $is.cover}
								<img src="{$is.cover|escape}" alt="{$is.issueTitle|escape}" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500">
							{else}
								<div class="w-full h-full p-5 text-white flex flex-col justify-between relative overflow-hidden {if $tiftIsMoliya}bg-gradient-to-br from-[#122336] via-[#0d2a24] to-[#044e3d]{else}bg-gradient-to-br from-[#0f172a] via-[#1e293b] to-[#1e3a8a]{/if}">
									<div class="relative z-10">
										<div class="flex items-center gap-2 mb-3">
											<span class="text-xs font-black tracking-widest uppercase bg-white/15 px-2 py-0.5 rounded">TIFT</span>
										</div>
										<h4 class="text-sm font-black leading-snug tracking-tight text-white/95">{$tiftJournalTitle|escape}</h4>
									</div>
									<div class="relative z-10 border-t border-white/20 pt-3">
										<div class="text-xl font-black text-white">{$is.number|escape}-son</div>
										<div class="text-xs text-white/80 font-semibold">{$is.year|escape} yil</div>
									</div>
									<i class="fas fa-book-open absolute -bottom-4 -right-4 text-7xl text-white/5 pointer-events-none"></i>
								</div>
							{/if}

							<div class="absolute inset-0 bg-gradient-to-t from-black/75 via-black/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-300 flex items-end p-4">
								<span class="text-white text-xs font-bold flex items-center gap-2 bg-white/20 backdrop-blur-md px-3 py-1.5 rounded-lg border border-white/30">
									<i class="fas fa-book-open text-emerald-300 text-xs"></i>
									<span>{$t.viewIssue}</span>
								</span>
							</div>

							<span class="absolute top-2.5 right-2.5 bg-navy-950/85 backdrop-blur-md text-white text-[11px] font-black px-2.5 py-1 rounded-lg shadow-md border border-white/10">{$is.year|escape}</span>
						</div>

						<div class="space-y-0.5">
							<h3 class="font-bold text-navy-900 text-xs sm:text-sm leading-snug group-hover:text-blue-700 transition-colors">{$is.number|escape}-son | {$is.year|escape} yil</h3>
							<p class="text-[11px] text-gray-500 flex items-center gap-1">
								<i class="fas fa-file-alt text-gray-400 text-[10px]"></i>
								<span>{$is.articleCountText|escape}</span>
							</p>
						</div>

						<div class="mt-2.5 pt-2 border-t border-gray-100 flex items-center justify-between text-[11px]">
							<span class="font-bold {if $tiftIsMoliya}text-emerald-600 group-hover:text-emerald-700{else}text-blue-600 group-hover:text-blue-700{/if} flex items-center gap-1 group-hover:gap-1.5 transition-all">
								<span>{$t.openShort}</span>
								<i class="fas fa-arrow-right text-[9px]"></i>
							</span>
							<span class="text-gray-400 text-[10px]">
								<i class="fas fa-calendar-alt text-[9px] mr-0.5"></i>{$is.year|escape}
							</span>
						</div>
					</div>
				</a>
			{/foreach}
		</div>
	{else}
		<div class="bg-white rounded-2xl border-2 border-dashed border-gray-200 p-16 text-center">
			<i class="fas fa-archive text-5xl text-gray-300 mb-4 block"></i>
			<h3 class="text-gray-500 font-semibold text-lg mb-2">{$t.noArchives}</h3>
			<p class="text-gray-400 text-sm">{$t.noArchivesDesc}</p>
		</div>
	{/if}
</div>
{/if}

{include file="frontend/components/footer.tpl"}
