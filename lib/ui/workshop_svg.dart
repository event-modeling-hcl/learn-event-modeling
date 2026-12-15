/// Illustrated workshop SVG assets extracted from `Eve's workshop.html`.
library;

import '../bounded_contexts/workshop/api.dart';

const double wallX0 = 560;
const double wallDx = 400;
const double worldEnd = 3140;
const double floorY = 592;
const double rowCommandY = 122;
const double rowEventY = 274;
const double rosaX = 800;
const double idrisX = 1960;

double placeX(int zeroBasedIndex) => wallX0 + zeroBasedIndex * wallDx;

const Map<String, String> portraitCrop = {
  'eve': '-62 -268 124 143',
  'rosa': '-48 -240 96 111',
  'idris': '-48 -238 96 111',
  'you': '-48 -222 96 111',
};

String _faceSvg(int x, int y, {String br = '#2a1029', String lip = '#8c2f45'}) =>
    '<g class="eyes"><ellipse cx="${x - 9}" cy="$y" rx="3.1" ry="4.2" fill="$br"/>'
    '<ellipse cx="${x + 9}" cy="$y" rx="3.1" ry="4.2" fill="$br"/></g>'
    '<path d="M${x - 15} ${y - 11}q6-5 12-1M${x + 3} ${y - 12}q6-4 12 1" fill="none" stroke="$br" stroke-width="2.4" stroke-linecap="round"/>'
    '<path d="M$x ${y + 2}q4 7-1 8" fill="none" stroke="#0003" stroke-width="2" stroke-linecap="round"/>'
    '<path class="mouth" d="M${x - 7} ${y + 15}q7 7 14 0q-7 3-14 0z" fill="$lip" stroke="$lip" stroke-width="1.6" stroke-linejoin="round"/>';

String _legsSvg(String pants, String shoes) =>
    '<g class="leg l"><path d="M-21-82h19l-1 76h-17z" fill="$pants"/>'
    '<path d="M-23-8h20q3 0 3 8h-27q0-7 4-8z" fill="$shoes"/></g>'
    '<g class="leg r"><path d="M2-82h19l-1 76h-17z" fill="$pants"/>'
    '<path d="M2-82h19l-1 76h-9z" fill="#0002"/>'
    '<path d="M1-8h19q5 1 6 8h-26z" fill="$shoes"/></g>';

