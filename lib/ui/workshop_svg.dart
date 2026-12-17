/// Illustrated storybook workshop SVG assets and wall builders.
library;

import '../bounded_contexts/workshop/api.dart';
import 'workshop_characters_svg.dart';

export 'workshop_characters_svg.dart' show personSvgBody, portraitCrop;

const double wallX0 = 560;
const double wallDx = 400;
const double worldEnd = 3160;
const double floorY = 592;
const double rowScreenY = 96;
const double rowCommandY = 206;
const double rowEventY = 324;
const double rosaX = 800;
const double idrisX = 1960;

const _screenLabels = <int, (String title, String actor)>{
  0: ('Receive form', 'Rosa'),
  1: ('Price form', 'Idris'),
  2: ('Price card', 'Customer'),
  3: ('Work queue', 'Idris'),
  4: ('Workbench', 'Idris'),
  5: ('Return desk', 'Rosa'),
};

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
    ].map((r) => '<path d="M-31 0H31" stroke="#b9c6cc" stroke-width="1.2" transform="rotate($r)"/>').join();
    return '<g transform="translate($dx -38)"><circle r="37" fill="none" stroke="#2c2438" stroke-width="6.5"/>'
        '<circle r="32" fill="none" stroke="#d4dfe5" stroke-width="2.5"/>$spokes<circle r="5" fill="#d4dfe5"/></g>';
  }

  return '<g transform="translate($x $y) scale($scale)">${wheel(-62)}${wheel(62)}'
      '<path d="M-62-38L-30-96H36L-2-38zM-30-96L-2-38M62-38L34-108" fill="none" stroke="$color" stroke-width="7" stroke-linejoin="round" stroke-linecap="round"/>'
      '<path d="M-30-96l-4-14M-46-112h26M34-108l-4-14q14-8 24 2" fill="none" stroke="#2c2438" stroke-width="5.5" stroke-linecap="round"/>'
      '<circle cx="-2" cy="-38" r="10" fill="#d4dfe5"/>'
      '<path d="M-2-38l12 16M4-21h14" stroke="#2c2438" stroke-width="5" stroke-linecap="round"/></g>';
}

/// Arched storybook window showing a bright blue sky, sunlit meadow, trees, and distant castle spires.
String _windowSvg(int x) =>
    '<g transform="translate($x 78)">'
    '<rect x="-8" y="-8" width="216" height="270" rx="106" fill="#4e3d36" stroke="#2c2438" stroke-width="3"/>'
    '<clipPath id="w$x"><rect width="200" height="254" rx="98"/></clipPath>'
    '<g clip-path="url(#w$x)">'
    '<rect width="200" height="254" fill="url(#sky)"/>'
    // Soft clouds & distant castle silhouette
    '<ellipse cx="52" cy="64" rx="34" ry="12" fill="#fff" opacity=".75"/>'
    '<ellipse cx="148" cy="82" rx="38" ry="11" fill="#fff" opacity=".65"/>'
    '<g fill="#7d95ad" stroke="#4f6478" stroke-width="1">'
    '<rect x="136" y="106" width="16" height="44"/>'
    '<path d="M133 106l11-26 11 26z" fill="#4f74a8"/>'
    '<rect x="152" y="118" width="22" height="32"/>'
    '<rect x="122" y="122" width="14" height="28"/>'
    '<path d="M120 122l9-18 9 18z" fill="#4f74a8"/>'
    '</g>'
    // Misty distant forest & sunlit rolling green meadow
    '<path d="M0 176q45-24 95-10t105-12v100H0z" fill="#77b89c"/>'
    '<path d="M0 202q60-28 120-8t80-12v74H0z" fill="#68b86b"/>'
    '<path d="M0 226q70-22 140-6t60-6v40H0z" fill="#8fd674"/>'
    // Tree branch foliage in top-left corner of window
    '<path d="M-8 0h66q-8 30-32 42t-34 22z" fill="#4f8f54"/>'
    '<circle cx="32" cy="18" r="18" fill="#6fb364" opacity=".85"/>'
    '</g>'
    '<path d="M100 0v254M0 132h200" stroke="#4e3d36" stroke-width="7"/>'
    '<rect width="200" height="254" rx="98" fill="none" stroke="#2c2438" stroke-width="2.5"/>'
    '</g>';

