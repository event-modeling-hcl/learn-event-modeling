/// Full Event Modeling board SVG asset covering Iterations 1, 2, and 3.
library;

String _esc(String raw) =>
    raw.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

String _box(
  double x,
  double y,
  double w,
  double h,
  String fill,
  String l1, {
  String? l2,
  String? tag,
  bool dashed = false,
  double op = 1.0,
  String stroke = '#2c2438',
  double sw = 1.6,
}) {
  final cx = x + w / 2;
  final tagEl = tag == null
      ? ''
      : '<text x="$cx" y="${y + 13}" text-anchor="middle" font-size="9" font-weight="700" fill="#2c2438" opacity=".78">${_esc(tag)}</text>';
  final y1 = l2 == null ? (tag == null ? y + h / 2 + 4 : y + h / 2 + 7) : (tag == null ? y + h / 2 - 2 : y + h / 2 + 2);
  final l2El = l2 == null
      ? ''
      : '<text x="$cx" y="${y1 + 13}" text-anchor="middle" font-size="11" font-weight="700" fill="#2c2438">${_esc(l2)}</text>';
  final dAttr = dashed ? ' stroke-dasharray="5 3"' : '';
  return '<g opacity="$op"><rect x="$x" y="$y" width="$w" height="$h" rx="4" fill="$fill" stroke="$stroke" stroke-width="$sw"$dAttr/>'
      '$tagEl<text x="$cx" y="$y1" text-anchor="middle" font-size="11" font-weight="700" fill="#2c2438">${_esc(l1)}</text>$l2El</g>';
}

String _screen(double x, double y, String title, String actor, {double op = 1.0, String stroke = '#2c2438'}) =>
    '<g opacity="$op">'
    '<rect x="$x" y="$y" width="90" height="44" rx="5" fill="#fffdf9" stroke="$stroke" stroke-width="1.6"/>'
    '<path d="M$x ${y + 11}h90" stroke="$stroke" stroke-width="1.2"/>'
    '<circle cx="${x + 7}" cy="${y + 5.5}" r="1.8" fill="#e06c75"/>'
    '<circle cx="${x + 13}" cy="${y + 5.5}" r="1.8" fill="#e5c07b"/>'
    '<circle cx="${x + 19}" cy="${y + 5.5}" r="1.8" fill="#68b86b"/>'
    '<text x="${x + 45}" y="${y + 27}" text-anchor="middle" font-size="10.5" font-weight="700" fill="#2c2438">${_esc(title)}</text>'
    '<rect x="${x + 12}" y="${y + 33}" width="32" height="5" rx="2" fill="#dce5ef"/>'
    '<rect x="${x + 52}" y="${y + 31}" width="26" height="8" rx="2" fill="#79b6ff" stroke="#2c2438" stroke-width=".9"/>'
    '<rect x="${x - 20}" y="${y - 12}" width="44" height="19" rx="2" fill="#ffe98a" stroke="#2c2438" stroke-width="1.2"/>'
    '<text x="${x + 2}" y="${y + 1}" text-anchor="middle" font-size="8.5" font-weight="700" fill="#2c2438">${_esc(actor)}</text></g>';

String _gear(double x, double y, String title, String fill, {double op = 1.0, bool deleted = false}) {
  final strike = deleted
      ? '<path d="M${x - 4} ${y - 4}L${x + 94} ${y + 46}M${x + 94} ${y - 4}L${x - 4} ${y + 46}" stroke="#d63031" stroke-width="2.6"/>'
      : '';
  return '<g opacity="$op">'
      '<rect x="$x" y="$y" width="90" height="42" rx="9" fill="$fill" stroke="#2c2438" stroke-width="1.6"${deleted ? ' stroke-dasharray="5 3"' : ''}/>'
      '<circle cx="${x + 18}" cy="${y + 21}" r="7" fill="#fffdf9" stroke="#2c2438" stroke-width="1.5"/>'
      '<circle cx="${x + 18}" cy="${y + 21}" r="2.4" fill="#2c2438"/>'
      '<text x="${x + 56}" y="${y + 25}" text-anchor="middle" font-size="10" font-weight="700" fill="#2c2438">${_esc(title)}</text>$strike</g>';
}

String _arr(String d, {String color = '#2c2438', double op = 1.0, bool dashed = false}) =>
    '<path d="$d" fill="none" stroke="$color" stroke-width="1.8" opacity="$op"${dashed ? ' stroke-dasharray="4 3"' : ''} marker-end="url(#fb-arr)"/>';

/// Screen (with Actor) -> Command -> Event vertical column.
String _sliceCol(
  double x,
  String scr,
  String actor,
  String c1,
  String c2,
  String e1,
  String e2, {
  double op = 1.0,
  double? evOp,
  double? scrOp,
  String? cmdTag,
  String stroke = '#2c2438',
  double w = 90,
}) {
  final cx = x + w / 2;
  return '${_screen(x, 66, scr, actor, op: scrOp ?? op, stroke: stroke)}'
      '${_arr('M$cx 110V140', op: op)}'
      '${_box(x, 144, w, 50, '#79b6ff', c1, l2: c2, tag: cmdTag, op: op)}'
      '${_arr('M$cx 194V232', op: op)}'
      '${_box(x, 236, w, 44, '#ffa63d', e1, l2: e2, op: evOp ?? op)}';
}