String personSvgBody(String id) {
  return switch (id) {
    'eve' =>
      '<path d="M-33-214C-46-190-40-150-52-96c-4 18 16 26 24 8L-8-150h16l22 60c8 18 28 8 24-10C44-150 46-190 33-214z" fill="#b9add4"/>'
          '<path d="M-25-168C-38-120-48-60-70-3q70 14 140 0C48-60 38-120 25-168z" fill="#ead9fb"/>'
          '<path d="M6-168C10-110 22-50 30 5q22-2 40-8C48-60 38-120 25-168z" fill="#c9afe6"/>'
          '<path d="M-8-118C-14-70-22-30-28 4M4-112C6-70 8-30 8 7" fill="none" stroke="#b796d8" stroke-width="2.5" stroke-linecap="round"/>'
          '<path d="M-30-172q30 16 60 0c22 44 44 108 66 170q-22 6-36 3C50-62 32-112 12-146q-12 6-24 0C-32-112-50-62-60 1q-14 3-36-3c22-62 44-126 66-170z" fill="#1aa39f"/>'
          '<path d="M30-172c22 44 44 108 66 170q-22 6-36 3C50-62 32-112 12-146z" fill="#0f7f80"/>'
          '<path d="M-12-146q12 6 24 0" fill="none" stroke="#f2dfa0" stroke-width="4" stroke-linecap="round"/>'
          '<path d="M27-160c16 8 26 14 46 4l10 14c-24 18-46 14-62 2z" fill="#1aa39f"/>'
          '<path d="M72-156q10-12 18-7t-5 20z" fill="#8f5a3c"/>'
          '<path d="M-9-190h18v22q-9 10-18 0z" fill="#7b4a30"/>'
          '<path d="M-21-208C-32-220-46-228-56-231c4 14 16 28 36 34zM21-208c11-12 25-20 35-23-4 14-16 28-36 34z" fill="#8f5a3c"/>'
          '<path d="M-23-205q-12-11-22-17M23-205q12-11 22-17" stroke="#6b3d27" stroke-width="2.4" fill="none" stroke-linecap="round"/>'
          '<circle cx="-43" cy="-212" r="4" fill="none" stroke="#f2dfa0" stroke-width="2.4"/>'
          '<path d="M-23-212c0-40 46-40 46 0 0 26-12 38-23 38s-23-12-23-38z" fill="#9c6544"/>'
          '<path d="M8-240c10 4 15 14 15 28 0 26-12 38-23 38 18-12 18-46 8-66z" fill="#7b4a30" opacity=".5"/>'
          '<path d="M-27-200C-34-246-10-254 2-252c20 0 32 16 25 52-4-16-12-28-26-34-6 14-20 20-28 34z" fill="#d8cfec"/>'
          '<path d="M2-252c20 0 32 16 25 52-4-16-12-28-26-34z" fill="#b9add4"/>'
          '<g class="eyes"><path d="M-16-203q7-8 13 0q-6 5-13 0zM3-203q6-8 13 0q-7 5-13 0z" fill="#fff"/>'
          '<circle cx="-9.5" cy="-203.5" r="3.5" fill="#0f7f80"/><circle cx="9.5" cy="-203.5" r="3.5" fill="#0f7f80"/>'
          '<circle cx="-9.5" cy="-203.5" r="1.7" fill="#1b0d18"/><circle cx="9.5" cy="-203.5" r="1.7" fill="#1b0d18"/>'
          '<path d="M-19-206q10-8 17 2M19-206q-10-8-17 2" fill="none" stroke="#2a1029" stroke-width="2.3" stroke-linecap="round"/></g>'
          '<path d="M-17-214q7-5 13-2M17-214q-7-5-13-2" fill="none" stroke="#6f5f8a" stroke-width="2" stroke-linecap="round"/>'
          '<path d="M0-201q3 7-1 8" fill="none" stroke="#6b3d27" stroke-width="1.8" stroke-linecap="round"/>'
          '<path class="mouth" d="M-7-187q4-2 7 0q3-2 7 0q-7 8-14 0z" fill="#a8324f"/>'
          '<path d="M-17-194h.1M17-194h.1" stroke="#c97a5a" stroke-width="7" stroke-linecap="round" opacity=".45"/>'
          '<path d="M-25-196c-12 22-8 44-16 70-2 10 8 14 13 4 8-24 4-46 11-64z" fill="#d8cfec"/>'
          '<path d="M-32-176l12 3M-35-156l12 3M-39-136l12 3" stroke-width="6" stroke="#ffa63d"/>'
          '<path d="M-35-156l12 3" stroke-width="6" stroke="#79b6ff"/>'
          '<path d="M-39-136l12 3" stroke-width="6" stroke="#7fdd92"/>'
          '<g><g class="float"><path d="M84-214l25 5-5 25-25-5z" fill="#ffa63d"/></g>'
          '<g class="float"><path d="M116-192l22-7 7 22-22 7z" fill="#79b6ff"/></g>'
          '<g class="float"><path d="M104-250l20 2-2 20-20-2z" fill="#7fdd92"/></g></g>',
    'rosa' =>
      '${_legsSvg('#3b4d7a', '#5d2740')}'
          '<path d="M-36-150c-14 22-16 46-14 70h100c2-24 0-48-14-70q-36-16-72 0z" fill="#f2b632"/>'
          '<path d="M14-160c10 2 18 5 22 10 14 22 16 46 14 70H22C28-110 26-140 14-160z" fill="#d18f17"/>'
          '<path d="M-24-132h48l8 74q-32 8-64 0z" fill="#3f6fa8"/>'
          '<path d="M-20-132l-6-24M20-132l6-24" stroke="#3f6fa8" stroke-width="6"/>'
          '<path d="M-14-104h28v22q-14 6-28 0z" fill="#2f5688"/>'
          '<path d="M-40-146c-14 18-18 36-6 50l26 4 2-12-20-8 8-22z" fill="#f2b632"/>'
          '<path d="M40-146c14 18 18 36 6 50l-26 4-2-12 20-8-8-22z" fill="#d18f17"/>'
          '<rect x="-22" y="-112" width="42" height="28" rx="2" fill="#fffaf3" transform="rotate(-4)"/>'
          '<path d="M-14-102h24M-14-95h18" stroke="#b59cb3" stroke-width="2.5"/>'
          '<circle cx="-20" cy="-96" r="8" fill="#e8b08d"/><circle cx="20" cy="-98" r="8" fill="#d99b76"/>'
          '<path d="M-8-172h16v18q-8 8-16 0z" fill="#d99b76"/><circle cx="4" cy="-222" r="15" fill="#8f8a92"/>'
          '<path d="M-24-190c-6-34 54-34 48 0 2 10-2 14-4 16h-40c-4-4-6-8-4-16z" fill="#a9a3ad"/>'
          '<ellipse cy="-182" rx="21" ry="23" fill="#f0bd9b"/>'
          '<path d="M8-203c10 4 13 12 13 21 0 13-9 23-21 23 14-10 16-28 8-44z" fill="#d99b76" opacity=".6"/>'
          '<path d="M-23-188c2-22 44-24 46-1-10-2-18-6-24-12-6 8-12 11-22 13z" fill="#c3bec7"/>'
          '<g fill="none" stroke="#5d2740" stroke-width="2.2"><circle cx="-9" cy="-181" r="7.5"/>'
          '<circle cx="9" cy="-181" r="7.5"/><path d="M-2-182h4"/></g>${_faceSvg(0, -181)}',
    'idris' =>
      '${_legsSvg('#b3402f', '#2b0f2b')}'
          '<path d="M-32-158c-10 22-10 50-9 80h82c1-30 1-58-9-80q-32-12-64 0z" fill="#f4e4d4"/>'
          '<path d="M-25-136h50l5 62q-30 6-60 0z" fill="#c74e3a"/>'
          '<path d="M8-136h17l5 62q-9 3-18 3z" fill="#9c3424"/>'
          '<path d="M-20-136l-4-24M20-136l4-24" stroke="#c74e3a" stroke-width="7"/>'
          '<rect x="-12" y="-118" width="24" height="18" rx="2" fill="#9c3424"/>'
          '<path d="M-34-154c-16 16-22 42-16 68l13-2c-2-18 2-32 12-42z" fill="#f4e4d4"/>'
          '<circle cx="-43" cy="-80" r="8.5" fill="#6e4630"/>'
          '<path d="M34-154c18 10 24 30 20 50l-14-2c0-12-4-20-12-26z" fill="#dcc5b2"/>'
          '<circle cx="46" cy="-99" r="8.5" fill="#5b3826"/>'
          '<path d="M42-138l8 1-4 40-8-1z" fill="#9fb4bd"/>'
          '<path d="M36-150q10-12 20 2l-6 4-4-4-5 4z" fill="#9fb4bd"/>'
          '<path d="M-9-180h18v22q-9 8-18 0z" fill="#5b3826"/><ellipse cy="-194" rx="21" ry="25" fill="#7d5038"/>'
          '<path d="M8-217c10 4 13 13 13 23 0 14-9 25-21 25 14-10 17-32 8-48z" fill="#5b3826" opacity=".6"/>'
          '<path d="M-21-192c0 34 42 34 42 0-4 8-9 9-21 9s-17-1-21-9z" fill="#26151f"/>'
          '<path d="M-23-200c-4-36 50-36 46 0q-23-8-46 0z" fill="#2c8f8a"/>'
          '<path d="M-24-200q24-9 48 0v-8q-24-9-48 0z" fill="#1f6f6c"/>${_faceSvg(0, -192, br: '#1b0d18', lip: '#d98d84')}',
    _ =>
      '${_legsSvg('#4d5d8c', '#2b0f2b')}'
          '<path d="M-30-146c-9 20-10 44-9 68h78c1-24 0-48-9-68q-30-12-60 0z" fill="#3c78c9"/>'
          '<path d="M10-152c8 1 15 3 20 6 9 20 10 44 9 68H16C22-104 20-132 10-152z" fill="#2b5899"/>'
          '<path d="M0-150v72" stroke="#f4e4d4" stroke-width="3"/>'
          '<path d="M-31-144c-14 18-18 40-14 62l12-1c-1-16 2-28 10-38z" fill="#3c78c9"/>'
          '<path d="M31-144c14 18 18 40 14 62l-12-1c1-16-2-28-10-38z" fill="#2b5899"/>'
          '<circle cx="-39" cy="-77" r="7.5" fill="#e2a47f"/><circle cx="39" cy="-77" r="7.5" fill="#c98a66"/>'
          '<path d="M-8-166h16v18q-8 8-16 0z" fill="#c98a66"/><ellipse cy="-180" rx="20" ry="23" fill="#e9b08c"/>'
          '<path d="M-23-178c-6-36 20-34 26-32 22-2 24 18 20 32-4-10-8-14-14-18-10 6-22 6-32 18z" fill="#5a2c22"/>'
          '${_faceSvg(0, -178)}<path d="M-16-160q16 14 32 0l3 10q-19 12-38 0z" fill="#ffd1e0"/>',
  };
}

