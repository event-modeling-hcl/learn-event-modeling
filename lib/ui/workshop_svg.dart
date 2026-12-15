/// Illustrated storybook workshop SVG assets and wall builders.
library;

import '../bounded_contexts/workshop/api.dart';
import 'workshop_characters_svg.dart';

export 'workshop_characters_svg.dart' show personSvgBody, portraitCrop;

const double wallX0 = 560;
const double wallDx = 400;
const double worldEnd = 3140;
const double floorY = 592;
const double rowCommandY = 122;
const double rowEventY = 274;
const double rosaX = 800;
const double idrisX = 1960;

double placeX(int zeroBasedIndex) => wallX0 + zeroBasedIndex * wallDx;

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
