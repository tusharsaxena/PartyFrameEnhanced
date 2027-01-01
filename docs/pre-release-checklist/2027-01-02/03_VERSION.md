# PartyFrameEnhanced: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in 5e179147. The owner confirmed it on 2027-01-02.
- Set by:
  - 96c30dd1a1 SETTINGS ST-03: a size for the raid marker
  - 736b7f5ebc SETTINGS ST-02: sliders for how long an ended cast stays up
  - 8fd139a9aa PFE-39: a settings mark and a right-click on the free-placement stacks
  - f38383b9d5 RV-PF: re-vendor LibKa0s v1.148.0 and add Tool window scale

The whole proposal is in the ready record: `git show 5e179147^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added a small gear beside the name of each unlocked **Free placement** stack. Click it, or right-click the name, to open that feature's settings page.
- Added two sliders to the **Cast Bars** page's **General** tab: how long an interrupted or failed cast stays up, and how long a bar takes to fade out.
- Added a **Marker size** setting for the raid marker on target and pet frames. At 0, the default, the marker stays as tall as the bar.
- Added a **Tool window scale** setting to the **General** page's **Window** tab. It resizes the debug console, the skin picker and the addon's other tool windows, and leaves your bars and frames alone.
- Reworded the settings tooltips to give the default value and name any other setting they depend on. On WoW Forever, the two empowered-cast settings no longer show, because no spell there uses them.