String _escapeXml(String raw) =>
    raw.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

String _noteSvg(
  double x,
  double y,
  String title,
  String color, {
  String? top,
  bool settled = false,
  double halfW = 58,
  double halfH = 40,
  bool dashed = false,
}) {
  final words = title.split(' ');
  final lines = words.length < 2
      ? [title]
      : words.length == 2
      ? words
      : [words.sublist(0, (words.length / 2).ceil()).join(' '), words.sublist((words.length / 2).ceil()).join(' ')];
  final fontSize = halfW < 52 ? 15 : 18;
  final lineGap = halfW < 52 ? 17 : 20;
  final topEl = top == null
      ? ''
      : '<text y="${-halfH + 16}" font-size="${halfW < 52 ? 10 : 12}" style="font-weight:600">${_escapeXml(top)}</text>';
  final startY = top != null ? (lines.length > 1 ? 2 : 10) : (lines.length > 1 ? -4 : 6);
  final textEls = [
    for (var k = 0; k < lines.length; k++)
      '<text y="${startY + k * lineGap}" font-size="$fontSize">${_escapeXml(lines[k])}</text>',
  ].join();
  final cls = settled ? 'note settled' : 'note';
  final dash = dashed ? ' stroke-dasharray="6 4"' : '';
  return '<g transform="translate($x $y)"><g class="$cls">'
      '<path d="M-$halfW-${halfH}H${halfW}V${halfH - 8}L${halfW - 14} ${halfH}H-${halfW}z" fill="$color" stroke="#2c2438" stroke-width="1.6"$dash/>'
      '<path d="M$halfW ${halfH - 8}L${halfW - 14} $halfH ${halfW - 12} ${halfH - 12}z" fill="#0003"/>'
      '<rect x="-15" y="${-halfH - 6}" width="30" height="10" fill="#fffb" transform="rotate(-2)"/>'
      '$topEl$textEls</g></g>';
}

/// Wireframe screen sticky with an attached yellow actor sticky beside it.
String _screenWithActorSvg(double x, double y, String title, String actor, {bool settled = false}) {
  final cls = settled ? 'note settled' : 'note';
  return '<g transform="translate($x $y)" class="screen-sticky"><g class="$cls">'
      // White wireframe screen card
      '<rect x="-52" y="-28" width="112" height="56" rx="5" fill="#fffdf9" stroke="#2c2438" stroke-width="1.8"/>'
      '<path d="M-52-14H60" stroke="#2c2438" stroke-width="1.4"/>'
      '<circle cx="-43" cy="-21" r="2.2" fill="#e06c75"/>'
      '<circle cx="-35" cy="-21" r="2.2" fill="#e5c07b"/>'
      '<circle cx="-27" cy="-21" r="2.2" fill="#68b86b"/>'
      '<text x="4" y="4" font-size="13" style="font-weight:700">${_escapeXml(title)}</text>'
      '<rect x="-38" y="13" width="44" height="6" rx="2" fill="#dde5ee"/>'
      '<rect x="14" y="11" width="34" height="10" rx="3" fill="#79b6ff" stroke="#2c2438" stroke-width="1"/>'
      // Attached yellow actor sticky on the left edge
      '<g transform="translate(-62 -8) rotate(-4)" class="actor-sticky">'
      '<rect x="-24" y="-20" width="48" height="36" rx="2" fill="#ffe98a" stroke="#2c2438" stroke-width="1.4"/>'
      '<circle cx="0" cy="-10" r="4.5" fill="#2c2438"/>'
      '<path d="M-7 1q7-7 14 0" fill="none" stroke="#2c2438" stroke-width="1.8" stroke-linecap="round"/>'
      '<text x="0" y="12" font-size="9.5" style="font-weight:700">${_escapeXml(actor)}</text>'
      '</g></g></g>';
}

