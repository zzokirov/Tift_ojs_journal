{**
 * TIFT mavzusi: maqola sahifasi (journal.tift.uz dagi article_detail.html).
 * Google Scholar meta teglari OJS'ning o'zi tomonidan (load_header orqali) qo'shiladi.
 *}
{assign var=ar value=$tiftArticle}
{include file="frontend/components/header.tpl" pageTitleTranslated=$ar.title}

{literal}
<style>
	.ad-card { background: var(--surface); border: 1px solid var(--line); border-radius: 1.25rem; }
	.ad-label { font-family: Inter, sans-serif; font-size: .7rem; font-weight: 700; letter-spacing: .12em; text-transform: uppercase; color: var(--muted); }
	.ad-accent { color: var(--accent); }
	.ad-btn { display: inline-flex; align-items: center; justify-content: center; gap: .5rem; font-weight: 600; font-size: .875rem; padding: .7rem 1.25rem; border-radius: .875rem; transition: background-color .2s, color .2s, border-color .2s, box-shadow .2s; }
	.ad-btn-primary { background: var(--accent); color: #fff; }
	.ad-btn-primary:hover { background: var(--accent-dark); box-shadow: 0 8px 24px -8px var(--accent); }
	.ad-btn-ghost { background: var(--surface); color: var(--hero-ink); border: 1px solid var(--line); }
	.ad-btn-ghost:hover { border-color: var(--accent); color: var(--accent); }
	.ad-chip { display: inline-flex; align-items: center; gap: .4rem; padding: .3rem .75rem; border-radius: 999px; font-size: .75rem; font-weight: 600; background: var(--accent-soft); color: var(--accent-dark); border: 1px solid var(--accent-line); }
	.ad-chip-plain { background: var(--surface); color: var(--muted); border-color: var(--line); }
	.ad-abstract { font-size: 1.02rem; line-height: 1.8; color: #334155; text-align: justify; text-justify: inter-word; hyphens: auto; }
	.ad-abstract p { margin: 0 0 .75rem; }
	.ad-icon-btn { width: 2rem; height: 2rem; border-radius: .6rem; display: inline-flex; align-items: center; justify-content: center; font-size: .75rem; color: var(--muted); border: 1px solid var(--line); background: var(--surface); transition: color .2s, border-color .2s; }
	.ad-icon-btn:hover { color: var(--accent); border-color: var(--accent); }
	.ad-link:hover { color: var(--accent); }
	.ad-meta dt { font-size: .75rem; color: var(--muted); }
	.ad-meta dd { font-size: .8rem; font-weight: 600; color: var(--hero-ink); text-align: right; }
</style>
{/literal}

<div class="site-container pt-6 pb-10 lg:pt-8 lg:pb-14">
	<div class="grid grid-cols-1 lg:grid-cols-[minmax(0,1fr)_300px] gap-8 lg:gap-12">
		<div class="min-w-0">
			<nav aria-label="breadcrumb" class="flex flex-wrap items-center gap-2 text-xs mb-4" style="color:var(--muted);">
				<a href="{$tiftUrls.home}" class="ad-link transition-colors">{$tiftJournalTitle|escape}</a>
				{if $ar.issue}
					<i class="fas fa-chevron-right text-[8px] opacity-60"></i>
					<a href="{$ar.issue.url}" class="ad-link transition-colors">{$ar.issue.volIssue|escape}</a>
				{/if}
			</nav>

			<div class="flex flex-wrap gap-2 mb-4">
				{if $ar.section}<span class="ad-chip">{$ar.section|escape}</span>{/if}
				{if $ar.issue}
					<span class="ad-chip ad-chip-plain">{$ar.issue.volIssueYear|escape}{if $ar.pagesS} · {$ar.pagesS|escape}{/if}</span>
				{/if}
			</div>

			<h1 class="font-serif font-bold mb-4" style="color:var(--hero-ink);{if $ar.isUpper}font-size:clamp(1.2rem,1.9vw,1.65rem);line-height:1.3;letter-spacing:.01em;{else}font-size:clamp(1.4rem,2.3vw,2.05rem);line-height:1.25;{/if}">{$ar.title|escape}</h1>

			<p class="text-base font-medium" style="color:var(--hero-ink);">{$ar.authors|default:$t.noAuthor|escape}</p>
			{if $ar.institution}<p class="text-sm mt-1" style="color:var(--muted);">{$ar.institution|escape}</p>{/if}

			<div class="mt-6 pt-6 space-y-8" style="border-top:1px solid var(--line);">

				<section>
					<h2 class="ad-label mb-3">{$t.abstract}</h2>
					<div class="ad-abstract" style="word-break:break-word;">{if $ar.abstract}{$ar.abstract|strip_unsafe_html}{else}—{/if}</div>
				</section>

				{if $ar.keywords}
				<section>
					<h2 class="ad-label mb-3">{$t.keywords}</h2>
					<div class="flex flex-wrap gap-2">
						{foreach from=$ar.keywords item=kw}<span class="ad-chip">{$kw|escape}</span>{/foreach}
					</div>
				</section>
				{/if}

				{if $ar.pdfUrl}
				<section class="ad-card p-5 sm:p-6">
					<div class="flex flex-wrap items-center gap-3">
						<a href="{$ar.pdfUrl}" class="ad-btn ad-btn-primary"><i class="fas fa-download"></i> {$t.downloadArticle} (PDF)</a>
						<a href="{$ar.viewUrl}" target="_blank" rel="noopener" class="ad-btn ad-btn-ghost"><i class="far fa-eye"></i> {$t.openBrowser}</a>
					</div>
				</section>
				{/if}

				<section id="citation" class="ad-card p-5 sm:p-6 scroll-mt-24">
					<div class="flex flex-wrap items-center justify-between gap-3 mb-4">
						<h2 class="font-bold" style="color:var(--hero-ink);font-size:1.05rem;">{$t.cite}</h2>
						<div class="flex items-center gap-2">
							<label for="citationFormatSelect" class="text-xs" style="color:var(--muted);">{$t.format}</label>
							<select id="citationFormatSelect" onchange="updateCitationDisplay()" class="rounded-lg px-3 py-1.5 text-xs font-semibold cursor-pointer bg-white" style="border:1px solid var(--line);color:var(--hero-ink);">
								<option value="apa" selected>APA</option>
								<option value="mla">MLA</option>
								<option value="chicago">Chicago</option>
								<option value="harvard">Harvard</option>
								<option value="ieee">IEEE</option>
								<option value="bibtex">BibTeX</option>
							</select>
						</div>
					</div>
					<div class="rounded-xl p-4" style="background:var(--accent-soft);border:1px solid var(--accent-line);">
						<pre id="citationTextDisplay" class="text-sm leading-relaxed whitespace-pre-wrap break-words" style="color:#334155;font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;"></pre>
					</div>
					<div class="mt-3 flex justify-end">
						<button type="button" id="copyCitationBtn" onclick="copyCitation()" class="ad-btn ad-btn-primary" style="padding:.5rem 1rem;font-size:.8rem;">
							<i class="fas fa-copy text-xs"></i> {$t.copy}
						</button>
					</div>
				</section>

				{call_hook name="Templates::Article::Main"}
			</div>
		</div>

		<aside class="space-y-5 self-start">
			<div class="ad-card p-4 shadow-sm">
				<div class="grid grid-cols-3 gap-2 text-center mb-2">
					<div>
						<div class="text-lg font-bold" style="color:var(--hero-ink);">{$ar.views}</div>
						<div class="text-[11px]" style="color:var(--muted);">{$t.views}</div>
					</div>
					<div style="border-left:1px solid var(--line);border-right:1px solid var(--line);">
						<div class="text-lg font-bold" style="color:var(--hero-ink);">{$ar.downloads}</div>
						<div class="text-[11px]" style="color:var(--muted);">{$t.downloads}</div>
					</div>
					<div>
						<div class="text-lg font-bold" style="color:var(--hero-ink);">{if $ar.start}{$ar.start|escape}–{$ar.end|escape}{else}—{/if}</div>
						<div class="text-[11px]" style="color:var(--muted);">{$t.pages}</div>
					</div>
				</div>
				{if $ar.issue}
				<a href="{$ar.issue.url}" class="group mt-4 flex items-center gap-3 pt-4" style="border-top:1px solid var(--line);">
					<span class="w-11 shrink-0 aspect-[3/4] overflow-hidden" style="border:1px solid var(--line);background:var(--accent-soft);">
						{if $ar.issue.cover}<img src="{$ar.issue.cover|escape}" alt="" class="w-full h-full object-cover" loading="lazy">
						{else}<span class="w-full h-full flex items-center justify-center font-serif font-bold ad-accent">{$ar.issue.number|escape}</span>{/if}
					</span>
					<span class="min-w-0">
						<span class="block text-sm font-semibold ad-link transition-colors" style="color:var(--hero-ink);">{$ar.issue.volIssueYear|escape}</span>
						<span class="block text-xs" style="color:var(--muted);">{if $ar.published}{$t.published}: {$ar.published|escape}{else}{$t.viewIssue}{/if} <i class="fas fa-arrow-right text-[9px] ml-0.5 group-hover:translate-x-0.5 transition-transform"></i></span>
					</span>
				</a>
				{elseif $ar.published}
				<p class="text-xs text-center" style="color:var(--muted);"><i class="far fa-calendar mr-1 ad-accent"></i>{$t.published}: {$ar.published|escape}</p>
				{/if}

				<div class="mt-4 pt-4 flex items-center justify-between gap-2" style="border-top:1px solid var(--line);">
					<span class="ad-label">{$t.share}</span>
					<div class="flex items-center gap-1.5">
						<a class="ad-icon-btn" target="_blank" rel="noopener" title="Telegram" aria-label="Telegram" href="https://t.me/share/url?url={$ar.shareUrl|escape:'url'}&amp;text={$ar.title|truncate:120:"…"|escape:'url'}"><i class="fab fa-telegram-plane"></i></a>
						<a class="ad-icon-btn" target="_blank" rel="noopener" title="Facebook" aria-label="Facebook" href="https://www.facebook.com/sharer/sharer.php?u={$ar.shareUrl|escape:'url'}"><i class="fab fa-facebook-f"></i></a>
						<a class="ad-icon-btn" target="_blank" rel="noopener" title="LinkedIn" aria-label="LinkedIn" href="https://www.linkedin.com/sharing/share-offsite/?url={$ar.shareUrl|escape:'url'}"><i class="fab fa-linkedin-in"></i></a>
						<button type="button" class="ad-icon-btn" id="copyLinkBtn" title="{$t.copyLink|escape}" aria-label="{$t.copyLink|escape}"><i class="fas fa-link"></i></button>
					</div>
				</div>
			</div>

			<div class="ad-card p-5">
				<h3 class="ad-label mb-3">{$t.articleDetails}</h3>
				<dl class="ad-meta divide-y" style="border-color:var(--line);">
					{if $ar.section}
					<div class="flex justify-between gap-3 py-2.5" style="border-color:var(--line);"><dt>{$t.category}</dt><dd>{$ar.section|escape}</dd></div>
					{/if}
					{if $ar.issue}
					<div class="flex justify-between gap-3 py-2.5" style="border-color:var(--line);"><dt>{$t.journalIssue}</dt><dd><a href="{$ar.issue.url}" class="ad-link transition-colors">{$ar.issue.volIssue|escape}</a></dd></div>
					<div class="flex justify-between gap-3 py-2.5" style="border-color:var(--line);"><dt>{$t.year}</dt><dd>{$ar.issue.year|escape}</dd></div>
					{/if}
					{if $ar.start}
					<div class="flex justify-between gap-3 py-2.5" style="border-color:var(--line);"><dt>{$t.pages}</dt><dd>{$ar.start|escape}–{$ar.end|escape}</dd></div>
					{/if}
					{if $ar.published}
					<div class="flex justify-between gap-3 py-2.5" style="border-color:var(--line);"><dt>{$t.published}</dt><dd>{$ar.published|escape}</dd></div>
					{/if}
					{if $tiftIssn}
					<div class="flex justify-between gap-3 py-2.5" style="border-color:var(--line);"><dt>ISSN</dt><dd>{$tiftIssn|escape}</dd></div>
					{/if}
				</dl>
			</div>

			<div class="ad-card p-5">
				<h3 class="ad-label mb-3">{$t.author}</h3>
				<div class="flex items-start gap-3">
					<div class="w-10 h-10 rounded-full flex items-center justify-center font-bold flex-shrink-0 text-white" style="background:var(--accent);">{$ar.initial|escape}</div>
					<div class="min-w-0">
						<div class="font-semibold text-sm" style="color:var(--hero-ink);">{$ar.authors|default:$t.author|escape}</div>
						{if $ar.institution}<div class="text-xs mt-1" style="color:var(--muted);">{$ar.institution|escape}</div>{/if}
					</div>
				</div>
			</div>

			<a href="{$tiftUrls.home}" class="ad-btn ad-btn-ghost w-full"><i class="fas fa-arrow-left text-xs"></i> {$t.backHome}</a>
		</aside>
	</div>
</div>

{call_hook name="Templates::Article::Footer::PageFooter"}

<script>
	window.TIFT_CITE = {$ar.citeJson nofilter};
	window.TIFT_COPY = {ldelim}copy: "{$t.copy|escape:'javascript'}", copied: "{$t.copied|escape:'javascript'}"{rdelim};
</script>
{literal}
<script>
(function () {
	var a = window.TIFT_CITE || {};
	function fmt(format) {
		switch (format) {
			case 'apa': return a.authors + ' (' + a.year + '). ' + a.title + '. ' + a.journal + ', ' + a.volume + '(' + a.number + '), S. ' + a.pages + '.';
			case 'mla': return a.authors + '. "' + a.title + '." ' + a.journal + ', vol. ' + a.volume + ', no. ' + a.number + ', ' + a.year + ', pp. ' + a.pages + '.';
			case 'chicago': return a.authors + '. "' + a.title + '." ' + a.journal + ' ' + a.volume + ', no. ' + a.number + ' (' + a.year + '): ' + a.pages + '.';
			case 'harvard': return a.authors + ', ' + a.year + '. ' + a.title + '. ' + a.journal + ', ' + a.volume + '(' + a.number + '), pp.' + a.pages + '.';
			case 'ieee': return a.authors + ', "' + a.title + '," ' + a.journal + ', vol. ' + a.volume + ', no. ' + a.number + ', pp. ' + a.pages + ', ' + a.year + '.';
			case 'bibtex': return '@article{tift_' + a.pk + ',\n  title={' + a.title + '},\n  author={' + a.authors + '},\n  journal={' + a.journal + '},\n  volume={' + a.volume + '},\n  number={' + a.number + '},\n  pages={' + a.pages + '},\n  year={' + a.year + '}\n}';
			default: return a.authors + ' (' + a.year + '). ' + a.title + '. ' + a.journal + ', ' + a.volume + '(' + a.number + ').';
		}
	}
	window.updateCitationDisplay = function () {
		var s = document.getElementById('citationFormatSelect');
		var el = document.getElementById('citationTextDisplay');
		if (s && el) el.textContent = fmt(s.value);
	};
	window.copyCitation = function () {
		var el = document.getElementById('citationTextDisplay');
		if (!el) return;
		navigator.clipboard.writeText(el.textContent).then(function () {
			var btn = document.getElementById('copyCitationBtn');
			if (!btn) return;
			btn.innerHTML = '<i class="fas fa-check text-xs"></i> ' + window.TIFT_COPY.copied;
			setTimeout(function () { btn.innerHTML = '<i class="fas fa-copy text-xs"></i> ' + window.TIFT_COPY.copy; }, 2000);
		});
	};
	var link = document.getElementById('copyLinkBtn');
	if (link) link.addEventListener('click', function () {
		navigator.clipboard.writeText(window.location.href).then(function () {
			var i = link.querySelector('i'); i.className = 'fas fa-check';
			setTimeout(function () { i.className = 'fas fa-link'; }, 1600);
		});
	});
	window.updateCitationDisplay();
})();
</script>
{/literal}

{include file="frontend/components/footer.tpl"}