String portraitSvg(String speaker) {
  final crop = portraitCrop[speaker] ?? portraitCrop['eve']!;
  return '<svg viewBox="$crop" aria-hidden="true">${personSvgBody(speaker)}</svg>';
}

String _bikeSvg(double x, double y, String color, {double scale = 1}) {
  String wheel(int dx) {
    final spokes = [
      0,
      30,
      60,
      90,
      120,
      150,
    ].map((r) => '<path d="M-31 0H31" stroke="#cbb9c9" stroke-width="1" transform="rotate($r)"/>').join();
    return '<g transform="translate($dx -38)"><circle r="37" fill="none" stroke="#1d0a1d" stroke-width="7"/>'
        '<circle r="32" fill="none" stroke="#cbb9c9" stroke-width="2.5"/>$spokes<circle r="5" fill="#cbb9c9"/></g>';
  }

  return '<g transform="translate($x $y) scale($scale)">${wheel(-62)}${wheel(62)}'
      '<path d="M-62-38L-30-96H36L-2-38zM-30-96L-2-38M62-38L34-108" fill="none" stroke="$color" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>'
      '<path d="M-30-96l-4-14M-46-112h26M34-108l-4-14q14-8 24 2" fill="none" stroke="#1d0a1d" stroke-width="6" stroke-linecap="round"/>'
      '<circle cx="-2" cy="-38" r="10" fill="#cbb9c9"/>'
      '<path d="M-2-38l12 16M4-21h14" stroke="#1d0a1d" stroke-width="5" stroke-linecap="round"/></g>';
}

