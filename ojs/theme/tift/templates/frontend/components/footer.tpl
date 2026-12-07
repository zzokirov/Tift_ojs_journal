{**
 * TIFT mavzusi: umumiy footer (journal.tift.uz dagi themes/{finance,arch}/footer.html).
 *}
{assign var=tv value=$tiftVariant|default:'finance'}
{if !$tiftCustom}
		</div><!-- pkp_structure_main -->
	</div>
{/if}
</main>

{if $currentContext}
{if $tv == 'arch'}
<footer id="contact-section" class="bg-ink text-paper mt-auto">
{else}
<footer id="contact-section" class="bg-white text-ink mt-auto border-t border-rule">
{/if}
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-14">
		<div class="grid grid-cols-1 lg:grid-cols-12 gap-10">
			<div class="lg:col-span-5">
				<div class="flex items-center gap-3">
					<img src="{$tiftAssets}/images/tift.png" alt="TIFT" class="h-10 w-10 rounded-xl bg-white p-1{if $tv != 'arch'} ring-1 ring-rule{/if}">
					<p class="{if $tv == 'arch'}font-serif text-2xl font-bold leading-tight{else}text-2xl font-bold tracking-tight leading-tight{/if}">{$tiftJournalTitle|escape}</p>
				</div>
				<p class="mt-4 text-sm {if $tv == 'arch'}text-paper/60{else}text-stone{/if} leading-relaxed max-w-md">{$t.university}</p>
				<a href="{$tiftUrls.submit}" class="mt-6 inline-flex items-center gap-2 rounded-full bg-terra hover:bg-terra-dark text-white px-5 py-2.5 text-sm font-semibold transition">
					<i class="fas fa-paper-plane text-xs"></i>{$t.submit}
				</a>
			</div>

			{if $tv == 'arch'}
				{assign var=fHead value="font-semibold text-paper mb-4"}
				{assign var=fList value="space-y-2.5 text-paper/60"}
				{assign var=fLink value="hover:text-paper transition"}
				{assign var=fIcon value="text-terra-light/70"}
			{else}
				{assign var=fHead value="font-semibold text-ink mb-4"}
				{assign var=fList value="space-y-2.5 text-stone"}
				{assign var=fLink value="hover:text-terra transition"}
				{assign var=fIcon value="text-terra"}
			{/if}
			<div class="lg:col-span-7 grid grid-cols-1 sm:grid-cols-3 gap-8 text-sm">
				<div>
					<p class="{$fHead}">{$t.journal}</p>
					<ul class="{$fList}">
						<li><a href="{$tiftUrls.home}" class="{$fLink}">{$t.home}</a></li>
						<li><a href="{$tiftUrls.archive}" class="{$fLink}">{$t.archive}</a></li>
						<li><a href="{$tiftUrls.board}" class="{$fLink}">{$t.board}</a></li>
						<li><a href="{$tiftUrls.docs}" class="{$fLink}">{$t.docs}</a></li>
						{if $tiftIsMoliya}<li><a href="{$tiftUrls.conf}" class="{$fLink}">{$t.conf}</a></li>{/if}
					</ul>
				</div>
				<div>
					<p class="{$fHead}">{$t.contact}</p>
					<ul class="{$fList}">
						<li class="flex items-start gap-2"><i class="fas fa-location-dot mt-0.5 {$fIcon}"></i>{$t.address}</li>
						<li class="flex items-start gap-2"><i class="fas fa-envelope mt-0.5 {$fIcon}"></i><a href="mailto:s.zokirov@tift.uz" class="{$fLink} break-all">s.zokirov@tift.uz</a></li>
						<li class="flex items-start gap-2"><i class="fab fa-telegram mt-0.5 {$fIcon}"></i><a href="https://t.me/zokirovsanjar" target="_blank" rel="noopener" class="{$fLink}">@zokirovsanjar</a></li>
						<li class="flex items-start gap-2"><i class="fas fa-phone mt-0.5 {$fIcon}"></i><a href="tel:+998934029927" class="{$fLink}">+998 93 402 99 27</a></li>
					</ul>
				</div>
				<div>
					<p class="{$fHead}">{$t.details}</p>
					<ul class="{$fList}">
						{if $tiftIssn}<li>ISSN {$tiftIssn|escape}</li>{/if}
						<li><a href="{$tiftUrls.portal}" class="{$fLink}">← {$t.allJournals}</a></li>
						{if $tiftUser}
							<li><a href="{$tiftUrls.dashboard}" class="{$fLink}"><i class="fas fa-user mr-1.5 text-xs"></i>{$t.dashboard}</a></li>
							<li><a href="{$tiftUrls.logout}" class="{$fLink}"><i class="fas fa-right-from-bracket mr-1.5 text-xs"></i>{$t.logout}</a></li>
						{else}
							<li><a href="{$tiftUrls.login}" class="{$fLink}"><i class="fas fa-right-to-bracket mr-1.5 text-xs"></i>{$t.login}</a></li>
						{/if}
					</ul>
				</div>
			</div>
		</div>

		<div class="mt-12 pt-6 border-t {if $tv == 'arch'}border-white/10 text-paper/50{else}border-rule text-stone{/if} flex flex-col sm:flex-row items-center justify-between gap-3 text-sm">
			<p>© {$tiftYear} TIFT. {$t.rights}</p>
			<div class="flex items-center gap-2 text-xs">
				{foreach from=$tiftLangs key=code item=url}
					{if $code == 'uz'}{assign var=lname value="O'zbekcha"}{elseif $code == 'ru'}{assign var=lname value="Русский"}{else}{assign var=lname value="English"}{/if}
					{if $tv == 'arch'}
						<a href="{$url|escape}" class="px-2 py-1 rounded {if $tiftLang == $code}bg-white/10 text-paper{else}hover:text-paper{/if}">{$lname}</a>
					{else}
						<a href="{$url|escape}" class="px-2 py-1 rounded {if $tiftLang == $code}bg-terra-light text-terra{else}hover:text-terra{/if}">{$lname}</a>
					{/if}
				{/foreach}
			</div>
		</div>
	</div>
</footer>
{else}
<footer class="bg-gray-900 text-white mt-auto py-8">
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-sm text-white/60">© {$tiftYear} TIFT. {$t.rights}</div>
</footer>
{/if}

{literal}
<script>
	(function () {
		var navBtn = document.getElementById('mobile-menu-btn');
		var navMenu = document.getElementById('mobile-menu');
		if (navBtn && navMenu) {
			navBtn.addEventListener('click', function () { navMenu.classList.toggle('hidden'); });
		}
		// Jurnal almashtirish menyusi: tashqariga bosilganda yopiladi
		document.addEventListener('click', function (e) {
			document.querySelectorAll('details.journal-switcher[open]').forEach(function (d) {
				if (!d.contains(e.target)) d.removeAttribute('open');
			});
		});
	})();
</script>
{/literal}

{load_script context="frontend"}

{call_hook name="Templates::Common::Footer::PageFooter"}
</body>
</html>