/// Automation or translation processor sticky with a gear emblem.
String _gearStickySvg(
  double x,
  double y,
  String title,
  String subtitle,
  String fill, {
  bool settled = false,
  bool removed = false,
}) {
  final cls = settled ? 'note settled' : 'note';
  final op = removed ? ' opacity="0.4"' : '';
  final dash = removed ? ' stroke-dasharray="6 4"' : '';
  final strike = removed
      ? '<path d="M-52-24L52 24M52-24L-52 24" stroke="#d63031" stroke-width="3.2"/>'
            '<rect x="-42" y="-44" width="84" height="17" rx="8" fill="#d63031"/>'
            '<text x="0" y="-32" font-size="10" fill="#fff">REMOVED</text>'
      : '';
  return '<g transform="translate($x $y)" class="gear-sticky"><g class="$cls">'
      '<g$op><rect x="-56" y="-28" width="112" height="56" rx="10" fill="$fill" stroke="#2c2438" stroke-width="1.8"$dash/>'
      '<g transform="translate(-36 0)" fill="none" stroke="#2c2438" stroke-width="1.8">'
      '<circle r="9" fill="#fffdf9"/>'
      '<circle r="3.2" fill="#2c2438"/>'
      '<path d="M0-13v4M0 9v4M-13 0h4M9 0h4M-9-9l3 3M6 6l3 3M9-9l-3 3M-6 6l-3 3" stroke-linecap="round"/>'
      '</g>'
      '<text x="14" y="-6" font-size="10" style="font-weight:600">${_escapeXml(subtitle)}</text>'
      '<text x="14" y="12" font-size="13" style="font-weight:700">${_escapeXml(title)}</text>'
      '</g>$strike</g></g>';
}

String buildBackgroundSvg() {
  final buf = StringBuffer()
    ..write(
      '<defs>'
      '<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#6dc2f5"/><stop offset=".65" stop-color="#b7e7fb"/><stop offset="1" stop-color="#eaf9ff"/></linearGradient>'
      '<linearGradient id="wallgrad" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#5d6b82"/><stop offset=".6" stop-color="#4e596e"/><stop offset="1" stop-color="#424a5e"/></linearGradient>'
      '<radialGradient id="glow"><stop stop-color="#fff8d6" stop-opacity=".48"/><stop offset="1" stop-color="#fff8d6" stop-opacity="0"/></radialGradient>'
      '<linearGradient id="cone" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#fff6cc" stop-opacity=".48"/><stop offset="1" stop-color="#fff6cc" stop-opacity="0"/></linearGradient>'
      '<linearGradient id="fl" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#a87c5a"/><stop offset="1" stop-color="#7c563d"/></linearGradient>'
      '</defs>'
      '<rect x="-900" y="-1600" width="5200" height="2200" fill="url(#wallgrad)"/>'
      '<rect x="-900" y="548" width="5200" height="1800" fill="url(#fl)"/>'
      '<path d="M-900 548H4300" stroke="#3c2d26" stroke-width="10"/>',
    );
  for (var i = 0; i < 14; i++) {
    buf.write('<path d="M${i * 300 - 560} 553l-60 130" stroke="#6c4933" stroke-width="4"/>');
  }
  buf
    ..write('<path d="M-900 12H4300" stroke="#3c2d26" stroke-width="26"/>')
    ..write(_windowSvg(60))
    ..write(_windowSvg(2960));
  for (final (x, kind) in [(470, 'w'), (1240, 't'), (1560, 'w'), (2360, 't'), (2700, 'w')]) {
    final shelf = kind == 'w'
        ? '<g fill="none" stroke="#8596ab" stroke-width="6.5"><circle cx="-60" cy="-34" r="27"/><circle cx="-6" cy="-34" r="27"/></g>'
              '<rect x="38" y="-44" width="50" height="38" fill="#a87c5a" stroke="#2c2438" stroke-width="1.8"/><path d="M38-30h50" stroke="#6c4933" stroke-width="4"/>'
        : '<path d="M-86-6v-40h34v40zM-40-6v-28h30v28z" fill="#a87c5a" stroke="#2c2438" stroke-width="1.6"/>'
              '<path d="M24-6q-4-44 16-60q-4 22 8 30q4-30 28-34q-14 18-10 36q10-10 22-8q-14 14-18 36z" fill="#5eb86e" stroke="#2c2438" stroke-width="1.4"/>'
              '<path d="M28-6h46l-6-22H34z" fill="#c95b45" stroke="#2c2438" stroke-width="1.5"/>';
    buf.write(
      '<g transform="translate($x 470)"><path d="M-110 0H110" stroke="#4e3d36" stroke-width="12"/>'
      '<path d="M-80 4v20M80 4v20" stroke="#3c2d26" stroke-width="8"/>$shelf</g>',
    );
  }
  buf.write('<path d="M410 46H2940" stroke="#3c2d26" stroke-width="10" stroke-linecap="round"/>');
  return buf.toString();
}

