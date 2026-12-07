<?php

/**
 * TIFT ilmiy jurnallari uchun OJS 3.5 mavzusi (Default theme'ning "child" mavzusi).
 *
 * O'rnatish: papkani OJS'ning plugins/themes/tift ga ko'chiring, so'ng
 * Settings → Website → Appearance → Theme: "TIFT Journals".
 * "Ko'rinish" sozlamasida jurnal uslubini tanlang: Moliya yoki Arxitektura.
 */

namespace APP\plugins\themes\tift;

use APP\facades\Repo;
use APP\submission\Submission;
use PKP\plugins\Hook;
use PKP\plugins\ThemePlugin;

class TiftThemePlugin extends ThemePlugin
{
    public function init()
    {
        // Barcha shablonlar va sozlamalar Default mavzudan meros olinadi
        $this->setParent('defaultthemeplugin');

        $this->addOption('variant', 'FieldOptions', [
            'type' => 'radio',
            'label' => __('plugins.themes.tift.option.variant.label'),
            'options' => [
                ['value' => 'finance', 'label' => __('plugins.themes.tift.option.variant.finance')],
                ['value' => 'arch', 'label' => __('plugins.themes.tift.option.variant.arch')],
            ],
            'default' => 'finance',
        ]);

        $variant = $this->getOption('variant') === 'arch' ? 'arch' : 'finance';

        $this->modifyStyle('stylesheet', ['addLessVariables' => join("\n", [
            '@font: "Inter", -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;',
            '@font-heading: @font;',
        ])]);

        $this->addStyle('tift-fonts', 'styles/fonts.css');
        $this->addStyle('tift', 'styles/tift.less');
        if ($variant === 'arch') {
            $this->addStyle('tift-arch', 'styles/arch.less');
        }

        // Bosh sahifa tepasidagi "hero" blok (eski saytdagi kabi)
        Hook::add('Templates::Index::journal', [$this, 'addHero']);
    }

    public function addHero($hookName, $args)
    {
        $smarty = $args[1];
        $output = &$args[2];
        $context = \APP\core\Application::get()->getRequest()->getContext();
        if (!$context) {
            return false;
        }
        $contextId = $context->getId();
        $issues = Repo::issue()->getCollector()->filterByContextIds([$contextId])->filterByPublished(true)->getCount();
        $articles = Repo::submission()->getCollector()
            ->filterByContextIds([$contextId])
            ->filterByStatus([Submission::STATUS_PUBLISHED])
            ->getCount();
        $smarty->assign([
            'tiftVariant' => $this->getOption('variant') === 'arch' ? 'arch' : 'finance',
            'tiftIssueCount' => $issues,
            'tiftArticleCount' => $articles,
            'tiftIssn' => $context->getData('printIssn') ?: $context->getData('onlineIssn'),
        ]);
        $output .= $smarty->fetch($this->getTemplateResource('tiftHero.tpl'));
        return false;
    }

    public function getDisplayName()
    {
        return __('plugins.themes.tift.name');
    }

    public function getDescription()
    {
        return __('plugins.themes.tift.description');
    }
}