String _windowSvg(int x) =>
    '<g transform="translate($x 80)"><rect x="-8" y="-8" width="216" height="266" rx="106" fill="#2b0f2b"/>'
    '<clipPath id="w$x"><rect width="200" height="250" rx="98"/></clipPath>'
    '<g clip-path="url(#w$x)"><rect width="200" height="250" fill="url(#sky)"/>'
    '<circle cx="134" cy="92" r="24" fill="#fff0d2"/>'
    '<path d="M0 190l24-58 18 40 26-76 26 70 20-40 24 52 22-64 40 90v60H0z" fill="#a3476f"/>'
    '<path d="M0 220l30-60 22 44 30-70 28 66 30-44 30 56 30-30v80H0z" fill="#5a2350"/></g>'
    '<path d="M100 0v250M0 130h200" stroke="#2b0f2b" stroke-width="7"/></g>';

String _escapeXml(String raw) =>
    raw.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

String _noteSvg(double x, double y, String title, String color, {String? top, bool settled = false}) {
  final words = title.split(' ');
  final lines = words.length < 2
      ? [title]
      : words.length == 2
      ? words
      : [words.sublist(0, (words.length / 2).ceil()).join(' '), words.sublist((words.length / 2).ceil()).join(' ')];
  final topEl = top == null ? '' : '<text y="-28" font-size="13" style="font-weight:500">${_escapeXml(top)}</text>';
  final textEls = [
    for (var k = 0; k < lines.length; k++)
      '<text y="${(top != null ? 4 : (lines.length > 1 ? -4 : 8)) + k * 23}" font-size="21">${_escapeXml(lines[k])}</text>',
  ].join();
  final cls = settled ? 'note settled' : 'note';
  return '<g transform="translate($x $y)"><g class="$cls">'
      '<path d="M-66-50H66V44L48 52H-66z" fill="$color"/>'
      '<path d="M66 44L48 52 50 38z" fill="#0003"/>'
      '<rect x="-18" y="-57" width="36" height="13" fill="#fff9" transform="rotate(-2)"/>'
      '$topEl$textEls</g></g>';
}

