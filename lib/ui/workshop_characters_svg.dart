/// Anime-storybook SVG character assets for Eve, Rosa, Idris, and You.
///
/// Eve embodies the three Event Modeling pillars:
/// - Green hair (`#6fd88a`): read models
/// - Blue attire (`#4f93e8` / `#79b6ff`): commands
/// - Orange mage staff (`#ffa63d`): events
library;

const Map<String, String> portraitCrop = {
  'eve': '-66 -266 132 146',
  'rosa': '-50 -244 100 114',
  'idris': '-50 -242 100 114',
  'you': '-50 -228 100 114',
};

const String _ink = '#2c2438';

String _animeEyes(
  double y, {
  required String iris,
  required String irisDeep,
  double spread = 10,
  String brow = '#3b4a3e',
}) =>
    '<g class="eyes">'
    // Whites
    '<path d="M${-spread - 6.5} ${y - 2}q6.5-5.5 13 0q-6.5 4.8-13 0z" fill="#fff"/>'
    '<path d="M${spread - 6.5} ${y - 2}q6.5-5.5 13 0q-6.5 4.8-13 0z" fill="#fff"/>'
    // Irises
    '<ellipse cx="${-spread}" cy="${y - 1.5}" rx="4.1" ry="4.6" fill="$iris"/>'
    '<ellipse cx="$spread" cy="${y - 1.5}" rx="4.1" ry="4.6" fill="$iris"/>'
    '<ellipse cx="${-spread}" cy="${y - 2.3}" rx="2.6" ry="2.8" fill="$irisDeep"/>'
    '<ellipse cx="$spread" cy="${y - 2.3}" rx="2.6" ry="2.8" fill="$irisDeep"/>'
    // Catchlights
    '<circle cx="${-spread - 1.5}" cy="${y - 3.3}" r="1.4" fill="#fff"/>'
    '<circle cx="${spread - 1.5}" cy="${y - 3.3}" r="1.4" fill="#fff"/>'
    '<circle cx="${-spread + 1.4}" cy="${y + 0.3}" r="0.9" fill="#fff" opacity=".85"/>'
    '<circle cx="${spread + 1.4}" cy="${y + 0.3}" r="0.9" fill="#fff" opacity=".85"/>'
    // Upper lashes
    '<path d="M${-spread - 7.5} ${y - 3}q7.5-6 14.5 0.5M${spread + 7.5} ${y - 3}q-7.5-6-14.5 0.5" fill="none" stroke="$_ink" stroke-width="2.1" stroke-linecap="round"/>'
    '</g>'
    // Delicate brows, nose dot, soft cheek blush
    '<path d="M${-spread - 5} ${y - 11.5}q5-2.5 10-0.5M${spread + 5} ${y - 11.5}q-5-2.5-10-0.5" fill="none" stroke="$brow" stroke-width="1.6" stroke-linecap="round"/>'
    '<path d="M0 ${y + 3.5}l1.2 3.2" fill="none" stroke="#c99c8e" stroke-width="1.4" stroke-linecap="round"/>'
    '<ellipse cx="${-spread - 3}" cy="${y + 6.5}" rx="4.2" ry="2.1" fill="#f3a8a8" opacity=".45"/>'
    '<ellipse cx="${spread + 3}" cy="${y + 6.5}" rx="4.2" ry="2.1" fill="#f3a8a8" opacity=".45"/>';

String _animeMouth(double y, {String color = '#b85a68'}) =>
    '<path class="mouth" d="M-4.5 $y q4.5 3.6 9 0 q-4.5 1.4-9 0z" fill="$color" stroke="$color" stroke-width="1.2" stroke-linejoin="round"/>';

String _animeLegs(String pants, String boots) =>
    '<g class="leg l">'
    '<path d="M-16-84h13l-1 46h-11z" fill="$pants" stroke="$_ink" stroke-width="1.6"/>'
    '<path d="M-17-38h13l1 33q0 5-5 5h-11q-2-4 2-7z" fill="$boots" stroke="$_ink" stroke-width="1.6"/>'
    '</g>'
    '<g class="leg r">'
    '<path d="M3-84h13l-1 46h-11z" fill="$pants" stroke="$_ink" stroke-width="1.6"/>'
    '<path d="M4-38h13l2 33q2 5-3 5h-12q-1-4 0-7z" fill="$boots" stroke="$_ink" stroke-width="1.6"/>'
    '</g>';

