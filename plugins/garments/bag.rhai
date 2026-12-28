// Bags for the product preview: a cotton tote bag, a drawstring bag and a paper bag, in true size (mm, Y down), x = 0 in the middle and
// y = 0 at the top edge of the bag. The sizes are common ones: makes differ by a few centimetres.

// [width, height] in mm for Small, Medium and Large.
fn size_of(p) {
    let i = ["Small", "Medium", "Large"].index_of(p.size);
    if i < 0 { i = 1; }
    let all = if p.bag == "Tote bag" {
        [[280, 320], [380, 420], [450, 480]]
    } else if p.bag == "Drawstring bag" {
        [[270, 350], [340, 430], [390, 480]]
    } else {
        [[180, 240], [240, 310], [320, 400]]
    };
    [all[i][0].to_float(), all[i][1].to_float()]
}

// A cubic curve from a to d as points.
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

fn filled(pts, fill, ink) {
    let s = polygon(pts);
    s.fill = fill;
    s.stroke = ink;
    s.width = 1.2;
    s
}

fn seam(pts, ink) {
    let s = polyline(pts);
    s.stroke = ink;
    s.width = 0.7;
    s.dash = 3.0;
    s.opacity = 0.7;
    s
}

fn thin(pts, ink, w) {
    let s = polyline(pts);
    s.stroke = ink;
    s.width = w;
    s
}

// A band `w` mm wide along the points: the fill over a wider line, which shows as its edges.
fn band(pts, w, fill, ink) { [thin(pts, ink, w + 2.0), thin(pts, fill, w)] }

// A handle over the top edge: up from -x to x, `h` mm high, its ends `low` mm under the edge.
fn loop_points(x, h, low) {
    let out = [[-x, low]];
    out += cubic([-x, 0.0], [-x * 0.95, -h * 0.75], [-x * 0.75, -h], [0.0, -h], 14);
    out += cubic([0.0, -h], [x * 0.75, -h], [x * 0.95, -h * 0.75], [x, 0.0], 14);
    out.push([x, low]);
    out
}

fn tote(p, w, h, fill, ink) {
    let up = if p.long { 280.0 } else { 130.0 };
    let x = 0.24 * w;
    let under = band(loop_points(x, up - 12.0, 10.0), 25.0, shade(fill, -0.2), ink);
    // The sides come in a little towards the top.
    let body = [[-w / 2.0 + 4.0, 0.0], [w / 2.0 - 4.0, 0.0]];
    body += cubic([w / 2.0 - 4.0, 0.0], [w / 2.0 + 1.0, h * 0.4], [w / 2.0, h * 0.8], [w / 2.0 - 2.0, h], 10);
    body += cubic([-w / 2.0 + 2.0, h], [-w / 2.0, h * 0.8], [-w / 2.0 - 1.0, h * 0.4], [-w / 2.0 + 4.0, 0.0], 10);
    under.push(filled(body, fill, ink));
    under.push(seam([[-w / 2.0 + 5.0, 30.0], [w / 2.0 - 5.0, 30.0]], ink));
    let over = band(loop_points(x, up, 28.0), 25.0, shade(fill, -0.05), ink);
    // The ends of the handle are sewn on with a cross.
    for s in [-1.0, 1.0] {
        let a = s * x - 10.0;
        let b = s * x + 10.0;
        over.push(seam([[a, 6.0], [b, 6.0], [b, 26.0], [a, 26.0], [a, 6.0], [b, 26.0]], ink));
        over.push(seam([[b, 6.0], [a, 26.0]], ink));
    }
    #{ under: under, over: over, top: 45.0, side: 20.0, low: 20.0, up: up }
}

