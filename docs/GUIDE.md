# Guide for plugin authors

A plugin is a **folder** with a `plugin.json` (the manifest) and the files it names. Programs on baseCreator
(LightCreator, MillCreator, PenCreator, BaseCreator) load it from their shared `plugins` folder or install it from the
[official list](https://michalsarna.github.io/baseCreator-plugins/).

- [1. Your first plugin in five minutes](#1-your-first-plugin-in-five-minutes)
- [2. The manifest](#2-the-manifest)
- [3. Scripts: the language and the functions you get](#3-scripts-the-language-and-the-functions-you-get)
- [4. Generators](#4-generators)
- [5. Importers](#5-importers)
- [6. Postprocessors](#6-postprocessors)
- [7. Packs without code](#7-packs-without-code)
- [7a. Product previews](#7a-product-previews)
- [8. Testing](#8-testing)
- [9. Rules and safety](#9-rules-and-safety)
- [10. Sending it to the official list](#10-sending-it-to-the-official-list)
- [11. Versions and updates](#11-versions-and-updates)
- [12. Rhai pitfalls](#12-rhai-pitfalls)

## 1. Your first plugin in five minutes

1. Copy [`templates/generator`](../templates/generator) to a folder named like the plugin's `id`, for example
   `my-generator`, inside the `plugins` folder of the programs. (Settings → Plugins… → **Open plugins folder** shows
   where it is; on macOS `~/Library/Application Support/baseCreator/plugins`.)
2. Edit `plugin.json` (the `id` must equal the folder name) and the script.
3. In the program: Settings → Plugins… → **Reload plugins**. A plugin with a mistake is listed with the reason.
4. **File → Import → Generate shape…** and your generator is in the list.

## 2. The manifest

`plugin.json`, with every key you may use (all but `format`, `id`, `name` are optional):

```json
{
  "format": 1,
  "id": "my-plugin",
  "name": "My plugin",
  "version": "1.0.0",
  "min_base": "0.9.8",
  "author": "Me",
  "license": "MIT OR Apache-2.0",
  "description": "What it does, in a sentence or two.",
  "programs": ["millcreator", "pencreator"],

  "presets":   [ { "name": "My router (400 × 300)", "class": "mill", "area": [400, 300, 60], "rapid": 2000, "spindle_max": 12000 } ],
  "clipart":   [ { "file": "clipart/star.svg", "name": "Star", "category": "My pack", "license": "CC0", "author": "Me" } ],
  "texts":     { "pl": { "My plugin": "Moja wtyczka" } },
  "data":      [ { "kind": "mill-tools", "file": "data/tools.json" } ],

  "importers":      [ { "id": "xy", "name": "XY points", "extensions": ["xy"], "script": "read.rhai" } ],
  "generators":     [ { "id": "holes", "name": "Holes", "description": "…", "script": "holes.rhai", "params": [ ] } ],
  "postprocessors": [ { "id": "numbers", "name": "Number the lines", "description": "…", "script": "numbers.rhai" } ],
  "mockups":        [ { "id": "shirt", "name": "T-shirt", "description": "…", "script": "shirt.rhai", "params": [ ] } ]
}
```

- `id`: 1–64 characters `a-z 0-9 - _`, **the same as the folder name**. It never changes; the list uses it to update.
- `version`: numbers separated by dots (`1.2.0`). Newer = bigger number (`1.10.0` is newer than `1.9.0`).
- `min_base`: the oldest baseCreator (the shared base of the programs) the plugin needs. The `VERSIONS.md` of every program says
  which baseCreator a release uses ("baseCreator v0.9.8"); if unsure, use the version you tested with. The official list does not
  offer a plugin to a program that is too old, and the program refuses to load it.
- `programs`: leave out for all programs; otherwise a list of `lightcreator`, `millcreator`, `pencreator`, `basecreator` (`basecreator` needs `min_base` 1.59.0: older programs refuse a name they do not know). The official
  list shows every plugin to everybody, but marks which programs it is for.
- Paths are relative to the plugin folder, no `..`. Scripts end in `.rhai`. Files are limited to 8 MB.
- `texts`: `language code → English text → translation`. They translate the plugin's own texts: `name`,
  `description`, the labels and options of the forms, importer and postprocessor names. Language codes are the ones of
  the programs (`pl`, `de`, `it`, `fi`, `zh`, `hi`, `bg`, `ca`, `hr`, `cs`, `da`, `nl`, `et`, `fr`, `el`, `hu`, `is`,
  `ga`, `lv`, `lt`, `mt`, `nb`, `pt`, `ro`, `sk`, `sl`, `es`, `sv`, `uk`).
- Importers must not use the extensions the programs read themselves (`svg pdf ai cre lbrn lbrn2 ugsd png jpg jpeg bmp gif webp`). An extension is letters, digits and `_` (the `_` needs baseCreator 1.15.0: `kicad_pcb`).

## 3. Scripts: the language and the functions you get

Scripts are [Rhai](https://rhai.rs/book/): a small language that looks like Rust/JavaScript. Each script defines one
function with a fixed name (the second parameter `ctx` may be left out):

| Kind | Function | Gets | Returns |
|---|---|---|---|
| importer | `fn read(text, ctx)` | the file as text | shapes |
| generator | `fn generate(p, ctx)` | the values of the form (a map) | shapes |
| postprocessor | `fn post(lines, ctx)` | the lines of the program (array of strings) | the new lines |
| product preview | `fn mockup(p, ctx)` | the values of the form; `ctx.colour` is the colour of the product | `#{ panels: [...] }` ([7a](#7a-product-previews)) |

`ctx` is `#{ app, area_w, area_h }`: the program (`"millcreator"`) and the work area in millimetres.

**Shapes** are one shape or an array of shapes (arrays may be nested). Coordinates are **millimetres, the origin is the top
left corner of the work area, Y goes down** (like the drawing in the programs). An importer for a format with Y up
turns it over with `ctx.area_h - y`.

| Function | Makes |
|---|---|
| `rect(x, y, w, h)` · `rounded_rect(x, y, w, h, r)` | rectangles (x, y is the top left corner) |
| `circle(cx, cy, r)` · `ellipse(cx, cy, rx, ry)` | circles, ellipses |
| `line(x1, y1, x2, y2)` | a line |
| `polyline(points)` · `polygon(points)` | open and closed shapes from `[[x, y], …]` |
| `path(segments)` | curves: `["M", x, y]` `["L", x, y]` `["Q", cx, cy, x, y]` `["C", c1x, c1y, c2x, c2y, x, y]` `["Z"]` |
| `text("…", x, y, size)` | live text (set `.family`, `.bold`, `.italic` on it) |
| `group([shapes])` | shapes that move together |
| `translate(s, dx, dy)` · `rotate(s, degrees, cx, cy)` · `scale(s, sx, sy)` | return the moved shape (applied in the order you call them) |
| `warn("…")` · `print("…")` | a message the person sees after the script ran |

`s.layer = 3;` puts a shape on a layer (0 is the first). Everything else of Rhai works: loops, `if`, functions, maps
`#{ a: 1 }`, arrays, strings, `sin cos sqrt …`, `PI()`. There is no file, network or system access, no `eval`, no
`import`. A script may run for 10 seconds, and make 200 000 shapes / 2 000 000 points at most.

## 4. Generators

A generator has a **form**: the `params` list in the manifest.

```json
"params": [
  { "id": "count",  "label": "Number of holes", "kind": "number", "default": 6, "min": 1, "max": 200, "unit": "" },
  { "id": "centre", "label": "Centre hole",     "kind": "bool",   "default": true },
  { "id": "label",  "label": "Text",            "kind": "text",   "default": "A" },
  { "id": "style",  "label": "Tooth shape",     "kind": "choice", "default": "square", "options": ["square", "round"] }
]
```

The script gets the values as `p.count`, `p.centre`, … Numbers are **floats** and already limited to `min`/`max`; use
`p.count.to_int()` for a loop. `id`s are letters, digits, `-`, `_`; avoid names that are Rhai keywords (`module`, `import`,
`private`, `fn`, `let`, …). Look at [`plugins/fractals`](../plugins/fractals) for a bigger generator.

```rhai
fn generate(p, ctx) {
    let out = [];
    for i in 0..p.count.to_int() {
        let a = 2.0 * PI() * i.to_float() / p.count;
        out.push(circle(ctx.area_w / 2.0 + 20.0 * cos(a), ctx.area_h / 2.0 + 20.0 * sin(a), 2.0));
    }
    out
}
```

## 5. Importers

An importer reads **one file type**. `extensions` lists them without the dot (letters, digits, `_`); the program offers the plugin for those
files in *Import with a plugin…*, in Open and on drag and drop. The script gets the file as text (bytes that are not
UTF-8 become `�`) and returns shapes. Put a small file in `tests/sample.<extension>` (see [`xy-points-importer`](../plugins/xy-points-importer)):
the checks of this repository run the importer on it.

**Binary files, a form and a preview** (baseCreator 1.6.0; say `"min_base": "1.6.0"`). With `"binary": true` the script gets a
blob of bytes (`read_f32(data, pos)`, `read_f64`, `data.parse_le_int(pos, len)`). `params` (like a generator's form) and
`"form": true` (a script function `form(data, ctx)` that makes more fields from the file) put a form in front of the import;
the values are in `ctx.p`. The program then opens an import window with the form and a **preview** (the script is run in the
background after each change). A script that loops over a lot of data should use the native helpers (`read_stl(data)` and its
`groups`, `project`, `section`; `union_polygons`; `xf_rings`): Rhai checks the size of arrays after every change, so building
big arrays in a script is slow. See [`fractals`](../plugins/fractals) and the plugins guide in baseCreator.

## 6. Postprocessors

A postprocessor rewrites the G-code of **Export G-code…** (not the job that is sent straight to a machine). It gets the
lines and returns the lines.

What it may not do (the program refuses the whole result, and nothing is saved):

- lines that are commands of the controller itself: starting with `$`, `~`, `!`, `?`;
- control characters; lines longer than 240 characters.

A postprocessor that changes what the machine does (another way of spindle start, G-code dialect for another controller…)
must say so in its `description`.

## 7. Packs without code

- **Presets**: `class` is `mill`, `pen` or `laser`; `area` is X, Y, Z travel in mm (Z `0` for a plotter or laser); `rapid`
  in mm/min; `spindle_max` in S units. They appear in the *Start from* list when a device is added.
- **Clipart**: SVG files; they join the shared gallery once (same name + category are not added twice). Only add
  pictures you may share, and put the licence in the manifest.
- **Data**: files a program picks up by `kind`. MillCreator reads `mill-tools` (a bit library as `Export` writes it).
- **Texts**: see the manifest.

See [`templates/pack`](../templates/pack).

## 7a. Product previews

(baseCreator 3.7.0; say `"min_base": "3.7.0"`.) A product preview shows the drawing on something it will be put on: a T-shirt,
a mug, a bag. In LightCreator and PenCreator **View → Product preview…** opens a tab with the pieces of the product (the
*panels*: the front, the back, a sleeve…) drawn by your script in true size, and the objects of the drawing on them. The person
drags an object to its place or onto another panel, resizes it by a corner, turns it and gives it a colour; the form (`params`,
as a generator's) and the colour of the product are beside the picture. Where the objects are is saved in the project; the
drawing on the work area does not move.

```rhai
fn mockup(p, ctx) {
    let body = polygon([[0.0, 0.0], [500.0, 0.0], [500.0, 700.0], [0.0, 700.0]]);
    body.fill = ctx.colour;                      // the colour the person chose for the product
    body.stroke = shade(ctx.colour, -0.4);       // a darker line
    body.width = 1.2;                            // mm
    let hem = line(0.0, 680.0, 500.0, 680.0);
    hem.stroke = "#000000";
    hem.dash = 3.0;                              // stitches: dashes of 3 mm
    hem.opacity = 0.5;
    #{ panels: [
        #{ id: "front", name: "Front",
           under: [body], over: [hem],           // drawn under and over the objects
           area: [[20.0, 20.0], [480.0, 20.0], [480.0, 660.0], [20.0, 660.0]],   // where objects may go
           anchor: [250.0, 220.0],               // where new objects go, and what they are measured from
           dims: if p.dims { [dim(0.0, 700.0, 500.0, 700.0, -25.0)] } else { [] } },
    ] }
}
```

- A panel is in millimetres of its own, Y down. The panels are put in a row, their **y = 0 on one line** (a garment puts its
  shoulders there). `id` is kept in the project (do not change it later); `name` is shown and can be translated in `texts`.
- `under` and `over` are shapes made with the usual functions. A shape may have `fill` and `stroke` (`"#rrggbb"`, `"#rrggbbaa"` or
  `"none"`), `width` (mm, 0.5 when not set), `dash` (mm) and `opacity` (0–1); a shape with neither colour is a black line. Closed
  shapes are filled by the even-odd rule.
- `area` is a polygon: an object whose middle is dropped inside it belongs to this panel; an object that sticks out of it is marked.
  `anchor` is the middle of the area when left out.
- `dim(x1, y1, x2, y2, offset)` is a length: the program writes it in centimetres or inches, `offset` mm to the left of the way from
  the first point to the second (negative: to the right).
- `shade(colour, k)` makes a colour lighter (`k` up to 1, white) or darker (down to -1, black); `lightness(colour)` is 0 (black) to
  1 (white), to choose lines that show on a dark product.

The checks run your script with the start values of the form, with every option of every choice and with every bool turned over, on a
light and on a dark product. See [`plugins/garments`](../plugins/garments).

## 8. Testing

1. In the programs: copy the folder to the plugins folder, **Reload plugins**, try it. Errors of a script are shown in the
   window of the generator; `warn("…")` helps to see values.
2. The same check the CI runs, without a program (needs [Rust](https://rustup.rs) and a checkout of
   [baseCreator](https://github.com/michalsarna/baseCreator)):

   ```
   cd baseCreator
   cargo run -p base-core --example check_plugins -- /path/to/folder-with-your-plugin-folders
   ```

   It loads the manifests, runs every generator (with its start values and with every option of every choice), every
   product preview (also with every bool turned over), every postprocessor on a small program, and every importer on
   `tests/sample.<extension>`.
3. `python3 tools/build_site.py --out /tmp/site` builds the zips and `index.json` exactly as the CI does.

## 9. Rules and safety

- **No surprises.** A plugin does what its description says. No hidden behaviour.
- **No tricks against the sandbox.** Plugins that try to get around limits, or to send controller commands, are refused.
- **Licence.** Say it in `license`. Pictures, fonts and data must be yours or allowed to share.
- **Small.** Keep the files small and readable: they are reviewed by a person. No minified or generated code that cannot be
  read.
- **Be kind to machines.** Check your numbers: a generator that makes a 5 m shape for a 300 mm machine is a bug.
- **No personal data**, no links that track people.

## 10. Sending it to the official list

1. Fork this repository, add your folder to `plugins/` (named like the `id`), commit.
2. Open a pull request. The CI checks the manifest and runs your scripts. A person reads the scripts; expect questions.
3. When it is merged the list is rebuilt and the plugin appears in the programs after **Check for updates**.

Not ready to write code? Open an issue with the **Plugin idea** form.

## 11. Versions and updates

- Change anything in your folder → **raise `version`** in `plugin.json`. The CI refuses a pull request that changes the files
  of a plugin but not its version (what people installed would silently differ from what the list says).
- Write what changed in `CHANGELOG.md` in your folder (the top section is shown next to the Update button):

  ```
  # Changelog
  ## 1.1.0
  * Added the dragon curve.
  ```

- People see **Update available** when the list has a bigger version than the one installed.
- Never change the `id`. A different `id` is a different plugin.

## 12. Rhai pitfalls

- `s.trim()`, `s.to_upper()`, … **change the string itself** and return nothing: `let t = line; t.trim();`.
- Arrays, maps and strings are **values**: a function gets a copy. Return what you build (`out += more_shapes(...)`).
- Loops give copies: to change an element, use the index: `for i in 0..shapes.len() { shapes[i].layer = 2; }`.
- Whole numbers and floats are different types: `1 / 2` is `0`, `1.0 / 2.0` is `0.5`. Use `.to_float()` / `.to_int()`.
- Some names are reserved (`import`, `module`, `private`, `fn`, `let`, `const`, `switch`, `this`, …), also as parameter ids.
- `x in map` tests for a key; `if "points" in shape { … }`.
