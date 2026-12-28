// Mugs and bottles for the product preview: seen from the side in true size (mm, Y down), x = 0 on the axis and y = 0 at the top, and the
// surface round them unrolled. A body is a profile: points [radius, y] from the top to the bottom. The objects lie flat on the side view,
// as on the unrolled surface: they are not bent round the body.

fn cubic(a, b, c, d, n) {
    let out = [a];
    for i in 1..=n {
        let t = i.to_float() / n.to_float();
        let u = 1.0 - t;
        let k0 = u * u * u;
        let k1 = 3.0 * u * u * t;
        let k2 = 3.0 * u * t * t;
        let k3 = t * t * t;
        out.push([k0 * a[0] + k1 * b[0] + k2 * c[0] + k3 * d[0], k0 * a[1] + k1 * b[1] + k2 * c[1] + k3 * d[1]]);
    }
    out
}

fn filled(pts, fill, ink, w) {
    let s = polygon(pts);
    s.fill = fill;
    s.stroke = ink;
    s.width = w;
    s
}

fn thin(pts, ink, w) {
    let s = polyline(pts);
    s.stroke = ink;
    s.width = w;
    s
}

fn dashed(x1, y1, x2, y2, ink) {
    let s = line(x1, y1, x2, y2);
    s.stroke = ink;
    s.width = 0.4;
    s.dash = 2.0;
    s.opacity = 0.6;
    s
}

// The part of a profile between the shares `a` and `b` of its radius (-1 is the left edge, 1 the right one).
fn strip(prof, a, b) {
    let out = [];
    let n = prof.len();
    for q in prof { out.push([q[0] * a, q[1]]); }
    for i in 0..n { let q = prof[n - 1 - i]; out.push([q[0] * b, q[1]]); }
    out
}

fn outline(prof, fill, ink) { filled(strip(prof, -1.0, 1.0), fill, ink, 0.6) }

// The roundness: the edges in the shade, a light band on the left. Each strip lies over the one before, so there are no seams.
fn shading(prof) {
    let out = [];
    for k in [0.45, 0.58, 0.69, 0.78, 0.86, 0.93] {
        for s in [-1.0, 1.0] {
            let z = polygon(strip(prof, s * k, s));
            z.fill = "#0000000d";
            z.stroke = "none";
            out.push(z);
        }
    }
    for k in [0.14, 0.09, 0.04] {
        let z = polygon(strip(prof, -0.52 - k, -0.52 + k));
        z.fill = "#ffffff18";
        z.stroke = "none";
        out.push(z);
    }
    out
}

// A band across the axis: a cap, a collar.
fn block(r1, r2, y1, y2, fill, ink) { filled([[-r1, y1], [r1, y1], [r2, y2], [-r2, y2]], fill, ink, 0.6) }

