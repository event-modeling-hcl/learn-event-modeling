/// Generated Bicycle Repair Shop UI mockups and FModel + FStore SQL architecture SVG assets.
library;

String _phoneFrame(double x, double y, double w, double h, String header, String role, String body) =>
    '<g transform="translate($x $y)">'
    '<rect width="$w" height="$h" rx="14" fill="#fffdf9" stroke="#2c2438" stroke-width="2.2"/>'
    '<rect width="$w" height="34" rx="12" fill="#2c2438"/>'
    '<rect y="20" width="$w" height="14" fill="#2c2438"/>'
    '<text x="14" y="22" font-size="12" font-weight="700" fill="#fffaf3">$header</text>'
    '<rect x="${w - 86}" y="7" width="76" height="20" rx="10" fill="#ffe98a"/>'
    '<text x="${w - 48}" y="20" text-anchor="middle" font-size="9.5" font-weight="700" fill="#2c2438">$role</text>'
    '$body</g>';

/// Builds SVG mockups of the actual Bicycle Repair Shop software generated from the event model.
String buildShopUiMockupSvg({required int iteration}) {
  if (iteration == 2) {
    return '<svg class="blueprint-svg" viewBox="0 0 980 300" role="img" '
        'aria-label="Iteration 2 Before and After Shop UI mockup">'
        '<rect width="980" height="300" rx="12" fill="#f7f4ec" stroke="#2c2438" stroke-width="2"/>'
        '<text x="20" y="26" font-size="13" font-weight="700" fill="#2c2438">'
        'Iteration 2 — Customer Feedback: Bounded Fix in ONE Vertical Slice (price_to_accept)</text>'
        '${_phoneFrame(26, 44, 286, 236, 'Price Card (v1 — Before)', 'Samira', ''
            '<text x="16" y="62" font-size="11" fill="#64748b">Ticket #42</text>'
            '<text x="16" y="96" font-size="28" font-weight="700" fill="#2c2438">€180</text>'
            '<rect x="16" y="114" width="254" height="44" rx="8" fill="#fee2e2" stroke="#dc2626" stroke-width="1.5"/>'
            '<text x="28" y="133" font-size="11" font-weight="700" fill="#991b1b">Samira: “€180 for WHAT?”</text>'
            '<text x="28" y="149" font-size="10.5" fill="#991b1b">Problem description is missing!</text>'
            '<rect x="16" y="176" width="254" height="36" rx="8" fill="#79b6ff" stroke="#2c2438" stroke-width="1.4"/>'
            '<text x="143" y="199" text-anchor="middle" font-size="12" font-weight="700" fill="#2c2438">Accept the price</text>')}'
        // Center bounded-fix callout
        '<rect x="336" y="70" width="308" height="176" rx="12" fill="#1e293b" stroke="#15803d" stroke-width="2.4"/>'
        '<text x="490" y="98" text-anchor="middle" font-size="12" font-weight="700" fill="#7fdd92">1 SLICE REBUILT · 11 UNTOUCHED</text>'
        '<text x="354" y="124" font-size="11" fill="#ffa63d">1. FStore SQL already has Bike received:</text>'
        '<text x="362" y="142" font-size="10.5" font-family="monospace" fill="#fffaf3">problem: &quot;The brake makes a noise.&quot;</text>'
        '<text x="354" y="168" font-size="11" fill="#79b6ff">2. AI Agent updates ONLY:</text>'
        '<text x="362" y="186" font-size="10.5" font-family="monospace" fill="#7fdd92">lib/slices/price_to_accept/</text>'
        '<text x="354" y="212" font-size="11" fill="#cbd5e1">3. Zero other slices touched. Zero coupling.</text>'
        '<path d="M312 158h24M644 158h24" stroke="#15803d" stroke-width="3" stroke-linecap="round"/>'
        '${_phoneFrame(668, 44, 286, 236, 'Price Card (v2 — After)', 'Samira', ''
            '<text x="16" y="60" font-size="11" fill="#64748b">Ticket #42 · Samira</text>'
            '<rect x="16" y="70" width="254" height="44" rx="8" fill="#dcfce7" stroke="#15803d" stroke-width="1.6"/>'
            '<text x="26" y="88" font-size="10" font-weight="700" fill="#166534">FROM Bike received (FStore SQL)</text>'
            '<text x="26" y="104" font-size="11.5" font-weight="700" fill="#2c2438">The brake makes a noise.</text>'
            '<text x="16" y="148" font-size="28" font-weight="700" fill="#2c2438">€180</text>'
            '<rect x="16" y="176" width="254" height="36" rx="8" fill="#79b6ff" stroke="#2c2438" stroke-width="1.4"/>'
            '<text x="143" y="199" text-anchor="middle" font-size="12" font-weight="700" fill="#2c2438">Accept the price</text>')}'
        '</svg>';
  }

  if (iteration == 3) {
    return '<svg class="blueprint-svg" viewBox="0 0 980 300" role="img" '
        'aria-label="Iteration 3 Shop UI with Decline Price and Declined Bikes">'
        '<rect width="980" height="300" rx="12" fill="#f7f4ec" stroke="#2c2438" stroke-width="2"/>'
        '<text x="20" y="26" font-size="13" font-weight="700" fill="#2c2438">'
        'Iteration 3 — Delete Obsolete Slice Safely + Add Decline Flow (Zero Existing Slices Edited)</text>'
        '${_phoneFrame(26, 44, 290, 236, 'Price Card (v3)', 'Samira', ''
            '<text x="16" y="60" font-size="11" fill="#64748b">Ticket #42 · Brake noise</text>'
            '<text x="16" y="96" font-size="26" font-weight="700" fill="#2c2438">€180</text>'
            '<rect x="16" y="114" width="258" height="36" rx="8" fill="#79b6ff" stroke="#2c2438" stroke-width="1.4"/>'
            '<text x="145" y="137" text-anchor="middle" font-size="12" font-weight="700" fill="#2c2438">Accept the price</text>'
            '<rect x="16" y="160" width="258" height="36" rx="8" fill="#fce7f3" stroke="#be185d" stroke-width="1.8"/>'
            '<text x="145" y="183" text-anchor="middle" font-size="12" font-weight="700" fill="#9d174d">Decline price (Free pickup)</text>'
            '<text x="145" y="216" text-anchor="middle" font-size="10" fill="#be185d">NEW slice: lib/slices/decline_price/</text>')}'
        '${_phoneFrame(342, 44, 306, 236, 'Rosa Desk — Declined Bikes', 'Rosa', ''
            '<rect x="16" y="48" width="128" height="24" rx="6" fill="#e2e8f0"/>'
            '<text x="80" y="64" text-anchor="middle" font-size="10" font-weight="700" fill="#475569">Bikes to Return</text>'
            '<rect x="152" y="48" width="138" height="24" rx="6" fill="#7fdd92" stroke="#15803d" stroke-width="1.5"/>'
            '<text x="221" y="64" text-anchor="middle" font-size="10" font-weight="700" fill="#14532d">Declined Bikes (NEW)</text>'
            '<rect x="16" y="86" width="274" height="72" rx="8" fill="#fff4e6" stroke="#c2410c" stroke-width="1.4"/>'
            '<text x="28" y="106" font-size="11.5" font-weight="700" fill="#2c2438">#42 Samira · +49 170 5550199</text>'
            '<text x="28" y="124" font-size="10.5" fill="#7c2d12">Reason: Too expensive · Fee: €0</text>'
            '<text x="28" y="144" font-size="10" font-weight="700" fill="#15803d">Ready for free return</text>'
            '<text x="153" y="216" text-anchor="middle" font-size="10" fill="#15803d">NEW slice: lib/slices/declined_bikes/</text>')}'
        // Right terminal panel showing safe deletion
        '<rect x="672" y="44" width="282" height="236" rx="12" fill="#1e293b" stroke="#2c2438" stroke-width="2"/>'
        '<text x="690" y="72" font-size="11.5" font-weight="700" fill="#f87171">OBSOLETE SLICE DELETED</text>'
        '<rect x="688" y="84" width="250" height="32" rx="6" fill="#0f172a"/>'
        '<text x="698" y="104" font-size="9.6" font-family="monospace" fill="#fca5a5">\$ rm -rf lib/slices/send_price_quote/</text>'
        '<text x="690" y="142" font-size="11" font-weight="700" fill="#ffa63d">FStore SQL Event History:</text>'
        '<rect x="688" y="152" width="250" height="58" rx="6" fill="#431407" stroke="#ffa63d" stroke-width="1.3"/>'
        '<text x="700" y="172" font-size="10.5" font-family="monospace" fill="#fed7aa">#03 QuoteSent (2026-04-01) KEPT</text>'
        '<text x="700" y="192" font-size="10" fill="#fdba74">Past facts stay immutable forever.</text>'
        '<text x="690" y="236" font-size="10.5" fill="#7fdd92">✓ 0 broken imports across all slices</text>'
        '<text x="690" y="256" font-size="10.5" fill="#cbd5e1">✓ Pink hotspot resolved cleanly</text>'
        '</svg>';
  }

  return '<svg class="blueprint-svg" viewBox="0 0 980 300" role="img" '
      'aria-label="Iteration 1 generated Bicycle Repair Shop software UI mockups">'
      '<rect width="980" height="300" rx="12" fill="#f7f4ec" stroke="#2c2438" stroke-width="2"/>'
      '<text x="20" y="26" font-size="13" font-weight="700" fill="#2c2438">'
      'Iteration 1 — Software UI Built Directly From Your Event Model Blueprint</text>'
      '${_phoneFrame(24, 44, 296, 236, 'Rosa Desk Tablet', 'Rosa', ''
          '<text x="14" y="56" font-size="10.5" font-weight="700" fill="#1d4ed8">Receive Bike Form (Command)</text>'
          '<rect x="14" y="64" width="268" height="22" rx="4" fill="#f1f5f9" stroke="#cbd5e1"/>'
          '<text x="22" y="79" font-size="10" fill="#334155">Samira · +49 170 5550199 · Brake noise</text>'
          '<rect x="14" y="92" width="110" height="24" rx="6" fill="#79b6ff" stroke="#2c2438" stroke-width="1.2"/>'
          '<text x="69" y="108" text-anchor="middle" font-size="10.5" font-weight="700" fill="#2c2438">Receive bike</text>'
          '<text x="14" y="142" font-size="10.5" font-weight="700" fill="#15803d">Bikes to Return (Read Model)</text>'
          '<rect x="14" y="150" width="268" height="64" rx="6" fill="#dcfce7" stroke="#15803d" stroke-width="1.2"/>'
          '<text x="22" y="169" font-size="10.5" font-weight="700" fill="#2c2438">#42 Samira · Ready for pickup</text>'
          '<text x="22" y="186" font-size="10" fill="#166534">Phone: +49 170 5550199 (from Bike received)</text>'
          '<text x="22" y="203" font-size="10" fill="#0f766e">Card Paid: €180 (from Pay translator)</text>')}'
      '${_phoneFrame(342, 44, 296, 236, 'Idris Workbench', 'Idris', ''
          '<text x="14" y="56" font-size="10.5" font-weight="700" fill="#15803d">Bikes to Check (Read Model)</text>'
          '<rect x="14" y="64" width="268" height="44" rx="6" fill="#dcfce7" stroke="#15803d" stroke-width="1.2"/>'
          '<text x="22" y="82" font-size="10.5" font-weight="700" fill="#2c2438">#42 · The brake makes a noise.</text>'
          '<rect x="180" y="72" width="92" height="24" rx="6" fill="#79b6ff" stroke="#2c2438" stroke-width="1.2"/>'
          '<text x="226" y="88" text-anchor="middle" font-size="10" font-weight="700" fill="#2c2438">Propose €180</text>'
          '<text x="14" y="132" font-size="10.5" font-weight="700" fill="#15803d">Repairs to Start (Read Model)</text>'
          '<rect x="14" y="140" width="268" height="74" rx="6" fill="#fff7ed" stroke="#ea580c" stroke-width="1.2"/>'
          '<text x="22" y="159" font-size="10.5" font-weight="700" fill="#2c2438">#42 · Price Accepted ✓</text>'
          '<text x="22" y="177" font-size="10" fill="#9a3412">Rule guard: Start Repair refuses if</text>'
          '<text x="22" y="192" font-size="10" fill="#9a3412">Price accepted is not in FStore SQL.</text>')}'
      '${_phoneFrame(660, 44, 296, 236, 'Customer Price Card', 'Samira', ''
          '<text x="14" y="60" font-size="10.5" fill="#64748b">SMS sent by Quote sender gear</text>'
          '<rect x="14" y="72" width="268" height="80" rx="8" fill="#f8fafc" stroke="#2c2438" stroke-width="1.4"/>'
          '<text x="26" y="96" font-size="11" fill="#475569">Ticket #42</text>'
          '<text x="26" y="132" font-size="28" font-weight="700" fill="#2c2438">€180</text>'
          '<rect x="14" y="166" width="268" height="36" rx="8" fill="#79b6ff" stroke="#2c2438" stroke-width="1.4"/>'
          '<text x="148" y="189" text-anchor="middle" font-size="12" font-weight="700" fill="#2c2438">Accept the price</text>'
          '<text x="148" y="220" text-anchor="middle" font-size="9.5" fill="#9d174d">Open hotspot: what if Samira declines?</text>')}'
      '</svg>';
}