String buildMidgroundSvg() =>
    '<g><path d="M${rosaX - 190} 590v-92h130v92z" fill="#9c6f4e" stroke="#2c2438" stroke-width="2"/>'
    '<path d="M${rosaX - 200} 486h150v16h-150z" fill="#e0b583" stroke="#2c2438" stroke-width="2"/>'
    '<path d="M${rosaX - 180} 520h110M${rosaX - 180} 548h110" stroke="#6c4933" stroke-width="4"/>'
    '<path d="M${rosaX - 168} 486v-8h52v8zM${rosaX - 96} 486q0-18 14-18t14 18z" fill="#e6c26b" stroke="#2c2438" stroke-width="1.6"/></g>'
    '${_bikeSvg(idrisX + 150, floorY - 34, '#4f93e8', scale: 1.05)}'
    '<path d="M${idrisX + 150} 592v-98M${idrisX + 110} 592h80" stroke="#2c2438" stroke-width="8" stroke-linecap="round"/>'
    '${_bikeSvg(3030, floorY, '#ffa63d')}';

String buildWallSvg({
  required List<WallPlace> places,
  required bool ruleNote,
  required bool openQuestionNote,
  bool automationNote = false,
  bool translationNote = false,
  bool priceProblemAdded = false,
  bool quoteAutomationRemoved = false,
  bool declineSlicesAdded = false,
  required bool orderingStage,
  required bool hasSelectedNoteInHand,
  required Set<String> settledNotes,
}) {
  final buf = StringBuffer();
  for (var i = 0; i < 6; i++) {
    final a = i == 0 ? 420.0 : placeX(i) - 200;
    final b = i == 5 ? 2930.0 : placeX(i) + 200;
    final lit = places[i].factName != null;
    buf.write(
      '<g class="${lit ? 'lit' : ''}"><rect class="sheet" x="$a" y="50" width="${b - a}" height="340" shape-rendering="crispEdges"/></g>',
    );
  }
  for (var i = 0; i < 6; i++) {
    final x = placeX(i);
    final lit = places[i].factName != null;
    buf.write(
      '<g class="${lit ? 'lit' : ''}" style="pointer-events:none"><path class="cone" d="M${x - 26} 30L${x - 190} 592H${x + 190}L${x + 26} 30z" fill="url(#cone)"/></g>',
    );
  }
  // Subtle swimlane dividers: Screens & Actors | Commands & Views | Events
  buf
    ..write('<path d="M438 144H2912" fill="none" stroke="#2c243826" stroke-width="2" stroke-dasharray="7 6"/>')
    ..write('<path d="M438 264H2912M2900 256l14 8-14 8" fill="none" stroke="#2c243855" stroke-width="3"/>');
  for (var i = 0; i < 6; i++) {
    final x = placeX(i);
    final wp = places[i];
    if (wp.decisionName != null) {
      // Arrow DOWN from Screen sticky to blue Command sticky
      buf.write('<path d="M$x 125v38m-6-8l6 9 6-9" fill="none" stroke="#2c2438" stroke-width="2.6"/>');
    }
    if (wp.decisionName != null && wp.factName != null) {
      // Arrow DOWN from blue Command sticky to orange Event sticky
      buf.write('<path d="M$x 246v36m-6-8l6 9 6-9" fill="none" stroke="#2c2438" stroke-width="2.6"/>');
    }
    if (wp.factName != null) {
      buf.write(_noteSvg(x, rowEventY, wp.factName!, '#ffa63d', settled: settledNotes.contains('f:$i')));
    } else if (orderingStage) {
      final ready = hasSelectedNoteInHand ? 'ready' : '';
      buf.write(
        '<g class="hook $ready" role="button" tabindex="0" aria-label="Place ${i + 1}" data-h="$i">'
        '<rect x="${x - 58}" y="${rowEventY - 40}" width="116" height="80" rx="3"/>'
        '<text x="$x" y="${rowEventY + 11}" font-size="32">${i + 1}</text></g>',
      );
    } else {
      buf.write(
        '<rect x="${x - 58}" y="${rowEventY - 40}" width="116" height="80" fill="none" stroke="#2c243844" stroke-width="2.5" stroke-dasharray="9 7"/>',
      );
    }
    if (wp.decisionName != null) {
      final screenSpec = _screenLabels[i]!;
      buf
        ..write(
          _screenWithActorSvg(
            x,
            rowScreenY,
            screenSpec.$1,
            screenSpec.$2,
            settled: settledNotes.contains('c:$i'),
          ),
        )
        ..write(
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
      final nextScreenX = placeX(i + 1);
      // Event -> Read Model (upward), then Read Model -> Screen (upward to next screen; NEVER to a command!)
      buf
        ..write(
          '<path d="M${x + 60} 312Q$lx 292 $lx 248m-6 8l6-9 6 9" fill="none" stroke="#2c2438" stroke-width="2.6"/>',
        )
        ..write(
          '<path d="M$lx 165Q$lx 96 ${nextScreenX - 88} 96m-8-6l9 6-9 6" fill="none" stroke="#2c2438" stroke-width="2.6"/>',
        )
        ..write(
          _noteSvg(lx, rowCommandY, wp.listName!, '#7fdd92', top: 'read model', settled: settledNotes.contains('v:$i')),
        );
    }
  }
  if (ruleNote) {
    final cls = settledNotes.contains('rule') ? 'note settled' : 'note';
    buf.write(
      '<g transform="translate(${placeX(2) + 200} 326)"><g class="$cls">'
      '<path d="M-66-42H66V44H-66z" fill="#fff" stroke="#2c2438" stroke-width="2"/>'
      '<text y="-22" font-size="14">Rule (GWT)</text>'
      '<text y="-2" font-size="14" style="font-weight:500">No repair without</text>'
      '<text y="15" font-size="14" style="font-weight:500">an accepted price</text>'
      '<path d="M-8 24l16 14m0-14l-16 14" stroke="#c2185b" stroke-width="3.5"/></g></g>',
    );
  }
  if (automationNote) {
    final ax = placeX(1) + 200; // 1160
    final rmOp = quoteAutomationRemoved ? ' opacity="0.38"' : '';
    final rmDash = quoteAutomationRemoved;
    buf
      // Price proposed -> Quotes to send (todo list) -> Quote sender (gear) -> Send quote -> Quote sent
      ..write(
        '<g$rmOp>'
        '<path d="M${placeX(1) + 60} 312Q${ax - 68} 290 ${ax - 68} 248m-5 7l5-8 5 8" fill="none" stroke="#2c2438" stroke-width="2.4"${rmDash ? ' stroke-dasharray="5 4"' : ''}/>'
        '<path d="M${ax - 68} 166Q${ax - 68} 102 ${ax - 58} 102m-7-5l8 5-8 5" fill="none" stroke="#2c2438" stroke-width="2.4"${rmDash ? ' stroke-dasharray="5 4"' : ''}/>'
        '<path d="M${ax + 56} 102Q${ax + 68} 102 ${ax + 68} 164m-5-7l5 8 5-8" fill="none" stroke="#2c2438" stroke-width="2.4"${rmDash ? ' stroke-dasharray="5 4"' : ''}/>'
        '<path d="M${ax + 68} 246v36m-5-7l5 8 5-8" fill="none" stroke="#2c2438" stroke-width="2.4"${rmDash ? ' stroke-dasharray="5 4"' : ''}/>'
        '${_noteSvg(ax - 68, rowCommandY, 'Quotes to send', '#7fdd92', top: 'todo list', halfW: 46, halfH: 38, dashed: rmDash, settled: settledNotes.contains('auto'))}'
        '${_noteSvg(ax + 68, rowCommandY, 'Send quote', '#79b6ff', top: 'auto cmd', halfW: 46, halfH: 38, dashed: rmDash, settled: settledNotes.contains('auto'))}'
        '</g>',
      )
      ..write(
        _gearStickySvg(
          ax,
          rowScreenY,
          'Quote sender',
          'automation',
          '#d8b4fe',
          settled: settledNotes.contains('auto'),
          removed: quoteAutomationRemoved,
        ),
      )
      // Historical Quote sent event stays solid orange even after slice deletion!
      ..write(
        _noteSvg(
          ax + 68,
          rowEventY,
          'Quote sent',
          '#ffa63d',
          top: quoteAutomationRemoved ? 'history kept' : null,
          halfW: 46,
          halfH: 38,
          settled: settledNotes.contains('auto'),
        ),
      );
  }
  if (openQuestionNote) {
    final px = automationNote ? placeX(1) + 132 : placeX(1) + 200;
    final op = declineSlicesAdded ? ' opacity="0.35"' : '';
    buf.write(
      '<g$op>${_noteSvg(px, rowEventY, 'Customer says no?', '#ff7fab', top: declineSlicesAdded ? 'resolved' : 'open', halfW: automationNote ? 48 : 58, halfH: 38, dashed: declineSlicesAdded, settled: settledNotes.contains('pink'))}</g>',
    );
  }
  if (priceProblemAdded) {
    final cx = placeX(2); // 1360 (Price card)
    buf
      ..write(
        '<rect x="${cx - 94}" y="54" width="166" height="82" rx="10" fill="#dcfce7" fill-opacity=".42" stroke="#15803d" stroke-width="2.6"/>'
        '<rect x="${cx - 72}" y="46" width="144" height="17" rx="8" fill="#15803d"/>'
        '<text x="$cx" y="58" font-size="10" fill="#fff">ITER 2 · +problem</text>',
      )
      ..write(
        '<path d="M${placeX(0)} 364v12H${cx - 56}V136m-5 8l5-9 5 9" fill="none" stroke="#15803d" stroke-width="2.4" stroke-dasharray="6 4"/>'
        '<text x="${(placeX(0) + cx) / 2}" y="387" font-size="11" fill="#15803d">Event Store: Bike received.problem → Price card (only 1 slice updated)</text>',
      );
  }
  if (declineSlicesAdded) {
    const dx = 1898.0;
    const vx = 2028.0;
    buf
      ..write(
        '<rect x="1826" y="54" width="266" height="322" rx="10" fill="#fce7f3" fill-opacity=".45" stroke="#be185d" stroke-width="2.4"/>'
        '<rect x="1888" y="46" width="142" height="17" rx="8" fill="#be185d"/>'
        '<text x="1959" y="58" font-size="10" fill="#fff">ITER 3 · +2 NEW SLICES</text>',
      )
      ..write('<path d="M$dx 125v38m-5-7l5 8 5-8" fill="none" stroke="#be185d" stroke-width="2.4"/>')
      ..write('<path d="M$dx 244v38m-5-7l5 8 5-8" fill="none" stroke="#be185d" stroke-width="2.4"/>')
      ..write(
        '<path d="M${dx + 46} 316Q$vx 296 $vx 246m-5 7l5-8 5 8" fill="none" stroke="#be185d" stroke-width="2.4"/>',
      )
      ..write(
        _screenWithActorSvg(dx + 12, rowScreenY, 'Decline card', 'Customer', settled: settledNotes.contains('dec')),
      )
      ..write(
        _noteSvg(
          dx,
          rowCommandY,
          'Decline price',
          '#79b6ff',
          top: '+new cmd',
          halfW: 46,
          halfH: 38,
          settled: settledNotes.contains('dec'),
        ),
      )
      ..write(
        _noteSvg(
          dx,
          rowEventY,
          'Price declined',
          '#ffa63d',
          top: '+new event',
          halfW: 46,
          halfH: 38,
          settled: settledNotes.contains('dec'),
        ),
      )
      ..write(
        _noteSvg(
          vx,
          rowCommandY,
          'Declined bikes',
          '#7fdd92',
          top: '+new view',
          halfW: 48,
          halfH: 38,
          settled: settledNotes.contains('dec'),
        ),
      );
  }
  if (translationNote) {
    const tx = 2775.0;
    buf
      // External Payment captured -> Read Model (Payments todo) -> Translating Automation (Pay translator) -> Record payment -> Repair paid
      ..write('<path d="M2696 286v-40m-5 7l5-8 5 8" fill="none" stroke="#2c2438" stroke-width="2.4"/>')
      ..write('<path d="M2696 168V110q0-14 14-14h7m-7-5l8 5-8 5" fill="none" stroke="#2c2438" stroke-width="2.4"/>')
      ..write('<path d="M2831 96h14q10 0 10 10v58m-5-7l5 8 5-8" fill="none" stroke="#2c2438" stroke-width="2.4"/>')
      ..write('<path d="M2855 246v36m-5-7l5 8 5-8" fill="none" stroke="#2c2438" stroke-width="2.4"/>')
      ..write(
        _gearStickySvg(
          tx,
          rowScreenY,
          'Pay translator',
          'translation',
          '#99f6e4',
          settled: settledNotes.contains('trans'),
        ),
      )
      ..write(
        _noteSvg(
          2696,
          rowEventY,
          'Payment captured',
          '#ffbe76',
          top: 'external',
          halfW: 46,
          halfH: 38,
          dashed: true,
          settled: settledNotes.contains('trans'),
        ),
      )
      ..write(
        _noteSvg(
          2696,
          rowCommandY,
          'Payments todo',
          '#7fdd92',
          top: 'read model',
          halfW: 46,
          halfH: 38,
          settled: settledNotes.contains('trans'),
        ),
      )
      ..write(
        _noteSvg(
          2855,
          rowCommandY,
          'Record payment',
          '#79b6ff',
          top: 'local cmd',
          halfW: 46,
          halfH: 38,
          settled: settledNotes.contains('trans'),
        ),
      )
      ..write(
        _noteSvg(
          2855,
          rowEventY,
          'Repair paid',
          '#ffa63d',
          halfW: 46,
          halfH: 38,
          settled: settledNotes.contains('trans'),
        ),
      );
  }
  for (var i = 0; i < 6; i++) {
    final x = placeX(i);
    final lit = places[i].factName != null;
    buf.write(
      '<g class="${lit ? 'lit' : ''}" style="pointer-events:none">'
      '<path d="M$x-40v46" stroke="#3c2d26" stroke-width="5"/>'
      '<path d="M${x - 34} 34q4-30 34-30t34 30z" fill="#5da0f2" stroke="#2c2438" stroke-width="2"/>'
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
      '<ellipse rx="$shadowRx" ry="9" cy="3" fill="#2c2438" opacity=".35"/>$glow'
      '<g class="bob">${personSvgBody(id)}</g></g>';
}

String buildGoalMarkSvg(String? targetSpeaker) {
  if (targetSpeaker == null) return '';
  final x = targetSpeaker == 'rosa' ? rosaX : idrisX;
  return '<g transform="translate($x ${floorY - 246})"><g class="mark">'
      '<path d="M-22-44h44q6 0 6 6v26q0 6-6 6H8L0 6-8-6h-14q-6 0-6-6v-26q0-6 6-6z" fill="#fffaf3" stroke="#2c2438" stroke-width="2"/>'
      '<path d="M-12-25h.1M0-25h.1M12-25h.1" stroke="#2c2438" stroke-width="7" stroke-linecap="round"/></g></g>';
}
