<?php

/**
 * TIFT ilmiy jurnallari uchun OJS 3.5 mavzusi (Default theme'ning "child" mavzusi).
 *
 * O'rnatish: papkani OJS'ning plugins/themes/tift ga ko'chiring, so'ng
 * Settings → Website → Appearance → Theme: "TIFT Journals".
 */

namespace APP\plugins\themes\tift;

use PKP\plugins\ThemePlugin;

class TiftThemePlugin extends ThemePlugin
{
    public function init()
    {
        // Barcha shablonlar va sozlamalar Default mavzudan meros olinadi
        $this->setParent('defaultthemeplugin');

        // Default mavzuning asosiy rangini TIFT rangiga moslash (Appearance'da o'zgartirish mumkin)
        $this->modifyStyle('stylesheet', ['addLessVariables' => join("\n", [
            '@primary: #1B5B9E;',
            '@primary-lift: #2a6fb8;',
            '@font: "Inter", -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;',
            '@font-heading: "Playfair Display", Georgia, serif;',
        ])]);

        $this->addStyle('tift-fonts', 'styles/fonts.css');
        $this->addStyle('tift', 'styles/tift.less');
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
