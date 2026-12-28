<p align="center"><img src="assets/icon-256.png" alt="baseCreator plugins" width="160"></p>

# baseCreator plugins

The official list of plugins for **[LightCreator](https://github.com/michalsarna/LightCreator)**,
**[MillCreator](https://github.com/michalsarna/MillCreator)**, **[PenCreator](https://github.com/michalsarna/PenCreator)** and
**[BaseCreator](https://github.com/michalsarna/baseCreator/blob/main/docs/BaseCreator.md)** (programs on [baseCreator](https://github.com/michalsarna/baseCreator)). A plugin adds clipart, machine presets,
translations, importers of other file formats, **generators of shapes** (a form that makes a drawing), **G-code
postprocessors** or **product previews** (the drawing on a T-shirt) to every program that can use it.

## Using plugins

In any of the programs open **Settings → Plugins… → Official plugins** and press **Check for updates**. The list shows
*all* plugins, also the ones for another program; press **Install**, or **Update** when a newer version is out. The
plugin is downloaded from this site, its checksum is checked, and it is ready in all your programs (they share one
`plugins` folder). In the program the plugin brings:

| It brings | Where you find it |
|---|---|
| a generator | **File → Import → Generate shape…** |
| an importer | **File → Import → Import with a plugin…**, Open, or drag and drop a file |
| a postprocessor | chosen in the Plugins window; used by **Export G-code…** (BaseCreator has no G-code: there it can be installed, but does nothing) |
| a product preview | **View → Product preview…** (LightCreator and PenCreator): a tab with the product and the objects of the drawing on it |
| presets, clipart, translations | in the usual lists (adding a device, the clipart gallery, the interface) |

Checking for updates at the start of a program is **off** unless you switch it on in the Plugins window. Nothing is
installed without you pressing the button.

> A plugin is a script that runs in your program. It runs in a sandbox (no files, no network, no machine) and what it
> returns is checked, but a postprocessor still decides which G-code your machine gets: look at the G-code of a new
> postprocessor before you run it.

## The plugins

See the table on **https://michalsarna.github.io/baseCreator-plugins/** (built from this repository), or the folders in
[`plugins/`](plugins/):

| Plugin | What it does |
|---|---|
| [`box-nets`](plugins/box-nets) | (LightCreator, PenCreator and BaseCreator) the net of a box (prism, truncated prism, pyramid, cylinder, cone, truncated cone) in one piece to cut out of paper or card: continuous outline, dashed folds, glue tabs, pictures with the lengths marked (needs baseCreator 1.59.0) |
| [`box-joints`](plugins/box-joints) | the same boxes for a laser: every face is a separate piece with fingers and notches that fit together, made for the thickness of the material (LightCreator and BaseCreator; needs baseCreator 1.59.0) |
| [`pcb-gerber`](plugins/pcb-gerber) | circuit boards: a Gerber layer (copper, board outline, legend) or an Excellon drill file from any board program; isolation, mirror, layers (needs baseCreator 1.6.0) |
| [`pcb-kicad`](plugins/pcb-kicad) | circuit boards: a KiCad board (`.kicad_pcb`): outline, copper, holes, silkscreen in one go (needs baseCreator 1.15.0) |
| [`pcb-eagle`](plugins/pcb-eagle) | circuit boards: an EAGLE / Fusion Electronics board (`.brd`) (needs baseCreator 1.6.0) |
| [`pcb-easyeda`](plugins/pcb-easyeda) | circuit boards: an EasyEDA Standard PCB document (`.json`) (needs baseCreator 1.6.0) |
| [`garments`](plugins/garments) | (LightCreator and PenCreator) the drawing on a product before you make it: T-shirts, sweatshirts and hoodies (XXS–XXXL, a front pocket or a zip, the sleeves and the hood), tote, drawstring and paper bags, mugs, thermal, sports, wine and beer bottles (also with the surface round them unrolled); front and back side by side in true size, the colours of the product and of every object, the sizes shown (needs baseCreator 3.7.0) |
| [`fractals`](plugins/fractals) | Sierpinski triangle and carpet, Koch snowflake, Hilbert and dragon curves, Pythagoras tree |
| [`shape-generators`](plugins/shape-generators) | holes on a circle, a spur gear |
| [`xy-points-importer`](plugins/xy-points-importer) | reads text files of `x,y` points |
| [`barcodes`](plugins/barcodes) | Code 39, Code 128 and EAN-13 as rectangles |
| [`gcode-tools`](plugins/gcode-tools) | postprocessors: numbered lines, no comments |
| [`gcode-dialects`](plugins/gcode-dialects) | postprocessors for Mach3 / Mach4 / UCCNC and LinuxCNC (written from the manuals, not tried on the controllers) |

Circuit boards: the list of the programs and what is done is in [`docs/PCB.md`](docs/PCB.md).

## Writing your own

You do not need to know Rust: a plugin is a folder with a `plugin.json` and small [Rhai](https://rhai.rs) scripts.
Start with the **[guide for plugin authors](docs/GUIDE.md)** and copy a folder from [`templates/`](templates/). When it
works, send it here as a pull request ([CONTRIBUTING.md](CONTRIBUTING.md)). Questions, ideas and bugs go to
[Issues](https://github.com/michalsarna/baseCreator-plugins/issues).

## Po polsku

To oficjalna lista wtyczek do LightCreatora, MillCreatora, PenCreatora i BaseCreatora. W programie otwórz **Settings → Plugins… →
Official plugins** i naciśnij **Check for updates**: zobaczysz wszystkie wtyczki (np. **Koszulki, torby, kubki i butelki**: projekt na produkcie, Widok → Podgląd na produkcie) (także dla innych programów), a
**Install** pobiera wtyczkę (z sumą kontrolną) do wspólnego folderu wszystkich programów, **Update** aktualizuje. Sprawdzanie
aktualizacji przy starcie jest domyślnie wyłączone.

Własną wtyczkę napiszesz bez Rusta: to folder z `plugin.json` i krótkimi skryptami Rhai. Zacznij od
[przewodnika dla autorów](docs/GUIDE.md) (po angielsku) i szablonów w [`templates/`](templates/), a gotową wtyczkę wyślij
jako pull request. Błędy i pomysły: [Issues](https://github.com/michalsarna/baseCreator-plugins/issues).

## Licence

Plugins in this repository are `MIT OR Apache-2.0` unless a plugin says otherwise in its `plugin.json`.