String buildBackgroundSvg() {
  final buf = StringBuffer()
    ..write(
      '<defs>'
      '<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#7b3f8c"/><stop offset=".6" stop-color="#f07f7f"/><stop offset="1" stop-color="#ffd08a"/></linearGradient>'
      '<radialGradient id="glow"><stop stop-color="#fff6c9" stop-opacity=".42"/><stop offset="1" stop-color="#fff6c9" stop-opacity="0"/></radialGradient>'
      '<linearGradient id="cone" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#fff6c9" stop-opacity=".5"/><stop offset="1" stop-color="#fff6c9" stop-opacity="0"/></linearGradient>'
      '<linearGradient id="fl" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#8c4561"/><stop offset="1" stop-color="#5c2746"/></linearGradient>'
      '</defs>'
      '<rect x="-900" y="-1600" width="5200" height="2200" fill="#4b1f47"/>'
      '<rect x="-900" y="548" width="5200" height="1800" fill="url(#fl)"/>'
      '<path d="M-900 548H4300" stroke="#2b0f2b" stroke-width="10"/>',
    );
  for (var i = 0; i < 14; i++) {
    buf.write('<path d="M${i * 300 - 560} 553l-60 130" stroke="#5c2746" stroke-width="4"/>');
  }
  buf
    ..write('<path d="M-900 12H4300" stroke="#2b0f2b" stroke-width="26"/>')
    ..write(_windowSvg(60))
    ..write(_windowSvg(2960));
  for (final (x, kind) in [(470, 'w'), (1240, 't'), (1560, 'w'), (2360, 't'), (2700, 'w')]) {
    final shelf = kind == 'w'
        ? '<g fill="none" stroke="#7d4a78" stroke-width="7"><circle cx="-60" cy="-34" r="27"/><circle cx="-6" cy="-34" r="27"/></g>'
              '<rect x="38" y="-44" width="50" height="38" fill="#8c4561"/><path d="M38-30h50" stroke="#5c2746" stroke-width="4"/>'
        : '<path d="M-86-6v-40h34v40zM-40-6v-28h30v28z" fill="#8c4561"/>'
              '<path d="M24-6q-4-44 16-60q-4 22 8 30q4-30 28-34q-14 18-10 36q10-10 22-8q-14 14-18 36z" fill="#3f7f5f"/>'
              '<path d="M28-6h46l-6-22H34z" fill="#c74e3a"/>';
    buf.write(
      '<g transform="translate($x 470)"><path d="M-110 0H110" stroke="#2b0f2b" stroke-width="12"/>'
      '<path d="M-80 4v20M80 4v20" stroke="#2b0f2b" stroke-width="8"/>$shelf</g>',
    );
  }
  buf.write('<path d="M410 46H2910" stroke="#2b0f2b" stroke-width="10" stroke-linecap="round"/>');
  return buf.toString();
}

String buildMidgroundSvg() =>
    '<g><path d="M${rosaX - 190} 590v-92h130v92z" fill="#8c4561"/>'
    '<path d="M${rosaX - 200} 486h150v16h-150z" fill="#d9a06f"/>'
    '<path d="M${rosaX - 180} 520h110M${rosaX - 180} 548h110" stroke="#5c2746" stroke-width="4"/>'
    '<path d="M${rosaX - 168} 486v-8h52v8zM${rosaX - 96} 486q0-18 14-18t14 18z" fill="#f2b632"/></g>'
    '${_bikeSvg(idrisX + 150, floorY - 34, '#2c8f8a', scale: 1.05)}'
    '<path d="M${idrisX + 150} 592v-98M${idrisX + 110} 592h80" stroke="#1d0a1d" stroke-width="8" stroke-linecap="round"/>'
    '${_bikeSvg(3030, floorY, '#f2b632')}';