fn drawstring(w, h, fill, ink) {
    let cord = if lightness(fill) > 0.5 { shade(fill, -0.55) } else { shade(fill, 0.55) };
    let under = [];
    let over = [];
    for s in [-1.0, 1.0] {
        let x = s * w / 2.0;
        for k in [0.0, 1.0] {
            under.push(thin(cubic([x - s * 6.0, 14.0], [x + s * (45.0 + 14.0 * k), 60.0], [x + s * (50.0 + 14.0 * k), h - 120.0], [x - s * 16.0, h - 18.0], 16), cord, 5.0));
        }
        let eyelet = circle(x - s * 16.0, h - 18.0, 8.0);
        eyelet.fill = "#c8c9cc";
        eyelet.stroke = "#6a6c70";
        eyelet.width = 1.0;
        let hole = circle(x - s * 16.0, h - 18.0, 4.0);
        hole.fill = cord;
        hole.stroke = "none";
        over += [eyelet, hole];
    }
    under.push(filled([[-w / 2.0, 0.0], [w / 2.0, 0.0], [w / 2.0, h], [-w / 2.0, h]], fill, ink));
    // The channel of the cord, gathered.
    under.push(seam([[-w / 2.0 + 2.0, 28.0], [w / 2.0 - 2.0, 28.0]], ink));
    let n = (w / 16.0).to_int();
    for i in 1..n {
        let x = -w / 2.0 + w * i.to_float() / n.to_float();
        let g = line(x, 3.0, x + (if i % 2 == 0 { 2.0 } else { -2.0 }), if i % 3 == 0 { 44.0 } else { 26.0 });
        g.stroke = ink;
        g.width = 0.6;
        g.opacity = 0.4;
        under.push(g);
    }
    #{ under: under, over: over, top: 50.0, side: 20.0, low: 38.0, up: 0.0 }
}

fn paper(w, h, fill, ink) {
    let up = 95.0;
    let x = 0.2 * w;
    let cord = shade(fill, -0.12);
    let under = band(loop_points(x, up - 8.0, 6.0), 5.0, shade(fill, -0.3), ink);
    under.push(filled([[-w / 2.0, 0.0], [w / 2.0, 0.0], [w / 2.0, h], [-w / 2.0, h]], fill, ink));
    // The top is folded in; the bottom folds along a line.
    for y in [35.0, h - 45.0] {
        let f = line(-w / 2.0, y, w / 2.0, y);
        f.stroke = ink;
        f.width = 0.6;
        f.opacity = 0.45;
        under.push(f);
    }
    let over = band(loop_points(x, up, 0.0), 5.0, cord, ink);
    #{ under: under, over: over, top: 15.0, side: 12.0, low: 15.0, up: up }
}

fn mockup(p, ctx) {
    let s = size_of(p);
    let w = s[0];
    let h = s[1];
    let fill = ctx.colour;
    let ink = if lightness(fill) > 0.25 { shade(fill, -0.45) } else { shade(fill, 0.35) };
    let panels = [];
    for side in ["Front", "Back"] {
        if p.view != "Front and back" && p.view != side { continue; }
        let b = if p.bag == "Tote bag" { tote(p, w, h, fill, ink) } else if p.bag == "Drawstring bag" { drawstring(w, h, fill, ink) } else { paper(w, h, fill, ink) };
        let x = w / 2.0 - b.side;
        let dims = [];
        if p.dims && panels.is_empty() {
            dims.push(dim(-w / 2.0, h, w / 2.0, h, -25.0));
            dims.push(dim(w / 2.0, h, w / 2.0, 0.0, if p.bag == "Drawstring bag" { -65.0 } else { -25.0 }));
            if b.up > 0.0 { dims.push(dim(w / 2.0, 0.0, w / 2.0, -b.up, -25.0)); }
        }
        panels.push(#{
            id: if side == "Front" { "front" } else { "back" },
            name: side,
            under: b.under, over: b.over,
            area: [[-x, b.top], [x, b.top], [x, h - b.low], [-x, h - b.low]],
            anchor: [0.0, (b.top + h - b.low) / 2.0],
            dims: dims,
        });
    }
    #{ panels: panels }
}