String personSvgBody(String id) {
  return switch (id) {
    'eve' => _eveSvg(),
    'rosa' => _rosaSvg(),
    'idris' => _idrisSvg(),
    _ => _youSvg(),
  };
}

/// Eve: fair bright skin, flowing green read-model twin-tails, blue command cape/attire with gold trim, orange event staff.
String _eveSvg() =>
    // Flowing green twin-tails behind shoulders (Frieren-inspired silhouette)
    '<path d="M-24-218C-54-212-84-196-96-176c16 8 36 4 56-8-14 26-26 62-28 96 14-8 24-26 34-54l16-58z" fill="#5cc97a" stroke="$_ink" stroke-width="1.7" stroke-linejoin="round"/>'
    '<path d="M24-218C52-206 66-170 68-114c-12 6-24-4-30-28l-16-58z" fill="#46ae65" stroke="$_ink" stroke-width="1.7" stroke-linejoin="round"/>'
    // Boots peeking beneath dress
    '<path d="M-14-26h10l-1 26h-10zM4-26h10l1 26h-10z" fill="#2c3554" stroke="$_ink" stroke-width="1.5"/>'
    // Blue command mage dress with a deeper blue shadow side
    '<path d="M-22-162L-48-12q48 12 96 0L22-162z" fill="#9cc6fb" stroke="$_ink" stroke-width="1.8" stroke-linejoin="round"/>'
    '<path d="M8-162L22-162L48-12q-18 4-36 5z" fill="#79b6ff" opacity=".8"/>'
    '<path d="M-6-104C-12-70-18-40-22-16M6-104C8-70 10-40 12-14" fill="none" stroke="#6ea4ea" stroke-width="2" stroke-linecap="round"/>'
    // Gold & blue dress hem trim + dark belt
    '<path d="M-45-22q45 10 90 0M-43-29q43 9 86 0" fill="none" stroke="#e2bc63" stroke-width="3.2"/>'
    '<rect x="-21" y="-114" width="42" height="8" rx="2" fill="#263859" stroke="$_ink" stroke-width="1.4"/>'
    '<rect x="-5" y="-115" width="10" height="10" rx="1.5" fill="#e6c26b" stroke="$_ink" stroke-width="1.3"/>'
    // Blue Command shoulder cape / mantle with gold trim & orange event clasp gem
    '<path d="M-24-168q24 8 48 0l30 58q-54 14-108 0z" fill="#5da0f2" stroke="$_ink" stroke-width="1.8" stroke-linejoin="round"/>'
    '<path d="M10-166l14-2 30 58q-22 6-42 6z" fill="#3a79cc"/>'
    '<path d="M-51-114q51 12 102 0" fill="none" stroke="#e6c26b" stroke-width="4.5" stroke-linecap="round"/>'
    '<path d="M-15-166l-10 52M15-166l10 52" fill="none" stroke="#e6c26b" stroke-width="4" stroke-linecap="round"/>'
    '<circle cx="19" cy="-142" r="4.5" fill="#ffa63d" stroke="$_ink" stroke-width="1.4"/>'
    '<circle cx="-19" cy="-142" r="4.5" fill="#ffa63d" stroke="$_ink" stroke-width="1.4"/>'
    // Collar with gold trim
    '<path d="M-13-174h26v10q-13 6-26 0z" fill="#2f5fa8" stroke="$_ink" stroke-width="1.5"/>'
    '<path d="M-12-167q12 5 24 0" fill="none" stroke="#e6c26b" stroke-width="2.4"/>'
    // Right sleeve & hand holding the Orange Event Staff
    '<path d="M26-152c18 10 30 14 44 4l8 16c-18 12-38 10-56-4z" fill="#5da0f2" stroke="$_ink" stroke-width="1.7" stroke-linejoin="round"/>'
    '<path d="M66-146l8 15" stroke="#e6c26b" stroke-width="4"/>'
    // Orange Event Staff (tall golden-orange shaft + glowing orange crystal orb)
    '<g class="staff">'
    '<path d="M72-246L58 4" stroke="#d97218" stroke-width="6.5" stroke-linecap="round"/>'
    '<path d="M72-246L58 4" stroke="#ffa63d" stroke-width="3.2" stroke-linecap="round"/>'
    // Golden crescent head holding glowing orange event crystal
    '<path d="M58-256c-6-16 6-34 22-34 16 0 24 16 18 30-4 10-14 14-24 14" fill="none" stroke="#e6c26b" stroke-width="4.5" stroke-linecap="round"/>'
    '<circle cx="75" cy="-266" r="14" fill="#ffa63d" opacity=".32"/>'
    '<path d="M75-278l9 12-9 13-9-13z" fill="#ffa63d" stroke="$_ink" stroke-width="1.6" stroke-linejoin="round"/>'
    '<path d="M75-275l5 9-5 7-3-7z" fill="#fff2c2" opacity=".85"/>'
    '</g>'
    // Fair hand gripping staff
    '<circle cx="69" cy="-139" r="6.8" fill="#fff3e6" stroke="$_ink" stroke-width="1.5"/>'
    // Neck
    '<path d="M-7-186h14v16q-7 6-14 0z" fill="#f5dfd0" stroke="$_ink" stroke-width="1.4"/>'
    // Long elf ears (bright fair skin) with orange drop earrings
    '<path d="M-21-206C-36-214-50-217-60-218c6 12 20 20 39 22z" fill="#fff3e6" stroke="$_ink" stroke-width="1.6" stroke-linejoin="round"/>'
    '<path d="M21-206C36-214 50-217 60-218c-6 12-20 20-39 22z" fill="#fff3e6" stroke="$_ink" stroke-width="1.6" stroke-linejoin="round"/>'
    '<path d="M-24-204q-13-6-24-9M24-204q13-6 24-9" stroke="#dcb9a8" stroke-width="1.5" fill="none"/>'
    '<path d="M-30-196l-2 10M30-196l2 10" stroke="#e6c26b" stroke-width="1.8"/>'
    '<circle cx="-32" cy="-184" r="3.2" fill="#ffa63d" stroke="$_ink" stroke-width="1.1"/>'
    '<circle cx="32" cy="-184" r="3.2" fill="#ffa63d" stroke="$_ink" stroke-width="1.1"/>'
    // Face (bright white-fair porcelain skin)
    '<path d="M-22-214c0-34 44-34 44 0 0 24-11 36-22 36s-22-12-22-36z" fill="#fff3e6" stroke="$_ink" stroke-width="1.7"/>'
    '<path d="M8-238c9 5 14 14 14 24 0 22-10 34-20 35 12-10 15-36 6-59z" fill="#edd3c2" opacity=".45"/>'
    // Green Read-Model hair crown, twin-tail ties, and wispy anime bangs
    '<circle cx="-25" cy="-226" r="6" fill="#5da0f2" stroke="$_ink" stroke-width="1.4"/>'
    '<circle cx="25" cy="-226" r="6" fill="#5da0f2" stroke="$_ink" stroke-width="1.4"/>'
    '<path d="M-25-204C-30-248-8-256 0-256c8 0 30 8 25 52-4-16-8-28-14-34-4 12-6 20-11 24-5-4-7-12-11-24-6 6-10 18-14 34z" fill="#7fdd92" stroke="$_ink" stroke-width="1.7" stroke-linejoin="round"/>'
    '<path d="M-18-242q18-10 36 0" fill="none" stroke="#c8fad2" stroke-width="3.2" stroke-linecap="round" opacity=".8"/>'
    // Side hair locks framing face
    '<path d="M-23-212c-5 20-4 40-10 56 6-4 11-16 14-36zM23-212c5 20 4 40 10 56-6-4-11-16-14-36z" fill="#6fd88a" stroke="$_ink" stroke-width="1.4"/>'
    // Eyes & calm smile
    '${_animeEyes(-203, iris: '#2d9d78', irisDeep: '#175448', spread: 9.5, brow: '#3a7d52')}'
    '${_animeMouth(-188)}'
    // Three floating Event Modeling sticky notes orbiting the staff
    '<g><g class="float"><path d="M98-216l22 4-4 22-22-4z" fill="#ffa63d" stroke="$_ink" stroke-width="1.3"/></g>'
    '<g class="float"><path d="M124-194l20-6 6 20-20 6z" fill="#79b6ff" stroke="$_ink" stroke-width="1.3"/></g>'
    '<g class="float"><path d="M110-254l18 2-2 18-18-2z" fill="#7fdd92" stroke="$_ink" stroke-width="1.3"/></g></g>';

