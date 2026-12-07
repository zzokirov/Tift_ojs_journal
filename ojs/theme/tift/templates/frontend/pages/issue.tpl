{**
 * TIFT mavzusi: son sahifasi (Moliya: journal/issue_detail.html, Arxitektura: themes/arch/issue_detail.html).
 *}
{assign var=is value=$tiftIssue}
{if $is}{assign var=pageTitleText value=$is.issueTitle}{else}{assign var=pageTitleText value=$t.archive}{/if}
{include file="frontend/components/header.tpl" pageTitleTranslated=$pageTitleText}

{if !$is}
	<div class="site-container py-16 text-center text-stone">{$t.noIssues}</div>

{elseif $tiftVariant == 'arch'}
{literal}
<style>
	.arch-smallcaps { font-family: Inter, sans-serif; font-size: .68rem; font-weight: 700; letter-spacing: .18em; text-transform: uppercase; }
	.arch-sheet { background-color: #fbf9f5; background-image: linear-gradient(rgba(28,27,25,.05) 1px, transparent 1px), linear-gradient(90deg, rgba(28,27,25,.05) 1px, transparent 1px); background-size: 14px 14px; }
	.arch-toc { counter-reset: toc; }
	.arch-toc-item { counter-increment: toc; }
	.arch-toc-num::before { content: counter(toc, decimal-leading-zero); }
</style>
{/literal}
<section class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-8 pb-12 w-full grid grid-cols-1 lg:grid-cols-[240px_1fr] gap-8 lg:gap-14">
	<aside class="lg:sticky lg:top-24 self-start">
		<a href="{$tiftUrls.archive}" class="inline-flex items-center gap-1.5 text-sm text-stone hover:text-terra transition"><i class="fas fa-arrow-left text-xs"></i>{$t.archive}</a>
		<div class="mt-4 flex lg:block gap-5 items-start">
			<div class="w-24 lg:w-full shrink-0 aspect-[210/297] ring-1 ring-rule overflow-hidden bg-white">
				{if $is.cover}<img src="{$is.cover|escape}" alt="№ {$is.number|escape} — {$is.year|escape}" class="w-full h-full object-cover">
				{else}<div class="w-full h-full arch-sheet flex items-center justify-center font-serif font-bold text-ink" style="font-size:3.5rem;">{$is.number|escape}</div>{/if}
			</div>
			<div class="lg:mt-5 min-w-0">
				<p class="arch-smallcaps text-terra">{$tiftJournalTitle|escape}</p>
				<h1 class="mt-1 font-serif text-3xl font-bold text-ink leading-tight">№{$is.number|escape} · {$is.year|escape}</h1>
				<p class="mt-1 text-sm text-stone">{$is.volOnly|escape} · {$is.articleCountText|escape}</p>
				{if $is.title}<p class="mt-2 text-sm text-ink">{$is.title|escape}</p>{/if}
				{if $is.pdfUrl}
				<a href="{$is.pdfUrl}" class="mt-4 inline-flex items-center gap-2 bg-ink hover:bg-terra text-paper px-4 py-2.5 text-sm font-semibold transition">
					<i class="fas fa-download text-xs"></i>{$t.downloadIssue}
				</a>
				{/if}
			</div>
		</div>
	</aside>

	<div class="min-w-0 arch-toc">
		{if $is.groups}
			{foreach from=$is.groups item=group name=groups}
			<div class="{if !$smarty.foreach.groups.first}mt-10{/if}">
				<h2 class="arch-smallcaps text-stone pb-3 border-b-2 border-ink">{$group.title|default:$t.research|escape}</h2>
				<ol>
					{foreach from=$group.articles item=a}
					<li class="border-b border-rule arch-toc-item grid grid-cols-[2.5rem_1fr] sm:grid-cols-[3.25rem_1fr_auto] gap-x-4 py-5">
						<span class="font-serif text-2xl sm:text-3xl font-bold text-rule leading-none pt-1 arch-toc-num" aria-hidden="true"></span>
						<div class="min-w-0">
							<a href="{$a.url}" class="block font-serif text-lg font-semibold leading-snug text-ink hover:text-terra transition">{$a.title|escape}</a>
							<p class="mt-1.5 text-sm text-stone">{$a.authors|escape}</p>
							<p class="mt-2 flex flex-wrap gap-x-4 gap-y-1 text-sm">
								<a href="{$a.url}" class="font-semibold text-terra hover:underline underline-offset-4">{$t.read}</a>
								{if $a.pdfUrl}<a href="{$a.pdfUrl}" class="text-stone hover:text-terra">PDF <i class="fas fa-arrow-down text-[10px]"></i></a>{/if}
							</p>
						</div>
						{if $a.start && $a.end}
						<span class="col-start-2 sm:col-start-3 mt-1 text-sm text-stone whitespace-nowrap font-mono">{$a.start|escape}–{$a.end|escape}</span>
						{/if}
					</li>
					{/foreach}
				</ol>
			</div>
			{/foreach}
		{else}
			<p class="py-12 text-stone">{$t.noArticles}</p>
		{/if}
	</div>
</section>

{else}
{* Moliya: umumiy journal/issue_detail.html *}
<div class="site-container pt-6 sm:pt-8">
	<a href="{$tiftUrls.archive}" class="inline-flex items-center gap-1.5 text-sm text-gray-500 hover:text-gray-900 transition">
		<i class="fas fa-arrow-left text-xs"></i>{$t.archive}
	</a>
	<div class="mt-2 flex flex-wrap items-baseline gap-x-4 gap-y-1">
		<h1 class="text-2xl sm:text-3xl font-bold text-gray-900 tracking-tight">{$is.issueTitle|escape}</h1>
		<span class="text-sm text-gray-500">{$is.articleCountText|escape}</span>
	</div>
</div>

<div class="site-container py-6">
	{if $is.groups}
		{foreach from=$is.groups item=group}
			<div class="mb-10 last:mb-0">
				<div class="bg-[#122336] text-white font-bold py-3 px-6 rounded-t-xl text-center text-sm sm:text-base tracking-wide flex items-center justify-center shadow-sm">
					<span class="font-extrabold uppercase sm:normal-case">{$group.title|default:$t.research|escape}</span>
				</div>
				<div class="bg-white rounded-b-xl border border-gray-200 shadow-sm overflow-hidden">
					<div class="overflow-x-auto">
						<table class="w-full text-left border-collapse min-w-[700px]">
							<thead>
								<tr class="border-b border-gray-200 bg-white text-[11px] font-black text-gray-500 uppercase tracking-wider">
									<th scope="col" class="py-4 px-6 w-1/2">{$t.colTitle}</th>
									<th scope="col" class="py-4 px-6 w-1/3">{$t.colAuthors}</th>
									<th scope="col" class="py-4 px-6 text-center whitespace-nowrap">{$t.colDownload}</th>
								</tr>
							</thead>
							<tbody class="divide-y divide-gray-100">
								{foreach from=$group.articles item=a}
									<tr class="hover:bg-blue-50/40 transition-colors duration-150">
										<td class="py-4 px-6 align-middle">
											<a href="{$a.url}" class="font-bold text-gray-900 hover:text-blue-700 transition leading-snug block text-xs sm:text-sm uppercase tracking-tight">{$a.title|escape}</a>
											{if $a.betlar}
												<span class="inline-flex items-center gap-1 text-[11px] text-gray-500 mt-1 font-semibold">
													<i class="fas fa-file-alt text-gray-400 text-[10px]"></i>
													{$a.betlar|escape}
												</span>
											{/if}
										</td>
										<td class="py-4 px-6 align-middle text-xs text-gray-700 font-medium leading-relaxed">{$a.authors|escape}</td>
										<td class="py-4 px-6 align-middle text-center whitespace-nowrap">
											<div class="inline-flex items-center gap-2 justify-center">
												{if $a.pdfUrl}
													<a href="{$a.pdfUrl}" class="inline-flex items-center justify-center gap-1.5 bg-[#00b074] hover:bg-[#009663] text-white text-xs font-bold px-4 py-2 rounded-lg transition shadow-sm hover:shadow" title="{$t.pdfDownload|escape}" download>
														<span>{$t.download}</span>
													</a>
												{/if}
												<a href="{$a.url}" class="inline-flex items-center justify-center gap-1.5 bg-[#132337] hover:bg-[#1e3450] text-white text-xs font-bold px-4 py-2 rounded-lg transition shadow-sm hover:shadow" title="{$t.more|escape}">
													<span>{$t.open}</span>
												</a>
											</div>
										</td>
									</tr>
								{/foreach}
							</tbody>
						</table>
					</div>
				</div>
			</div>
		{/foreach}
	{else}
		<div class="bg-white rounded-2xl border-2 border-dashed border-gray-200 p-16 text-center">
			<i class="fas fa-file-alt text-5xl text-gray-300 mb-4 block"></i>
			<h3 class="text-gray-500 font-semibold text-lg mb-2">{$t.noArticlesT}</h3>
			<p class="text-gray-400 text-sm">{$t.noArticlesD}</p>
		</div>
	{/if}

	{if $is.pdfUrl}
	<div class="mt-12 pt-8 border-t border-gray-200">
		<div class="bg-gradient-to-r from-navy-900 to-blue-900 text-white rounded-2xl p-6 sm:p-8 flex flex-col sm:flex-row items-center justify-between gap-6 shadow-lg">
			<div>
				<span class="inline-flex items-center gap-1.5 bg-blue-500/30 text-blue-200 text-xs font-semibold px-3 py-1 rounded-full mb-2">
					<i class="fas fa-book-open"></i> {$t.fullPub}
				</span>
				<h3 class="text-xl sm:text-2xl font-black text-white">{$is.fullIssueOf|escape}</h3>
				<p class="text-xs sm:text-sm text-gray-300 mt-1 max-w-xl">{$t.fullPubDesc}</p>
			</div>
			<div class="flex-shrink-0 w-full sm:w-auto">
				<a href="{$is.pdfUrl}" class="w-full sm:w-auto inline-flex items-center justify-center gap-2.5 bg-blue-600 hover:bg-blue-500 text-white px-7 py-3.5 rounded-xl text-sm font-bold transition shadow-lg hover:shadow-xl hover:scale-105 active:scale-95">
					<i class="fas fa-file-download text-base"></i>
					<span>{$t.fullIssuePdf}</span>
				</a>
			</div>
		</div>
	</div>
	{/if}

	<div class="mt-8 flex items-center justify-between">
		<a href="{$tiftUrls.archive}" class="inline-flex items-center gap-2 bg-gray-100 hover:bg-gray-200 text-gray-700 px-5 py-3 rounded-xl text-sm font-medium transition-colors">
			<i class="fas fa-arrow-left text-xs"></i>
			{$t.backArchive}
		</a>
	</div>
</div>
{/if}

{include file="frontend/components/footer.tpl"}