/// Builds the complete Event Modeling board SVG for Iteration 1, 2, or 3.
String buildFullBoardSvg({required int iteration}) {
  final isV2 = iteration == 2;
  final isV3 = iteration == 3;
  final dim = isV2 ? 0.42 : 1.0;
  final qOp = isV3 ? 0.36 : dim;
  final title = switch (iteration) {
    2 => 'Iteration 2 — ~1 slice updated (price_to_accept) · 0 added · 0 removed · 11 untouched',
    3 => 'Iteration 3 — -1 slice removed (send_price_quote) · +2 added (decline_price, declined_bikes)',
    _ => 'Iteration 1 — +12 vertical slices added (Bicycle Repair Shop Blueprint)',
  };

  final buf = StringBuffer()
    ..write(
      '<svg class="blueprint-svg" viewBox="0 0 1310 442" role="img" aria-label="Full Event Modeling board for Iteration $iteration">'
      '<defs><marker id="fb-arr" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto">'
      '<path d="M0 1L9 5L0 9z" fill="#2c2438"/></marker></defs>'
      '<rect width="1310" height="442" rx="12" fill="#fcfaf5" stroke="#2c2438" stroke-width="2"/>'
      '<rect x="10" y="34" width="1290" height="80" rx="6" fill="#f3f6fb"/>'
      '<rect x="10" y="118" width="1290" height="90" rx="6" fill="#f9f7f2"/>'
      '<rect x="10" y="212" width="1290" height="84" rx="6" fill="#fff4e6"/>'
      '<rect x="10" y="302" width="1290" height="60" rx="6" fill="#eef9f7"/>'
      '<text x="20" y="23" font-size="13" font-weight="700" fill="#2c2438">$title</text>'
      '<text x="1288" y="47" text-anchor="end" font-size="10" font-weight="700" fill="#51607a">SCREENS, ACTORS &amp; GEARS</text>'
      '<text x="18" y="132" font-size="10" font-weight="700" fill="#51607a">COMMANDS (BLUE) &amp; READ MODELS (GREEN)</text>'
      '<text x="18" y="227" font-size="10" font-weight="700" fill="#b45309">INTERNAL EVENTS — repair_shop (Event Store)</text>'
      '<text x="18" y="317" font-size="10" font-weight="700" fill="#0f766e">EXTERNAL SYSTEM — payment_gateway (Card Terminal)</text>',
    );

  if (isV2) {
    buf.write(
      '<rect x="444" y="38" width="142" height="166" rx="8" fill="#dcfce7" fill-opacity=".65" stroke="#15803d" stroke-width="2.6"/>'
      '<text x="515" y="51" text-anchor="middle" font-size="9.5" font-weight="700" fill="#15803d">ONLY SLICE REBUILT</text>',
    );
  }
  if (isV3) {
    buf.write(
      '<rect x="648" y="36" width="168" height="252" rx="8" fill="#fce7f3" fill-opacity=".6" stroke="#be185d" stroke-width="2.2"/>'
      '<text x="732" y="48" text-anchor="middle" font-size="9.5" font-weight="700" fill="#be185d">NEW IN ITER 3</text>',
    );
  }

  final v2Stroke = isV2 ? '#15803d' : '#2c2438';
  final evOp = isV2 ? 1.0 : dim;
  buf
    ..write(_sliceCol(40, 'Receive form', 'Rosa', 'Receive', 'bike', 'Bike', 'received', op: dim, evOp: evOp))
    ..write(_arr('M130 258Q178 258 178 198', op: dim))
    ..write(_box(138, 144, 82, 50, '#7fdd92', 'Bikes to', l2: 'check', tag: 'read model', op: dim))
    ..write(_arr('M179 144Q179 82 222 82', op: dim))
    ..write(_sliceCol(232, 'Price form', 'Idris', 'Propose', 'price', 'Price', 'proposed', op: dim, evOp: evOp))
    ..write(_arr('M322 254Q360 254 360 198', op: qOp, dashed: isV3))
    ..write(_box(330, 144, 62, 50, '#7fdd92', 'Quotes', l2: 'todo', op: qOp, dashed: isV3))
    ..write(_arr('M361 144V112', op: qOp, dashed: isV3))
    ..write(_gear(342, 66, 'Quote bot', '#d8b4fe', op: qOp, deleted: isV3))
    ..write(_arr('M414 108V140', op: qOp, dashed: isV3))
    ..write(_box(396, 144, 52, 50, '#79b6ff', 'Send', l2: 'quote', op: qOp, dashed: isV3))
    ..write(_arr('M422 194V232', op: qOp, dashed: isV3))
    ..write(
      _box(396, 236, 66, 44, '#ffa63d', 'Quote', l2: 'sent', tag: isV3 ? 'history kept' : null, op: isV3 ? 1.0 : dim),
    )
    ..write(_arr('M292 280V290H498V198', color: v2Stroke))
    ..write(
      _box(
        454,
        144,
        88,
        50,
        '#7fdd92',
        'Price to',
        l2: isV2 ? 'accept +prob' : 'accept',
        tag: isV2 ? 'v2 fixed' : 'read model',
        stroke: v2Stroke,
        sw: isV2 ? 2.4 : 1.6,
      ),
    )
    ..write(_arr('M498 144Q498 88 544 88', color: v2Stroke))
    ..write(
      _sliceCol(
        554,
        'Price card',
        'Customer',
        'Accept',
        'price',
        'Price',
        'accepted',
        op: dim,
        scrOp: 1.0,
        stroke: v2Stroke,
      ),
    );

  if (isV2) {
    buf.write(
      '<path d="M85 280V294H482V198" fill="none" stroke="#15803d" stroke-width="2.2" stroke-dasharray="5 3" marker-end="url(#fb-arr)"/>'
      '<text x="278" y="305" text-anchor="middle" font-size="9.5" font-weight="700" fill="#15803d">reads bike_received.problem from Event Store</text>',
    );
  }
  if (isV3) {
    buf
      ..write(_screen(660, 66, 'Decline UI', 'Customer', stroke: '#be185d'))
      ..write(_arr('M705 110V140', color: '#be185d'))
      ..write(_box(660, 144, 72, 50, '#79b6ff', 'Decline', l2: 'price', stroke: '#be185d', sw: 2))
      ..write(_arr('M696 194V232', color: '#be185d'))
      ..write(_box(660, 236, 74, 44, '#ffa63d', 'Price', l2: 'declined', stroke: '#be185d', sw: 2))
      ..write(_arr('M734 256Q774 256 774 198', color: '#be185d'))
      ..write(_box(740, 144, 70, 50, '#7fdd92', 'Declined', l2: 'bikes', tag: 'new view', stroke: '#be185d', sw: 2));
  } else {
    buf
      ..write(_box(666, 236, 92, 44, '#ff7fab', 'Customer', l2: 'says no?', tag: 'hotspot', op: dim))
      ..write(_box(666, 144, 92, 50, '#7fdd92', 'Repairs', l2: 'to start', tag: 'read model', op: dim))
      ..write(_arr('M644 244Q655 204 664 176', op: dim))
      ..write(_arr('M712 144Q712 88 818 88', op: dim));
  }

  buf
    ..write(
      _sliceCol(
        826,
        'Work queue',
        'Idris',
        'Start/Finish',
        'repair',
        'Repair',
        'finished',
        op: dim,
        cmdTag: 'GWT rule',
      ),
    )
    ..write(_arr('M916 256Q958 256 958 198', op: dim))
    ..write(_box(922, 144, 74, 50, '#7fdd92', 'Bikes to', l2: 'return', tag: 'read model', op: dim))
    ..write(_arr('M959 144Q959 88 1002 88', op: dim))
    ..write(_sliceCol(1010, 'Return desk', 'Rosa', 'Return', 'bike', 'Bike', 'returned', op: dim, w: 88))
    // Translation: external Payment captured -> Read Model (Payments todo) -> Translator gear -> Record payment -> Repair paid
    ..write(_box(1108, 312, 86, 42, '#ffbe76', 'Payment', l2: 'captured', tag: 'external', dashed: true, op: dim))
    ..write(_arr('M1151 312V198', op: dim))
    ..write(_box(1110, 144, 82, 50, '#7fdd92', 'Payments', l2: 'todo', tag: 'read model', op: dim))
    ..write(_arr('M1151 144V112', op: dim))
    ..write(_gear(1152, 66, 'Translator', '#99f6e4', op: dim))
    ..write(_arr('M1238 108V140', op: dim))
    ..write(_box(1204, 144, 86, 50, '#79b6ff', 'Record', l2: 'payment', op: dim))
    ..write(_arr('M1247 194V232', op: dim))
    ..write(_box(1204, 236, 86, 44, '#ffa63d', 'Repair', l2: 'paid', op: dim));

  final checkText = switch (iteration) {
    2 =>
      'Information Completeness Check (Iter 2): price_card.problem <- Bike received.problem ✓  ·  price <- Price proposed.price ✓  ·  No new form needed!',
    3 =>
      'Event Store Audit (Iter 3): -1 slice removed (send_price_quote) ✓  ·  Past quote_sent events stay in Event Store ✓  ·  +2 slices added (decline_price, declined_bikes) ✓',
    _ =>
      'Information Completeness Check: every screen field traces to an orange event  ·  phone <- Bike received ✓  ·  price <- Price proposed ✓  ·  euros <- Payment captured ÷ 100 ✓',
  };
  buf
    ..write('<rect x="10" y="370" width="1290" height="60" rx="8" fill="#1e293b"/>')
    ..write('<text x="26" y="394" font-size="11.5" font-weight="700" fill="#7fdd92">✓ $checkText</text>')
    ..write(
      '<text x="26" y="415" font-size="11" fill="#cbd5e1">'
      'Rules: Read models (green) feed Screens (white + yellow Actor) or Automations/Translations (gears) — never directly into Commands (blue).</text></svg>',
    );
  return buf.toString();
}
