// T-shirts, sweatshirts and hoodies for the product preview: the pieces in true size (mm, Y down), each in its own coordinates
// with x = 0 in the middle. A size is the flat width of the body (armpit to armpit), its length from the highest point of the
// shoulder and the length of the sleeve; typical unisex measures, makes differ by a few centimetres.

// [width, length, sleeve] in mm for XXS ... XXXL.
fn sizes(kind) {
    if kind == "T-shirt" {
        [[440, 660, 180], [460, 690, 190], [490, 710, 200], [520, 740, 210], [550, 760, 220], [580, 790, 230], [610, 810, 240], [640, 840, 250]]
    } else {
        [[480, 640, 580], [500, 660, 600], [530, 680, 620], [560, 710, 640], [590, 730, 660], [620, 760, 670], [650, 780, 680], [680, 800, 690]]
    }
}

fn size_index(s) {
    let all = ["XXS", "XS", "S", "M", "L", "XL", "XXL", "XXXL"];
    let i = all.index_of(s);
    if i < 0 { 3 } else { i }
}

// A cubic curve from a to d as points (without a).
fn cubic(a, b, c, d, n) {
    let out = [];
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

// The points mirrored across x = 0, in the opposite order.
fn mirror(pts) {
    let out = [];
    let n = pts.len();
    for i in 0..n {
        let p = pts[n - 1 - i];
        out.push([-p[0], p[1]]);
    }
    out
}

fn add(p, q) { [p[0] + q[0], p[1] + q[1]] }
fn mul(p, k) { [p[0] * k, p[1] * k] }

// The same line `d` mm to its left (on the screen, Y down: to the right of the way it goes when d < 0).
fn offset(pts, d) {
    let out = [];
    let n = pts.len();
    for i in 0..n {
        let a = pts[if i == 0 { 0 } else { i - 1 }];
        let b = pts[if i == n - 1 { n - 1 } else { i + 1 }];
        let dx = b[0] - a[0];
        let dy = b[1] - a[1];
        let l = sqrt(dx * dx + dy * dy);
        if l < 0.000001 { out.push(pts[i]); continue; }
        out.push([pts[i][0] + dy / l * d, pts[i][1] - dx / l * d]);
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

// Ribbing (a cuff, the waistband): a band from the line `a` to the line `b` (same number of points) with lines across.
fn rib(a, b, fill, ink) {
    let pts = a;
    let n = b.len();
    for i in 0..n { pts.push(b[n - 1 - i]); }
    let out = [filled(pts, fill, ink)];
    let steps = 0;
    let len = 0.0;
    for i in 1..a.len() {
        let dx = a[i][0] - a[i - 1][0];
        let dy = a[i][1] - a[i - 1][1];
        len += sqrt(dx * dx + dy * dy);
    }
    let k = (len / 7.0).to_int();
    if k > 1 && a.len() == 2 {
        for j in 1..k {
            let t = j.to_float() / k.to_float();
            let p = add(mul(a[0], 1.0 - t), mul(a[1], t));
            let q = add(mul(b[0], 1.0 - t), mul(b[1], t));
            let l = line(p[0], p[1], q[0], q[1]);
            l.stroke = ink;
            l.width = 0.4;
            l.opacity = 0.45;
            out.push(l);
        }
    }
    out
}

// Everything about the shape of one garment of one size.
fn measures(p) {
    let s = sizes(p.garment)[size_index(p.size)];
    let w = s[0].to_float();
    let l = s[1].to_float();
    let sl = s[2].to_float();
    let tee = p.garment == "T-shirt";
    let neck = 0.36 * w;
    #{
        tee: tee, w: w, l: l, sleeve: sl,
        neck: neck,
        // The front of the neck goes down this far; a hoodie's deeper, where the hood crosses.
        drop: if tee { 85.0 + 0.02 * w } else if p.garment == "Hoodie" { 115.0 } else { 80.0 },
        back_drop: 22.0,
        shoulder: if tee { 0.44 * w } else { 0.47 * w },
        slope: 38.0,
        armpit: if tee { 0.42 * w } else { 0.45 * w },
        rib: if tee { 0.0 } else { 65.0 },
        cuff: if tee { 0.0 } else { 60.0 },
        zip: !tee && p.zip,
        hood: p.garment == "Hoodie",
    }
}

// The sleeve as it lies beside the body: [shoulder point, end at the top, end at the bottom, armpit].
fn sleeve_points(m) {
    let sp = [m.shoulder, m.slope];
    let ua = [m.w / 2.0, m.armpit];
    if m.tee {
        let a = 30.0 * PI() / 180.0;
        let d = [cos(a), sin(a)];
        let so = add(sp, mul(d, m.sleeve));
        let si = add(so, mul([-sin(a), cos(a)], 0.36 * m.w));
        [sp, so, si, ua]
    } else {
        let a = 21.0 * PI() / 180.0;
        let d = [sin(a), cos(a)];
        let so = add(sp, mul(d, m.sleeve));
        let si = add(so, mul([-cos(a), sin(a)], 0.19 * m.w));
        [sp, so, si, ua]
    }
}

// The body (front or back) without the sleeves: the outline from the right side of the neck, round, to the neckline.
fn body_outline(m, back) {
    let n = m.neck / 2.0;
    let hem = [m.w / 2.0, m.l];
    let right = [[n, 0.0], [m.shoulder, m.slope], [m.w / 2.0, m.armpit], hem];
    let pts = right;
    pts += mirror(right);
    pts += neckline(m, back);
    pts
}

// The neckline from the left side of the neck to the right one.
fn neckline(m, back) {
    let n = m.neck / 2.0;
    let d = if back { m.back_drop } else { m.drop };
    let half = cubic([-n, 0.0], [-n, d * 0.75], [-n * 0.55, d], [0.0, d], 8);
    half + cubic([0.0, d], [n * 0.55, d], [n, d * 0.75], [n, 0.0], 8)
}

fn sleeve_shapes(m, fill, ink, left) {
    let s = sleeve_points(m);
    if left { s = mirror(s); s = [s[3], s[2], s[1], s[0]]; }
    let out = [filled(s, fill, ink)];
    if m.cuff > 0.0 {
        // The cuff: the last part of the sleeve, ribbed.
        let d = [s[1][0] - s[0][0], s[1][1] - s[0][1]];
        let dl = sqrt(d[0] * d[0] + d[1] * d[1]);
        let back = mul(d, -m.cuff / dl);
        out += rib([s[1], s[2]], [add(s[1], back), add(s[2], back)], shade(fill, -0.06), ink);
    } else {
        // The hem of a short sleeve: one row of stitches.
        let d = [s[1][0] - s[0][0], s[1][1] - s[0][1]];
        let dl = sqrt(d[0] * d[0] + d[1] * d[1]);
        let back = mul(d, -18.0 / dl);
        out.push(seam([add(s[1], back), add(s[2], back)], ink));
    }
    out
}

fn kangaroo(m, ink) {
    let top = m.l - m.rib - 250.0;
    let bottom = m.l - m.rib;
    let wb = 0.31 * m.w;
    let wt = 0.22 * m.w;
    let side = cubic([wt, top], [wt + 25.0, top + 90.0], [wb - 10.0, bottom - 110.0], [wb, bottom], 8);
    let pts = [[-wt, top], [wt, top]];
    pts += side;
    pts += mirror(cubic([wt, top], [wt + 25.0, top + 90.0], [wb - 10.0, bottom - 110.0], [wb, bottom], 8));
    let out = [];
    let o = polygon(pts);
    o.stroke = ink;
    o.width = 1.0;
    o.opacity = 0.8;
    out.push(o);
    out.push(seam(offset(side, 8.0), ink));
    out.push(seam(offset(mirror(side), 8.0), ink));
    out.push(seam([[-wt, top + 8.0], [wt, top + 8.0]], ink));
    out
}

fn zipper(m, fill, ink) {
    let top = m.drop;
    let bottom = m.l;
    let tape = filled([[-6.0, top], [6.0, top], [6.0, bottom], [-6.0, bottom]], shade(fill, -0.15), ink);
    tape.width = 0.6;
    let teeth = line(0.0, top, 0.0, bottom);
    teeth.stroke = shade(ink, -0.3);
    teeth.width = 3.0;
    teeth.dash = 1.5;
    let pull = rounded_rect(-7.0, top + 6.0, 14.0, 38.0, 4.0);
    pull.fill = "#9a9ca3";
    pull.stroke = "#55575c";
    pull.width = 0.8;
    [tape, teeth, pull]
}

fn drawstrings(m, fill) {
    let out = [];
    for side in [-1.0, 1.0] {
        let x = side * 42.0;
        let eyelet = circle(x, m.drop - 14.0, 5.0);
        eyelet.fill = "#c8c9cc";
        eyelet.stroke = "#6a6c70";
        eyelet.width = 0.8;
        let cord = polyline(cubic([x, m.drop - 14.0], [x + side * 6.0, m.drop + 80.0], [x - side * 4.0, m.drop + 180.0], [x + side * 10.0, m.drop + 280.0], 10));
        cord.stroke = shade(fill, if lightness(fill) > 0.5 { -0.2 } else { 0.25 });
        cord.width = 7.0;
        let tip = rect(x + side * 10.0 - 3.5, m.drop + 276.0, 7.0, 26.0);
        tip.fill = "#55575c";
        tip.stroke = "none";
        out += [eyelet, cord, tip];
    }
    out
}

// Where objects may go on the front or the back: the body inside its edges, under the neckline and above the hem or the waistband.
fn body_area(m, back) {
    let n = m.neck / 2.0 + 12.0;
    let d = (if back { m.back_drop } else { m.drop }) + 25.0;
    let low = m.l - (if m.rib > 0.0 { m.rib } else { 20.0 }) - 15.0;
    let x = m.w / 2.0 - 15.0;
    [[-n, 25.0], [-m.shoulder + 25.0, m.slope + 25.0], [-x, m.armpit + 20.0], [-x, low], [x, low], [x, m.armpit + 20.0], [m.shoulder - 25.0, m.slope + 25.0], [n, 25.0], [n * 0.5, d], [0.0, d + 6.0], [-n * 0.5, d]]
}

fn body_panel(p, m, fill, ink, back) {
    let under = [];
    let over = [];
    // A hood lies behind the neck.
    if m.hood && !back {
        let n = m.neck / 2.0;
        let hood = cubic([-n - 70.0, 45.0], [-n - 75.0, -35.0], [-90.0, -60.0], [0.0, -60.0], 10) + cubic([0.0, -60.0], [90.0, -60.0], [n + 75.0, -35.0], [n + 70.0, 45.0], 10);
        under.push(filled(hood, shade(fill, -0.1), ink));
    }
    under += sleeve_shapes(m, fill, ink, false);
    under += sleeve_shapes(m, fill, ink, true);
    under.push(filled(body_outline(m, back), fill, ink));
    // Inside the neck: the back of the garment, darker.
    let inner = neckline(m, back);
    let far = neckline(m, true);
    if !back {
        let pts = inner;
        let n = far.len();
        for i in 0..n { pts.push(far[n - 1 - i]); }
        under.push(filled(pts, shade(fill, -0.3), ink));
    }
    // The collar: a ribbed band along the neckline (a hoodie's is the edge of the hood).
    let band = if m.hood { 0.0 } else { 18.0 };
    if band > 0.0 {
        let a = neckline(m, back);
        let b = offset(a, band);
        let pts = a;
        let n = b.len();
        for i in 0..n { pts.push(b[n - 1 - i]); }
        under.push(filled(pts, shade(fill, -0.04), ink));
        under.push(seam(offset(a, band + 5.0), ink));
    }
    if m.hood && back {
        let n = m.neck / 2.0;
        let hood = [[-n - 30.0, -10.0]] + cubic([-n - 30.0, -10.0], [-n - 40.0, 200.0], [-110.0, 330.0], [0.0, 360.0], 10) + cubic([0.0, 360.0], [110.0, 330.0], [n + 40.0, 200.0], [n + 30.0, -10.0], 10);
        over.push(filled(hood, shade(fill, -0.05), ink));
        over.push(seam([[0.0, -10.0], [0.0, 355.0]], ink));
    }
    if m.hood && !back {
        // The hood's edge round the opening.
        let a = neckline(m, false);
        let b = offset(a, -14.0);
        let pts = a;
        let n = b.len();
        for i in 0..n { pts.push(b[n - 1 - i]); }
        under.push(filled(pts, shade(fill, -0.06), ink));
    }
    // Shoulder seams and the hem.
    let n = m.neck / 2.0;
    under.push(seam([[n, 0.0], [m.shoulder, m.slope]], ink));
    under.push(seam([[-n, 0.0], [-m.shoulder, m.slope]], ink));
    if m.rib > 0.0 {
        under += rib([[-m.w / 2.0, m.l], [m.w / 2.0, m.l]], [[-m.w / 2.0, m.l - m.rib], [m.w / 2.0, m.l - m.rib]], shade(fill, -0.06), ink);
    } else {
        under.push(seam([[-m.w / 2.0 + 2.0, m.l - 20.0], [m.w / 2.0 - 2.0, m.l - 20.0]], ink));
    }
    if !back {
        if p.pocket && !m.tee { over += kangaroo(m, ink); }
        if m.zip { over += zipper(m, fill, ink); }
        if m.hood { over += drawstrings(m, fill); }
    }
    let dims = [];
    if p.dims {
        let s = sleeve_points(m);
        let right = if s[1][0] > m.w / 2.0 { s[1][0] } else { m.w / 2.0 };
        if back {
            dims.push(dim(-m.shoulder, m.slope, m.shoulder, m.slope, 30.0 + m.slope));
        } else {
            dims.push(dim(-m.w / 2.0, m.armpit + 25.0, m.w / 2.0, m.armpit + 25.0, 0.0));
            dims.push(dim(m.w / 2.0, m.l, m.w / 2.0, 0.0, -(right - m.w / 2.0 + 35.0)));
            dims.push(dim(s[0][0], s[0][1], s[1][0], s[1][1], 25.0));
        }
    }
    let d = if back { m.back_drop } else { m.drop };
    #{
        id: if back { "back" } else { "front" },
        name: if back { "Back" } else { "Front" },
        under: under, over: over,
        area: body_area(m, back),
        // A print is usually centred a hand or two under the collar.
        anchor: [0.0, d + 0.22 * m.l],
        dims: dims,
    }
}

// A sleeve on its own, seen from the outside, the shoulder up.
fn sleeve_panel(p, m, fill, ink, left) {
    let top = if m.tee { 0.40 * m.w } else { 0.40 * m.w };
    let end = if m.tee { 0.36 * m.w } else { 0.19 * m.w };
    let len = m.sleeve;
    let cap = cubic([-top / 2.0, 70.0], [-top / 2.0 + 20.0, 10.0], [-top * 0.15, 0.0], [0.0, 0.0], 8) + cubic([0.0, 0.0], [top * 0.15, 0.0], [top / 2.0 - 20.0, 10.0], [top / 2.0, 70.0], 8);
    let pts = [[-top / 2.0, 70.0]] + cap + [[end / 2.0, len], [-end / 2.0, len]];
    let under = [filled(pts, fill, ink)];
    if m.cuff > 0.0 {
        let t = (len - m.cuff - 70.0) / (len - 70.0);
        let wc = top + (end - top) * t;
        under += rib([[-end / 2.0, len], [end / 2.0, len]], [[-wc / 2.0, len - m.cuff], [wc / 2.0, len - m.cuff]], shade(fill, -0.06), ink);
    } else {
        under.push(seam([[-end / 2.0 + 2.0, len - 18.0], [end / 2.0 - 2.0, len - 18.0]], ink));
    }
    let low = len - (if m.cuff > 0.0 { m.cuff } else { 18.0 }) - 12.0;
    let tl = top / 2.0 - 14.0;
    let bl = end / 2.0 - 8.0;
    let dims = [];
    if p.dims { dims.push(dim(top / 2.0, len, top / 2.0, 0.0, -25.0)); }
    #{
        id: if left { "left_sleeve" } else { "right_sleeve" },
        name: if left { "Left sleeve" } else { "Right sleeve" },
        under: under,
        area: [[-tl + 10.0, 60.0], [0.0, 28.0], [tl - 10.0, 60.0], [bl, low], [-bl, low]],
        anchor: [0.0, if m.tee { 0.5 * len } else { 0.35 * len }],
        dims: dims,
    }
}