String buildWallSvg({
  required List<WallPlace> places,
  required bool ruleNote,
  required bool openQuestionNote,
  required bool orderingStage,
  required bool hasSelectedNoteInHand,
  required Set<String> settledNotes,
}) {
  final buf = StringBuffer();
  for (var i = 0; i < 6; i++) {
    final a = i == 0 ? 420.0 : placeX(i) - 200;
    final b = i == 5 ? 2900.0 : placeX(i) + 200;
    final lit = places[i].factName != null;
    buf.write(
      '<g class="${lit ? 'lit' : ''}"><rect class="sheet" x="$a" y="50" width="${b - a}" height="312" shape-rendering="crispEdges"/></g>',
    );
  }
  for (var i = 0; i < 6; i++) {
    final x = placeX(i);
    final lit = places[i].factName != null;
    buf.write(
      '<g class="${lit ? 'lit' : ''}" style="pointer-events:none"><path class="cone" d="M${x - 26} 30L${x - 190} 592H${x + 190}L${x + 26} 30z" fill="url(#cone)"/></g>',
    );
  }
  buf.write('<path d="M440 198H2870M2858 190l14 8-14 8" fill="none" stroke="#2a102955" stroke-width="3"/>');
  for (var i = 0; i < 6; i++) {
    final x = placeX(i);
    final wp = places[i];
    if (wp.decisionName != null && wp.factName != null) {
      buf.write('<path d="M$x 174v46m-7-9l7 10 7-10" fill="none" stroke="#2a1029" stroke-width="3"/>');
    }
    if (wp.factName != null) {
      buf.write(_noteSvg(x, rowEventY, wp.factName!, '#ffa63d', settled: settledNotes.contains('f:$i')));
    } else if (orderingStage) {
      final ready = hasSelectedNoteInHand ? 'ready' : '';
      buf.write(
        '<g class="hook $ready" role="button" tabindex="0" aria-label="Place ${i + 1}" data-h="$i">'
        '<rect x="${x - 66}" y="${rowEventY - 50}" width="132" height="102" rx="3"/>'
        '<text x="$x" y="${rowEventY + 12}" font-size="34">${i + 1}</text></g>',
      );
    } else {
      buf.write(
        '<rect x="${x - 66}" y="${rowEventY - 50}" width="132" height="102" fill="none" stroke="#2a102944" stroke-width="2.5" stroke-dasharray="9 7"/>',
      );
    }
    if (wp.decisionName != null) {
      buf.write(
        _noteSvg(
          x,
          rowCommandY,
          wp.decisionName!,
          '#79b6ff',
          top: wp.decisionActor,
          settled: settledNotes.contains('c:$i'),
        ),
      );
    }
    if (wp.listName != null) {
      final lx = x + 200;
      buf.write(
        '<path d="M${x + 70} 262Q$lx 240 $lx 180m-7 9l7-10 7 10M${lx + 68} 122h54m-9-7l10 7-10 7" fill="none" stroke="#2a1029" stroke-width="3"/>',
      );
      buf.write(
        _noteSvg(lx, rowCommandY, wp.listName!, '#7fdd92', top: 'list', settled: settledNotes.contains('v:$i')),
      );
    }
  }
  if (ruleNote) {
    final cls = settledNotes.contains('rule') ? 'note settled' : 'note';
    buf.write(
      '<g transform="translate(${placeX(2) + 200} 280)"><g class="$cls">'
      '<path d="M-72-50H72V56H-72z" fill="#fff" stroke="#2a1029" stroke-width="2"/>'
      '<text y="-28" font-size="16">Rule</text>'
      '<text y="-4" font-size="16" style="font-weight:500">No repair without</text>'
      '<text y="16" font-size="16" style="font-weight:500">an accepted price</text>'
      '<path d="M-9 30l18 16m0-16l-18 16" stroke="#c2185b" stroke-width="4"/></g></g>',
    );
  }
  if (openQuestionNote) {
    buf.write(
      _noteSvg(
        placeX(1) + 200,
        rowEventY,
        'Customer says no?',
        '#ff7fab',
        top: 'open',
        settled: settledNotes.contains('pink'),
      ),
    );
  }
  for (var i = 0; i < 6; i++) {
    final x = placeX(i);
    final lit = places[i].factName != null;
    buf.write(
      '<g class="${lit ? 'lit' : ''}" style="pointer-events:none">'
      '<path d="M$x-40v46" stroke="#2b0f2b" stroke-width="5"/>'
      '<path d="M${x - 34} 34q4-30 34-30t34 30z" fill="#2c8f8a"/>'
      '<ellipse class="bulb" cx="$x" cy="35" rx="24" ry="8"/></g>',
    );
  }
  return buf.toString();
}

String buildPersonGroupSvg(String id, double x, {bool walking = false, bool talking = false}) {
  final classes = ['person', if (walking) 'walk', if (talking) 'talk'].join(' ');
  final shadowRx = id == 'eve' ? 84 : 46;
  final glow = id == 'eve' ? '<circle cy="-150" r="170" fill="url(#glow)"/>' : '';
  return '<g id="p-$id" transform="translate($x $floorY)" class="$classes" data-p="$id">'
      '<ellipse rx="$shadowRx" ry="9" cy="3" fill="#2b0f2b" opacity=".45"/>$glow'
      '<g class="bob">${personSvgBody(id)}</g></g>';
}

String buildGoalMarkSvg(String? targetSpeaker) {
  if (targetSpeaker == null) return '';
  final x = targetSpeaker == 'rosa' ? rosaX : idrisX;
  return '<g transform="translate($x ${floorY - 246})"><g class="mark">'
      '<path d="M-22-44h44q6 0 6 6v26q0 6-6 6H8L0 6-8-6h-14q-6 0-6-6v-26q0-6 6-6z" fill="#fffaf3"/>'
      '<path d="M-12-25h.1M0-25h.1M12-25h.1" stroke="#2a1029" stroke-width="7" stroke-linecap="round"/></g></g>';
}
