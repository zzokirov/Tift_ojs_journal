{**
 * TIFT bosh sahifa "hero" bloki. TiftThemePlugin::addHero orqali chiqariladi.
 *}
<section class="tift-hero tift-hero--{$tiftVariant|escape}">
	<div class="tift-hero__inner">
		<div class="tift-hero__text">
			<p class="tift-hero__kicker">{translate key="plugins.themes.tift.hero.kicker"}</p>
			<h2 class="tift-hero__title">{$currentContext->getLocalizedName()|escape}</h2>
			{assign var=tiftDesc value=$currentContext->getLocalizedData('description')|strip_tags|trim}
			{if $tiftDesc}
				<p class="tift-hero__lead">{$tiftDesc|truncate:260:"…"|escape}</p>
			{/if}
			<div class="tift-hero__actions">
				<a class="tift-btn tift-btn--primary" href="{url page="about" op="submissions"}">{translate key="plugins.themes.tift.hero.submit"}</a>
				<a class="tift-btn tift-btn--ghost" href="{url page="issue" op="current"}">{translate key="plugins.themes.tift.hero.current"} &rarr;</a>
			</div>
		</div>
		<div class="tift-hero__stats">
			{if $tiftIssn}
				<div class="tift-stat"><span class="tift-stat__label">ISSN</span><span class="tift-stat__value">{$tiftIssn|escape}</span></div>
			{/if}
			<div class="tift-stat"><span class="tift-stat__label">{translate key="plugins.themes.tift.hero.issues"}</span><span class="tift-stat__value">{$tiftIssueCount}</span></div>
			<div class="tift-stat"><span class="tift-stat__label">{translate key="plugins.themes.tift.hero.articles"}</span><span class="tift-stat__value">{$tiftArticleCount}</span></div>
			<div class="tift-stat"><span class="tift-stat__label">{translate key="plugins.themes.tift.hero.access"}</span><span class="tift-stat__value">Open Access</span></div>
		</div>
	</div>
</section>