// The hood seen from the side, the face to the left.
fn hood_panel(p, m, fill, ink) {
    let h = 330.0 + 0.06 * m.w;
    let d = 230.0 + 0.06 * m.w;
    let pts = [[0.0, h]] + cubic([0.0, h], [-8.0, h * 0.6], [-4.0, h * 0.25], [d * 0.18, 0.0], 10) + cubic([d * 0.18, 0.0], [d * 0.7, -10.0], [d, h * 0.25], [d, h * 0.62], 10) + cubic([d, h * 0.62], [d, h * 0.85], [d * 0.8, h], [d * 0.55, h], 8);
    let under = [filled(pts, fill, ink)];
    // The hem of the opening and the seam over the head.
    under.push(seam(offset(cubic([0.0, h], [-8.0, h * 0.6], [-4.0, h * 0.25], [d * 0.18, 0.0], 10), -14.0), ink));
    under.push(seam(cubic([d * 0.18, 0.0], [d * 0.7, -10.0], [d, h * 0.25], [d, h * 0.62], 10), ink));
    let dims = [];
    if p.dims {
        dims.push(dim(d, h, d, 0.0, -30.0));
        dims.push(dim(0.0, h, d * 0.55, h, -25.0));
    }
    #{
        id: "hood", name: "Hood",
        under: under,
        area: [[30.0, h - 30.0], [25.0, 40.0], [d * 0.45, 25.0], [d - 25.0, h * 0.3], [d - 25.0, h * 0.75], [d * 0.55, h - 30.0]],
        anchor: [d * 0.52, h * 0.45],
        dims: dims,
    }
}

fn mockup(p, ctx) {
    let m = measures(p);
    let fill = ctx.colour;
    // The lines: darker on a light colour, lighter on a dark one.
    let ink = if lightness(fill) > 0.25 { shade(fill, -0.45) } else { shade(fill, 0.35) };
    let panels = [];
    if p.view != "Back" { panels.push(body_panel(p, m, fill, ink, false)); }
    if p.view != "Front" { panels.push(body_panel(p, m, fill, ink, true)); }
    if p.sleeves {
        panels.push(sleeve_panel(p, m, fill, ink, true));
        panels.push(sleeve_panel(p, m, fill, ink, false));
    }
    if m.hood && p.hood { panels.push(hood_panel(p, m, fill, ink)); }
    #{ panels: panels }
}