/// Rosa: serene anime shop owner inspired by the reference's tall dark-coat & white-dress elegance, with warm glasses & ledger.
String _rosaSvg() =>
    // Flowing violet-silver hair back
    '<path d="M-28-210c-12 34-14 74-10 112h76c4-38 2-78-10-112z" fill="#6e4b8a" stroke="$_ink" stroke-width="1.7"/>'
    // Boots
    '<path d="M-16-24h11l-1 24h-11zM5-24h11l1 24h-11z" fill="#2c2438" stroke="$_ink" stroke-width="1.5"/>'
    // Cream pleated shop dress
    '<path d="M-22-162L-42-14q42 10 84 0L22-162z" fill="#fffaf3" stroke="$_ink" stroke-width="1.7"/>'
    '<path d="M-8-136v118M0-136v120M8-136v118" stroke="#dfd3df" stroke-width="1.6"/>'
    // Tailored dark charcoal-plum coat open at front + warm ochre apron pocket
    '<path d="M-26-162c-16 24-22 86-22 142l22 4 6-146zM26-162c16 24 22 86 22 142l-22 4-6-146z" fill="#3a3347" stroke="$_ink" stroke-width="1.7" stroke-linejoin="round"/>'
    '<path d="M-22-116h44v48q-22 6-44 0z" fill="#e8b44c" stroke="$_ink" stroke-width="1.6"/>'
    // Sleeves & notebook
    '<path d="M-32-148c-12 20-12 40-2 52l20 4 4-14-14-8 6-22zM32-148c12 20 12 40 2 52l-20 4-4-14 14-8-6-22z" fill="#3a3347" stroke="$_ink" stroke-width="1.6"/>'
    '<rect x="-20" y="-110" width="40" height="26" rx="2" fill="#fffaf3" stroke="$_ink" stroke-width="1.5" transform="rotate(-3)"/>'
    '<path d="M-12-101h22M-12-94h16" stroke="#8b7a99" stroke-width="2"/>'
    '<circle cx="-18" cy="-96" r="6.5" fill="#fde4d2" stroke="$_ink" stroke-width="1.4"/>'
    '<circle cx="18" cy="-97" r="6.5" fill="#fde4d2" stroke="$_ink" stroke-width="1.4"/>'
    // Neck & head
    '<path d="M-7-178h14v18q-7 6-14 0z" fill="#f3d2be" stroke="$_ink" stroke-width="1.4"/>'
    '<circle cx="0" cy="-226" r="13" fill="#7c5699" stroke="$_ink" stroke-width="1.6"/>'
    '<path d="M-21-196c0-32 42-32 42 0 0 22-10 34-21 34s-21-12-21-34z" fill="#fde4d2" stroke="$_ink" stroke-width="1.7"/>'
    // Neat anime bangs & side locks
    '<path d="M-23-192c-3-36 46-36 46 0-7-12-13-18-23-18s-16 6-23 18z" fill="#7c5699" stroke="$_ink" stroke-width="1.7"/>'
    '<path d="M-14-216q14-7 28 0" fill="none" stroke="#b693cf" stroke-width="2.6" stroke-linecap="round"/>'
    // Warm round glasses + anime eyes
    '${_animeEyes(-189, iris: '#6b4a8a', irisDeep: '#3a2252', spread: 9, brow: '#513769')}'
    '<g fill="none" stroke="#d49c3a" stroke-width="1.8"><circle cx="-9" cy="-190" r="7.5"/><circle cx="9" cy="-190" r="7.5"/><path d="M-1.5-190h3"/></g>'
    '${_animeMouth(-174)}';

