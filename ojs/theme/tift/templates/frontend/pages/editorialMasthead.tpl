{**
 * TIFT mavzusi: tahririyat a'zolari (eski sayt: templates/about.html).
 * Ma'lumot: masthead rollaridagi foydalanuvchilar (Users & Roles), ojs/server/import_board.php bilan ko'chirilgan.
 *}
{include file="frontend/components/header.tpl" pageTitleTranslated=$t.board}
{assign var=b value=$tiftBoard}

<div class="site-container px-4 py-8">

	{if $b.leadership || $b.members}
		{* 1. JURNAL RAHBARIYATI *}
		{if $b.leadership}
		<div class="mb-10">
			<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
				{foreach from=$b.leadership item=m}
				<div class="bg-gradient-to-br from-navy-900 via-navy-800 to-navy-900 text-white rounded-2xl p-5 shadow-xl relative overflow-hidden flex items-start gap-4 border border-blue-500/20 group hover:border-blue-500/50 transition-all duration-300">
					<div class="absolute -right-6 -bottom-6 w-32 h-32 bg-blue-500/10 rounded-full blur-2xl group-hover:bg-blue-500/20 transition-all"></div>

					<div class="w-24 md:w-28 flex-shrink-0 rounded-xl overflow-hidden border-2 border-blue-500/40 shadow-lg relative bg-navy-900" style="aspect-ratio: 3 / 4;">
						{if $m.photo}
							<img src="{$m.photo|escape}" alt="{$m.name|escape}" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300">
						{else}
							<div class="w-full h-full flex flex-col items-center justify-center bg-navy-900/80 text-gray-400 p-2 text-center">
								<i class="fas {if $m.roleKey == 'Editor-in-Chief'}fa-user-tie{elseif $m.roleKey == 'Deputy Editor-in-Chief'}fa-user-shield{else}fa-pen-nib{/if} text-2xl text-blue-400/70 mb-1"></i>
								<span class="text-[9px] uppercase tracking-wider text-gray-400 font-medium">{$t.photo34}</span>
							</div>
						{/if}
					</div>

					<div class="flex-1 min-w-0 flex flex-col justify-between self-stretch">
						<div>
							<div class="mb-2">
								<span class="inline-block bg-blue-600/30 text-blue-300 text-[10px] font-black uppercase tracking-wider px-2.5 py-1 rounded-full border border-blue-500/40 truncate max-w-full">{$m.position|escape}</span>
							</div>
							<h3 class="text-base font-bold text-white mb-0.5 leading-snug">{$m.name|escape}</h3>
							{if $m.degree}
							<div class="text-xs text-blue-200 font-medium mb-1.5">{$m.degree|escape}</div>
							{/if}
							{if $m.bio}
								<p class="text-gray-300 text-xs leading-relaxed line-clamp-3 mb-2">{$m.bio|escape}</p>
							{/if}
							{if $m.email}
								<a href="mailto:{$m.email|escape}" class="text-xs text-blue-300 hover:text-white"><i class="fas fa-envelope mr-1"></i>{$m.email|escape}</a>
							{/if}
						</div>
						<div class="pt-2 border-t border-white/10 flex items-center gap-1.5 text-xs text-blue-300 font-medium">
							<i class="fas fa-university text-[11px] flex-shrink-0"></i>
							<span class="truncate">{if $m.workplace}{$m.workplace|escape}{else}{$t.tiftUni}{/if}</span>
						</div>
					</div>
				</div>
				{/foreach}
			</div>
		</div>
		{/if}

		{* 2. TAHRIRIYAT HAY'ATI *}
		<div class="mb-14">
			<div class="mb-6">
				<h2 class="text-2xl font-black text-navy-900 flex items-center gap-2 mb-2">
					<span class="w-1 h-7 bg-blue-600 rounded-full block"></span>
					{$t.boardMembers}
				</h2>
				<div class="section-divider ml-3 mb-4"></div>
			</div>

			<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
				{foreach from=$b.members item=m name=mem}
				<div class="bg-white rounded-2xl border border-gray-200 p-4 shadow-sm hover:shadow-md hover:border-blue-400 transition-all duration-200 flex items-start gap-4">
					<div class="w-20 md:w-24 flex-shrink-0 rounded-xl overflow-hidden border border-gray-200 shadow-sm relative bg-gray-50" style="aspect-ratio: 3 / 4;">
						{if $m.photo}
							<img src="{$m.photo|escape}" alt="{$m.name|escape}" class="w-full h-full object-cover" loading="lazy">
						{else}
							<div class="w-full h-full flex flex-col items-center justify-center bg-gray-100 text-gray-400 p-1 text-center">
								<i class="fas fa-user text-xl text-gray-300 mb-0.5"></i>
								<span class="text-[8px] text-gray-400 uppercase font-semibold">3x4</span>
							</div>
						{/if}
						<div class="absolute top-1 left-1 w-5 h-5 rounded-md bg-navy-900/85 text-white font-black text-[10px] flex items-center justify-center shadow">{$smarty.foreach.mem.iteration}</div>
					</div>

					<div class="flex-1 min-w-0 self-stretch flex flex-col justify-between">
						<div>
							<h4 class="font-bold text-navy-900 text-sm leading-snug mb-1">{$m.name|escape}</h4>
							{if !$m.isMember}
							<div class="text-[10px] uppercase tracking-wider text-gray-500 font-bold mb-1">{$m.position|escape}</div>
							{/if}
							{if $m.degree}
							<div class="text-xs text-blue-700 font-semibold mb-1">{$m.degree|escape}</div>
							{/if}
							{if $m.bio}
								<p class="text-gray-600 text-xs leading-relaxed mb-2 line-clamp-3">{$m.bio|escape}</p>
							{/if}
							{if $m.email}
								<a href="mailto:{$m.email|escape}" class="text-xs text-blue-700 hover:underline"><i class="fas fa-envelope mr-1"></i>{$m.email|escape}</a>
							{/if}
						</div>
						<div class="flex items-center gap-1.5 text-[11px] text-gray-500 font-medium pt-1 border-t border-gray-100">
							<i class="fas fa-building text-blue-600 text-[10px] flex-shrink-0"></i>
							<span class="truncate">{if $m.workplace}{$m.workplace|escape}{else}{$t.tiftUni}{/if}</span>
						</div>
					</div>
				</div>
				{foreachelse}
				<div class="col-span-3 text-center py-8 text-gray-400 text-sm bg-white rounded-2xl border border-dashed border-gray-200">{$t.boardMembersForming}</div>
				{/foreach}
			</div>
		</div>
	{else}
		<div class="bg-white rounded-2xl border-2 border-dashed border-gray-200 p-12 text-center mb-12">
			<i class="fas fa-users text-4xl text-gray-300 mb-3 block"></i>
			<p class="text-gray-400 text-sm">{$t.boardNone}</p>
		</div>
	{/if}

	{* 3. YO'NALISHLAR *}
	{if $tiftAreas}
	<div class="mb-16">
		<div class="mb-6">
			<h2 class="text-2xl font-black text-navy-900 flex items-center gap-2 mb-2">
				<span class="w-1 h-7 bg-blue-600 rounded-full block"></span>
				{$t.areasAccepted}
			</h2>
			<div class="section-divider ml-3 mb-4"></div>
			<p class="text-gray-500 text-sm ml-3">{$t.areasLead}</p>
		</div>

		<div class="bg-white rounded-3xl p-6 md:p-10 shadow-sm border border-gray-200 relative overflow-hidden">
			<div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-5 relative z-10">
				{foreach from=$tiftAreas item=area}
				<div class="group relative bg-gray-50/70 border border-gray-200 rounded-2xl p-5 hover:bg-blue-50/50 hover:border-blue-300 transition-all duration-300 hover:-translate-y-0.5 shadow-sm">
					<div class="flex items-start gap-4">
						<div class="w-12 h-12 rounded-xl bg-blue-100 border border-blue-200 flex items-center justify-center flex-shrink-0 group-hover:scale-105 transition-transform duration-300">
							<i class="fas fa-book-open text-blue-700 text-lg"></i>
						</div>
						<h3 class="text-navy-900 font-bold text-sm leading-snug group-hover:text-blue-700 transition-colors self-center">{$area|escape}</h3>
					</div>
				</div>
				{/foreach}
			</div>

			<div class="mt-8 pt-6 border-t border-gray-200 flex flex-wrap justify-center gap-8 relative z-10">
				<div class="text-center">
					<div class="text-blue-700 font-black text-2xl">{$tiftAreas|@count}</div>
					<div class="text-gray-500 text-[10px] uppercase tracking-wider mt-1">{$t.areaOne}</div>
				</div>
				<div class="text-center">
					<div class="text-blue-700 font-black text-2xl">24/7</div>
					<div class="text-gray-500 text-[10px] uppercase tracking-wider mt-1">{$t.onlineSubmit}</div>
				</div>
				<div class="text-center">
					<div class="text-blue-700 font-black text-2xl">4-6</div>
					<div class="text-gray-500 text-[10px] uppercase tracking-wider mt-1">{$t.reviewWeeks}</div>
				</div>
			</div>
		</div>
	</div>
	{/if}

</div>

{include file="frontend/components/footer.tpl"}