// The shape of a mug: its outer radius, height and handle.
fn mug_of(kind) {
    if kind == "Large mug" { #{ r: 43.0, h: 110.0, out: 34.0, thick: 13.0, foot: 6.0 } }
    else if kind == "Enamel mug" { #{ r: 40.0, h: 80.0, out: 30.0, thick: 8.0, foot: 3.0 } }
    else if kind == "Espresso cup" { #{ r: 30.0, h: 60.0, out: 22.0, thick: 8.0, foot: 7.0 } }
    else { #{ r: 41.0, h: 95.0, out: 32.0, thick: 12.0, foot: 5.0 } }
}

fn mug(p, fill, ink) {
    let m = mug_of(p.mug);
    let r = m.r;
    let h = m.h;
    let enamel = p.mug == "Enamel mug";
    let prof = [[r, 0.0], [r, h - m.foot]] + cubic([r, h - m.foot], [r, h - m.foot * 0.4], [r - m.foot * 0.4, h], [r - m.foot, h], 6);
    let side = |s| {
        let x = s * r;
        let pts = cubic([x - s * 4.0, h * 0.18], [x + s * m.out * 1.25, h * 0.10], [x + s * m.out * 1.2, h * 0.80], [x - s * 4.0, h * 0.76], 20);
        [thin(pts, ink, m.thick), thin(pts, shade(fill, -0.04), m.thick - 1.2)]
    };
    let top = ellipse(0.0, 0.0, r, 5.0);
    top.fill = if enamel { "#f4f4f2" } else { shade(fill, -0.08) };
    top.stroke = ink;
    top.width = 0.6;
    let lip = ellipse(0.0, 0.0, r - 3.0, 3.6);
    lip.fill = if enamel { "#dcdcda" } else { shade(fill, -0.3) };
    lip.stroke = "none";
    let over = shading(prof) + [top, lip];
    if enamel {
        // The rim and the edge of the handle of enamelled steel are dark.
        let rim = ellipse(0.0, 0.0, r, 5.0);
        rim.fill = "none";
        rim.stroke = "#26282c";
        rim.width = 2.2;
        over.push(rim);
    }
    #{
        r: r, h: h, prof: prof, y1: 10.0, y2: h - m.foot - 4.0, over: over,
        front: side.call(1.0) + [outline(prof, fill, ink)],
        back: side.call(-1.0) + [outline(prof, fill, ink)],
        reach: m.out + m.thick / 2.0, handle: true,
    }
}

fn bottle(p, fill, ink) {
    let steel = "#b9bcc2";
    let dark = "#55585e";
    let i = ["500 ml", "750 ml", "1000 ml"].index_of(p.volume);
    if i < 0 { i = 0; }
    let under = [];
    let r = 0.0;
    let h = 0.0;
    let prof = [];
    let y1 = 0.0;
    if p.bottle == "Sports bottle" {
        let s = [[33.0, 215.0], [36.5, 250.0], [41.0, 265.0]][i];
        r = s[0];
        h = s[1];
        y1 = 38.0 + r * 0.9;
        prof = [[17.0, 34.0]] + cubic([17.0, 38.0], [r * 0.8, 40.0], [r, 38.0 + r * 0.35], [r, y1], 12) + [[r, h - 5.0], [r - 5.0, h]];
        let ring = ellipse(0.0, 7.0, 13.0, 7.0);
        ring.fill = "none";
        ring.stroke = dark;
        ring.width = 4.0;
        under = [ring, block(17.0, 18.5, 12.0, 34.0, dark, ink)];
    } else if p.bottle == "Wine bottle" {
        r = 37.5;
        h = 300.0;
        y1 = 122.0;
        prof = [[14.0, 0.0], [14.0, 78.0]] + cubic([14.0, 78.0], [15.0, 100.0], [r, 92.0], [r, y1], 14) + [[r, h - 5.0], [r - 5.0, h]];
    } else if p.bottle == "Beer bottle" {
        r = 33.5;
        h = 260.0;
        y1 = 140.0;
        prof = [[13.0, 4.0], [13.5, 30.0]] + cubic([14.0, 40.0], [17.0, 85.0], [r, 95.0], [r, y1], 14) + [[r, h - 5.0], [r - 5.0, h]];
    } else {
        let s = [[35.0, 265.0], [40.0, 300.0], [45.0, 320.0]][i];
        r = s[0];
        h = s[1];
        y1 = 52.0 + r * 1.1;
        prof = [[r * 0.62, 50.0]] + cubic([r * 0.62, 54.0], [r * 0.66, 52.0 + r * 0.45], [r, 52.0 + r * 0.4], [r, y1], 14) + [[r, h - 6.0], [r - 4.0, h]];
        under = [block(r * 0.6, r * 0.6, 0.0, 44.0, steel, ink), block(r * 0.56, r * 0.56, 44.0, 50.0, dark, ink)];
    }
    let body = under + [outline(prof, fill, ink)];
    if p.bottle == "Beer bottle" { body.push(block(13.0, 16.0, 0.0, 7.0, steel, ink)); }
    let over = [];
    if p.bottle == "Wine bottle" {
        // The foil on the neck and the ring under the mouth.
        body.push(block(14.6, 14.6, 0.0, 62.0, shade(fill, -0.35), ink));
        body.push(block(15.4, 15.4, 5.0, 12.0, shade(fill, -0.45), ink));
        let foil = [[14.6, 0.0], [14.6, 62.0]];
        over += shading(foil);
    }
    over += shading(prof);
    if under.len() > 0 {
        let cap = if p.bottle == "Sports bottle" { [[17.0, 12.0], [18.5, 34.0]] } else { [[r * 0.6, 0.0], [r * 0.6, 44.0]] };
        over += shading(cap);
    }
    #{ r: r, h: h, prof: prof, y1: y1 + 4.0, y2: h - 12.0, over: over, front: body, back: body, reach: 0.0, handle: false }
}

fn mockup(p, ctx) {
    let fill = ctx.colour;
    let ink = if lightness(fill) > 0.25 { shade(fill, -0.45) } else { shade(fill, 0.35) };
    let b = if "mug" in p { mug(p, fill, ink) } else { bottle(p, fill, ink) };
    let mid = (b.y1 + b.y2) / 2.0;
    let panels = [];
    for side in ["Front", "Back"] {
        if p.view != "Front and back" && p.view != side { continue; }
        let x = b.r * 0.86;
        let dims = [];
        if p.dims && panels.is_empty() {
            let right = if b.handle && side == "Front" { b.reach } else { 0.0 };
            dims.push(dim(-b.r, b.h, b.r, b.h, -16.0));
            dims.push(dim(b.r, b.h, b.r, 0.0, -(right + 16.0)));
        }
        panels.push(#{
            id: if side == "Front" { "front" } else { "back" },
            name: side,
            under: if side == "Front" { b.front } else { b.back },
            over: b.over,
            area: [[-x, b.y1], [x, b.y1], [x, b.y2], [-x, b.y2]],
            anchor: [0.0, mid],
            dims: dims,
        });
    }
    if p.unrolled {
        // The whole way round, cut open at the handle (a bottle: at the back). The middles of the front and the back are marked.
        let half = PI() * b.r;
        let gap = if b.handle { 14.0 } else { 0.0 };
        let sheet = filled([[-half, b.y1 - 4.0], [half, b.y1 - 4.0], [half, b.y2 + 4.0], [-half, b.y2 + 4.0]], fill, ink, 0.6);
        let under = [sheet];
        for x in (if b.handle { [-half / 2.0, half / 2.0] } else { [0.0] }) { under.push(dashed(x, b.y1 - 4.0, x, b.y2 + 4.0, ink)); }
        let dims = [];
        if p.dims {
            dims.push(dim(-half, b.y2 + 4.0, half, b.y2 + 4.0, -16.0));
            dims.push(dim(half, b.y2 + 4.0, half, b.y1 - 4.0, -16.0));
        }
        panels.push(#{
            id: "unrolled", name: "Unrolled surface",
            under: under,
            area: [[-half + gap, b.y1], [half - gap, b.y1], [half - gap, b.y2], [-half + gap, b.y2]],
            anchor: [0.0, mid],
            dims: dims,
        });
    }
    #{ panels: panels }
}