/// Idris: energetic anime mechanic inspired by the reference's red-jacket warrior, carrying his wrench.
String _idrisSvg() =>
    '${_animeLegs('#323544', '#241e2e')}'
    // White bandaged sash & dark high-collar shirt
    '<path d="M-22-156h44l4 74h-52z" fill="#2c2a3a" stroke="$_ink" stroke-width="1.6"/>'
    '<path d="M0-156v74" stroke="#f4ece2" stroke-width="2.4" stroke-dasharray="6 5"/>'
    '<rect x="-23" y="-98" width="46" height="14" fill="#f7f2ea" stroke="$_ink" stroke-width="1.5"/>'
    // Red-terracotta mechanic jacket with dark lapels
    '<path d="M-30-158c-10 22-10 50-8 76h22l4-76zM30-158c10 22 10 50 8 76h-22l-4-76z" fill="#c94f3d" stroke="$_ink" stroke-width="1.7" stroke-linejoin="round"/>'
    '<path d="M-16-158l-8 14 10 8M16-158l8 14-10 8" fill="#f4ece2" stroke="$_ink" stroke-width="1.4"/>'
    // Diagonal strap
    '<path d="M-22-104L22-146" stroke="#3c2a2a" stroke-width="4.5" stroke-linecap="round"/>'
    // Arms & mechanic wrench
    '<path d="M-32-152c-14 16-18 38-12 60l14-2c-2-14 2-26 10-36z" fill="#c94f3d" stroke="$_ink" stroke-width="1.6"/>'
    '<circle cx="-39" cy="-86" r="7" fill="#c48a66" stroke="$_ink" stroke-width="1.4"/>'
    '<path d="M32-152c16 10 22 28 18 48l-14-2c0-10-4-18-10-24z" fill="#b34030" stroke="$_ink" stroke-width="1.6"/>'
    '<circle cx="43" cy="-100" r="7" fill="#b57b58" stroke="$_ink" stroke-width="1.4"/>'
    '<path d="M40-140l7 1-4 40-7-1z" fill="#c2d1d9" stroke="$_ink" stroke-width="1.4"/>'
    '<path d="M35-152q9-11 18 2l-5 4-4-4-4 4z" fill="#c2d1d9" stroke="$_ink" stroke-width="1.4"/>'
    // Neck & head
    '<path d="M-7-182h14v20q-7 6-14 0z" fill="#b57b58" stroke="$_ink" stroke-width="1.4"/>'
    '<path d="M-21-198c0-32 42-32 42 0 0 23-10 35-21 35s-21-12-21-35z" fill="#c8906c" stroke="$_ink" stroke-width="1.7"/>'
    // Spiky copper-red anime hair
    '<path d="M-26-196c-4-34 18-44 28-40 16-4 28 12 24 40-5-12-10-18-16-20-2 8-6 12-10 14-4-6-8-10-12-14-6 4-10 10-14 20z" fill="#c94933" stroke="$_ink" stroke-width="1.7" stroke-linejoin="round"/>'
    '<path d="M-14-224q14-6 26 2" fill="none" stroke="#f08265" stroke-width="2.4" stroke-linecap="round"/>'
    '${_animeEyes(-194, iris: '#a8422b', irisDeep: '#5c1f14', spread: 9, brow: '#78271b')}'
    '${_animeMouth(-178, color: '#8c443e')}';