/// Builds the high-level Event Model -> AI Agent -> FModel Vertical Slices -> FStore SQL architecture SVG.
String buildArchitectureSvg({required int iteration}) {
  final callout = switch (iteration) {
    2 =>
      'Iteration 2 proof: Customer wants problem on price_card -> Agent touches ONLY lib/slices/price_to_accept/. Zero ripple effect!',
    3 =>
      'Iteration 3 proof: Delete lib/slices/send_price_quote/ safely. Old quote_sent events stay in FStore SQL. Add decline_price beside it!',
    _ =>
      'Why zero technical debt? Slices NEVER import each other. Domain events in FStore SQL are the ONLY interface between slices!',
  };

  return '<svg class="blueprint-svg" viewBox="0 0 980 356" role="img" '
      'aria-label="FModel and FStore SQL vertical-slice architecture diagram">'
      '<defs><marker id="ar-arr" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto">'
      '<path d="M0 1L9 5L0 9z" fill="#2c2438"/></marker></defs>'
      '<rect width="980" height="356" rx="12" fill="#fcfaf5" stroke="#2c2438" stroke-width="2"/>'
      '<text x="20" y="26" font-size="13.5" font-weight="700" fill="#2c2438">'
      'How Software Is Built: Event Model (.em.hcl) → AI Agent → FModel Vertical Slices → FStore SQL</text>'
      // Left: Event Model .em.hcl slice
      '<rect x="20" y="48" width="166" height="176" rx="10" fill="#eef2ff" stroke="#4338ca" stroke-width="2"/>'
      '<text x="103" y="72" text-anchor="middle" font-size="11.5" font-weight="700" fill="#312e81">1. Event Model</text>'
      '<text x="103" y="90" text-anchor="middle" font-size="10" font-family="monospace" fill="#4338ca">bike_repair_shop.em.hcl</text>'
      '<rect x="34" y="102" width="138" height="24" rx="5" fill="#79b6ff" stroke="#2c2438" stroke-width="1.1"/>'
      '<text x="103" y="118" text-anchor="middle" font-size="10" font-weight="700" fill="#2c2438">state_change slice</text>'
      '<rect x="34" y="132" width="138" height="24" rx="5" fill="#7fdd92" stroke="#2c2438" stroke-width="1.1"/>'
      '<text x="103" y="148" text-anchor="middle" font-size="10" font-weight="700" fill="#2c2438">state_view slice</text>'
      '<rect x="34" y="162" width="138" height="24" rx="5" fill="#d8b4fe" stroke="#2c2438" stroke-width="1.1"/>'
      '<text x="103" y="178" text-anchor="middle" font-size="10" font-weight="700" fill="#2c2438">automation slice</text>'
      '<rect x="34" y="192" width="138" height="24" rx="5" fill="#99f6e4" stroke="#2c2438" stroke-width="1.1"/>'
      '<text x="103" y="208" text-anchor="middle" font-size="10" font-weight="700" fill="#2c2438">translation slice</text>'
      // Arrow to AI Agent
      '<path d="M186 136H220" stroke="#2c2438" stroke-width="2.2" marker-end="url(#ar-arr)"/>'
      // AI Agent box
      '<rect x="224" y="72" width="136" height="128" rx="12" fill="#1e293b" stroke="#2c2438" stroke-width="2"/>'
      '<text x="292" y="100" text-anchor="middle" font-size="12" font-weight="700" fill="#ffe98a">2. AI Agent</text>'
      '<text x="292" y="122" text-anchor="middle" font-size="10" fill="#e2e8f0">Reads ONE slice</text>'
      '<text x="292" y="138" text-anchor="middle" font-size="10" fill="#e2e8f0">+ its GWT scenarios</text>'
      '<text x="292" y="160" text-anchor="middle" font-size="10" font-weight="700" fill="#7fdd92">Writes 1 isolated</text>'
      '<text x="292" y="176" text-anchor="middle" font-size="10" font-weight="700" fill="#7fdd92">folder + tests</text>'
      '<path d="M360 136H396" stroke="#2c2438" stroke-width="2.2" marker-end="url(#ar-arr)"/>'
      // Right: 4 isolated FModel Vertical Slice folders (NO horizontal arrows between them!)
      '<rect x="400" y="46" width="560" height="184" rx="10" fill="#f8fafc" stroke="#64748b" stroke-width="1.6" stroke-dasharray="6 4"/>'
      '<text x="680" y="66" text-anchor="middle" font-size="11" font-weight="700" fill="#0f172a">'
      '3. Isolated FModel Vertical Slices (lib/slices/*) — ZERO Cross-Slice Imports!</text>'
      // Slice 1: State Change (Decider)
      '<rect x="414" y="78" width="124" height="138" rx="8" fill="#dbeafe" stroke="#1d4ed8" stroke-width="1.8"/>'
      '<text x="476" y="98" text-anchor="middle" font-size="10.5" font-weight="700" fill="#1e3a8a">state_change</text>'
      '<text x="476" y="114" text-anchor="middle" font-size="9.5" font-family="monospace" fill="#1d4ed8">FModel Decider</text>'
      '<text x="476" y="138" text-anchor="middle" font-size="9.5" fill="#1e293b">decide(cmd, state)</text>'
      '<text x="476" y="154" text-anchor="middle" font-size="9.5" fill="#1e293b">→ List&lt;Event&gt;</text>'
      '<text x="476" y="176" text-anchor="middle" font-size="9.5" fill="#1e293b">evolve(state, ev)</text>'
      '<text x="476" y="198" text-anchor="middle" font-size="9" font-weight="700" fill="#1e40af">e.g. start_repair/</text>'
      // Slice 2: State View (View)
      '<rect x="550" y="78" width="124" height="138" rx="8" fill="#dcfce7" stroke="#15803d" stroke-width="1.8"/>'
      '<text x="612" y="98" text-anchor="middle" font-size="10.5" font-weight="700" fill="#14532d">state_view</text>'
      '<text x="612" y="114" text-anchor="middle" font-size="9.5" font-family="monospace" fill="#15803d">FModel View</text>'
      '<text x="612" y="138" text-anchor="middle" font-size="9.5" fill="#1e293b">evolve(view, ev)</text>'
      '<text x="612" y="154" text-anchor="middle" font-size="9.5" fill="#1e293b">→ ReadModel</text>'
      '<text x="612" y="176" text-anchor="middle" font-size="9.5" fill="#1e293b">Feeds Screen UI</text>'
      '<text x="612" y="198" text-anchor="middle" font-size="9" font-weight="700" fill="#166534">e.g. price_to_accept/</text>'
      // Slice 3: Automation (Saga)
      '<rect x="686" y="78" width="124" height="138" rx="8" fill="#f3e8ff" stroke="#7e22ce" stroke-width="1.8"/>'
      '<text x="748" y="98" text-anchor="middle" font-size="10.5" font-weight="700" fill="#581c87">automation</text>'
      '<text x="748" y="114" text-anchor="middle" font-size="9.5" font-family="monospace" fill="#7e22ce">FModel Saga</text>'
      '<text x="748" y="138" text-anchor="middle" font-size="9.5" fill="#1e293b">react(event)</text>'
      '<text x="748" y="154" text-anchor="middle" font-size="9.5" fill="#1e293b">→ Command</text>'
      '<text x="748" y="176" text-anchor="middle" font-size="9.5" fill="#1e293b">Deletable folder!</text>'
      '<text x="748" y="198" text-anchor="middle" font-size="9" font-weight="700" fill="#6b21a8">send_price_quote/</text>'
      // Slice 4: Translation (Adapter)
      '<rect x="822" y="78" width="124" height="138" rx="8" fill="#ccfbf1" stroke="#0f766e" stroke-width="1.8"/>'
      '<text x="884" y="98" text-anchor="middle" font-size="10.5" font-weight="700" fill="#134e4a">translation</text>'
      '<text x="884" y="114" text-anchor="middle" font-size="9.5" font-family="monospace" fill="#0f766e">Adapter + Saga</text>'
      '<text x="884" y="138" text-anchor="middle" font-size="9.5" fill="#1e293b">Maps external</text>'
      '<text x="884" y="154" text-anchor="middle" font-size="9.5" fill="#1e293b">webhook + dedup</text>'
      '<text x="884" y="176" text-anchor="middle" font-size="9.5" fill="#1e293b">→ local Command</text>'
      '<text x="884" y="198" text-anchor="middle" font-size="9" font-weight="700" fill="#115e59">translate_payment/</text>'
      // Vertical arrows ONLY to/from FStore SQL (separate paths so every arrow renders its head)
      '<path d="M476 216V250" stroke="#c2410c" stroke-width="2.2" marker-end="url(#ar-arr)"/>'
      '<path d="M612 254V220" stroke="#15803d" stroke-width="2.2" marker-end="url(#ar-arr)"/>'
      '<path d="M748 216V250" stroke="#7e22ce" stroke-width="2.2" marker-end="url(#ar-arr)"/>'
      '<path d="M884 216V250" stroke="#0f766e" stroke-width="2.2" marker-end="url(#ar-arr)"/>'
      // FStore SQL orange append-only event store bar
      '<rect x="20" y="256" width="940" height="46" rx="10" fill="#ffa63d" stroke="#2c2438" stroke-width="2"/>'
      '<text x="490" y="276" text-anchor="middle" font-size="12.5" font-weight="700" fill="#2c2438">'
      '4. FStore SQL — Append-Only Event Store (Domain Events are the ONLY Interface Between Slices)</text>'
      '<text x="490" y="293" text-anchor="middle" font-size="9.2" font-family="monospace" fill="#431407">'
      '[BikeReceived] → [PriceProposed] → [QuoteSent] → [PriceAccepted] → [RepairStarted] → [RepairFinished] → [RepairPaid] → [BikeReturned]</text>'
      // Bottom architecture takeaway banner
      '<rect x="20" y="312" width="940" height="32" rx="8" fill="#1e293b"/>'
      '<text x="490" y="332" text-anchor="middle" font-size="11" font-weight="700" fill="#7fdd92">$callout</text>'
      '</svg>';
}
