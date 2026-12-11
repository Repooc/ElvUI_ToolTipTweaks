[![Discord](https://img.shields.io/discord/1162274244487561216?style=for-the-badge&logo=discord&label=Discord)](https://repoocreforged.dev/discord) [![GitHub Repo stars](https://img.shields.io/github/stars/repooc/ElvUI_ToolTipTweaks?style=for-the-badge&logo=github)](https://github.com/Repooc/ElvUI_ToolTipTweaks)

# ToolTip Tweaks *(ElvUI Plugin)*
[![CurseForge Game Versions](https://img.shields.io/curseforge/game-versions/1019254?style=for-the-badge&logo=curseforge)](https://curseforge.com/wow/addons/tooltip-tweaks-elvui-plugin) [![Version (CF)](https://img.shields.io/curseforge/v/1019254?style=for-the-badge&logo=curseforge)](https://curseforge.com/wow/addons/tooltip-tweaks-elvui-plugin) [![GitHub tag (with filter)](https://img.shields.io/github/v/tag/Repooc/ElvUI_ToolTipTweaks?logo=github&label=Version&style=for-the-badge)](https://github.com/Repooc/ElvUI_ToolTipTweaks/tags)


[![Patreon](https://img.shields.io/badge/Patreon-F96854?style=for-the-badge&logo=patreon&logoColor=white)](https://www.patreon.com/repoocreforged) [![ko-fi](https://img.shields.io/badge/_-KO--FI-red?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/repoocreforged)

**ElvUI ToolTip Tweaks** adds separate tooltip offsets for ElvUI's tooltip mover, bag frame, and right chat panel, plus adjustable spacing around the tooltip health bar.

ElvUI already provides tooltip offsets and bag anchoring. ToolTip Tweaks gives you more control over each location: use ElvUI's configured offsets for one anchor, custom offsets for another, or skip the bag frame or right chat panel entirely.

### Features

- **Separate location offsets:** Set custom X and Y offsets for the tooltip mover, bags, and right chat panel.
- **Custom offsets per location:** Enable **Use Custom Offsets** to enter custom X and Y values for a location. Leave it disabled to keep ElvUI's configured offsets.
- **Choose which anchors to skip:** Ignore the bag frame or right chat panel while keeping ElvUI's anchor priority and direction.
- **Health bar spacing:** Reduce or increase the gap between the tooltip and its health bar when the bar is positioned above or below the tooltip.
- **Optional customization:** Tooltip placement and health bar spacing can be enabled independently.

### Configuration

Open ElvUI options with `/ec`, then go to **Repooc Reforged Plugins > ToolTip Tweaks**.

Use **Open ElvUI Tooltip Settings** to access ElvUI's cursor anchoring, bag anchoring, and health bar settings directly.

Use **Reset ToolTip Tweaks Settings** to restore this plugin's defaults in the current profile after confirmation. This disables its customizations and resets its offsets and spacing. ElvUI's own tooltip settings and mover positions remain unchanged.

Under **Tooltip Placement**, enable customization and choose offsets for **Tooltip Mover**, **Bags**, and **Right Chat Panel**. Custom offsets replace ElvUI's X and Y offsets for that location; they are not added to them.

Placement follows ElvUI's **Anchor to Bags** setting. Disabling that setting skips both the bag and right chat panel anchors. Moving the tooltip mover skips the right chat panel, while bags can still take priority. Cursor anchoring continues to use ElvUI's cursor settings.

Under **Health**, enable customization and adjust **Spacing**. Negative values reduce ElvUI's health bar gap, zero keeps ElvUI spacing, and positive values increase it. The gap cannot go below zero. The spacing control is inactive when ElvUI's tooltip health bar is disabled.

### Requirements

ElvUI must be installed and its tooltip module enabled to use these customizations.

### Feedback and Support

Found an issue or have a suggestion? Visit the [issue tracker](https://github.com/Repooc/ElvUI_ToolTipTweaks/issues) or join the [Repooc Reforged Discord](https://repoocreforged.dev/discord).

### Translations

Translation files are in `ElvUI_ToolTipTweaks/Locales`. Every language file lists all plugin-specific strings. ElvUI's shared labels use its existing translations. English (`enUS`) also covers `enGB`.

To translate, open your language's Lua file and replace `true` with quoted text, for example `L["Tooltip Placement"] = "Your translation"`. Keep the English keys unchanged. Entries left as `true` display English until translated. Keep Lua strings valid by escaping any double quotes inside translations as `\"`.

When adding or changing a plugin string, update the matching key in every locale file.