/// You: anime traveler/learner in a soft sky-blue tunic and cream scarf.
String _youSvg() =>
    '${_animeLegs('#42557d', '#2b2438')}'
    // Sky tunic & dark trim
    '<path d="M-26-148c-8 20-9 44-8 66h68c1-22 0-46-8-66q-26-10-52 0z" fill="#4f85cf" stroke="$_ink" stroke-width="1.7"/>'
    '<path d="M8-152c8 2 14 4 18 6 8 20 9 44 8 64H14C19-106 18-132 8-152z" fill="#3a6ab0"/>'
    '<path d="M0-148v66" stroke="#fffaf0" stroke-width="2.4"/>'
    // Arms
    '<path d="M-28-144c-12 16-16 36-12 56l12-1c-1-14 2-26 9-34z" fill="#4f85cf" stroke="$_ink" stroke-width="1.6"/>'
    '<path d="M28-144c12 16 16 36 12 56l-12-1c1-14-2-26-9-34z" fill="#3a6ab0" stroke="$_ink" stroke-width="1.6"/>'
    '<circle cx="-34" cy="-82" r="6.5" fill="#fce1ce" stroke="$_ink" stroke-width="1.4"/>'
    '<circle cx="34" cy="-82" r="6.5" fill="#ecc9b3" stroke="$_ink" stroke-width="1.4"/>'
    // Cream scarf
    '<path d="M-16-160q16 12 32 0l4 12q-20 10-40 0z" fill="#fff2d6" stroke="$_ink" stroke-width="1.5"/>'
    // Neck & head
    '<path d="M-7-170h14v16q-7 6-14 0z" fill="#ecc9b3" stroke="$_ink" stroke-width="1.4"/>'
    '<path d="M-20-186c0-30 40-30 40 0 0 22-9 33-20 33s-20-11-20-33z" fill="#fce1ce" stroke="$_ink" stroke-width="1.7"/>'
    // Chestnut anime hair
    '<path d="M-23-184c-5-34 18-36 25-34 20-2 23 18 20 34-5-11-9-16-15-19-8 7-19 7-30 19z" fill="#6b4434" stroke="$_ink" stroke-width="1.7" stroke-linejoin="round"/>'
    '<path d="M-12-206q12-6 24 0" fill="none" stroke="#9e6d57" stroke-width="2.4" stroke-linecap="round"/>'
    '${_animeEyes(-182, iris: '#3d78b8', irisDeep: '#1f4270', spread: 8.5, brow: '#4d3024')}'
    '${_animeMouth(-167)}';
