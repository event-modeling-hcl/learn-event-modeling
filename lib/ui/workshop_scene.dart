import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:web/web.dart' as web;

import '../bounded_contexts/workshop/api.dart';
import 'workshop_svg.dart';

/// Imperative navigation bridge for the animated SVG workshop scene.
final class SceneBridge {
  void Function(double targetX, {bool fast, VoidCallback? onArrive})? _walkTo;
  void Function()? _reset;
  void Function(String speaker)? _pulseTalk;

  void walkTo(double targetX, {bool fast = true, VoidCallback? onArrive}) {
    _walkTo?.call(targetX, fast: fast, onArrive: onArrive);
  }

  void reset() => _reset?.call();

  void pulseTalk(String speaker) => _pulseTalk?.call(speaker);
}

/// Interactive side-scrolling illustrated SVG workshop scene.
class WorkshopScene extends StatefulComponent {
  const WorkshopScene({
    super.key,
    required this.bridge,
    required this.places,
    required this.ruleNote,
    required this.openQuestionNote,
    this.automationNote = false,
    this.translationNote = false,
    this.priceProblemAdded = false,
    this.quoteAutomationRemoved = false,
    this.declineSlicesAdded = false,
    required this.orderingStage,
    required this.hasSelectedNoteInHand,
    required this.finale,
    required this.goalSpeaker,
    required this.onPlayerMoved,
    required this.onHookSelected,
  });

  final SceneBridge bridge;
  final List<WallPlace> places;
  final bool ruleNote;
  final bool openQuestionNote;
  final bool automationNote;
  final bool translationNote;
  final bool priceProblemAdded;
  final bool quoteAutomationRemoved;
  final bool declineSlicesAdded;
  final bool orderingStage;
  final bool hasSelectedNoteInHand;
  final bool finale;
  final String goalSpeaker;
  final void Function(double playerX) onPlayerMoved;
  final void Function(int zeroBasedSlot) onHookSelected;

  @override
  State<WorkshopScene> createState() => _WorkshopSceneState();
}

class _WorkshopSceneState extends State<WorkshopScene> {
  final GlobalNodeKey<web.HTMLElement> _sceneKey = GlobalNodeKey();
  final Set<String> _settledNotes = {};
  final Set<String> _knownNotes = {};

  double _px = 150;
  double _ex = 340;
  double? _tx;
  bool _fast = false;
  double _cx = 0;
  double _cs = 0;
  bool _keyLeft = false;
  bool _keyRight = false;
  int _rafId = 0;
  double _lastTime = 0;
  VoidCallback? _onArrive;

  StreamSubscription<web.KeyboardEvent>? _keyDownSub;
  StreamSubscription<web.KeyboardEvent>? _keyUpSub;
  StreamSubscription<web.Event>? _blurSub;
  StreamSubscription<web.Event>? _resizeSub;

  bool get _reducedMotion => web.window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  @override
  void initState() {
    super.initState();
    component.bridge
      .._walkTo = _walkTo
      .._reset = _reset
      .._pulseTalk = _pulseTalk;

    _keyDownSub = web.EventStreamProviders.keyDownEvent.forTarget(web.window).listen(_onKeyDown);
    _keyUpSub = web.EventStreamProviders.keyUpEvent.forTarget(web.window).listen(_onKeyUp);
    _blurSub = web.EventStreamProviders.blurEvent.forTarget(web.window).listen((_) {
      _keyLeft = false;
      _keyRight = false;
    });
    _resizeSub = web.EventStreamProviders.resizeEvent.forTarget(web.window).listen((_) => _applyCamera());
    _scheduleInitialPlacement();
  }

  @override
  void didUpdateComponent(covariant WorkshopScene oldComponent) {
    super.didUpdateComponent(oldComponent);
    _settledNotes.addAll(_knownNotes);
    _knownNotes.addAll(_currentNoteKeys());
    _scheduleInitialPlacement();
  }

  Set<String> _currentNoteKeys() {
    final keys = <String>{};
    for (var i = 0; i < component.places.length; i++) {
      final wp = component.places[i];
      if (wp.factName != null) keys.add('f:$i');
      if (wp.decisionName != null) keys.add('c:$i');
      if (wp.listName != null) keys.add('v:$i');
    }
    if (component.ruleNote) keys.add('rule');
    if (component.openQuestionNote) keys.add('pink');
    if (component.automationNote) keys.add('auto');
    if (component.translationNote) keys.add('trans');
    if (component.declineSlicesAdded) keys.add('dec');
    return keys;
  }

  @override
  void dispose() {
    if (_rafId != 0) web.window.cancelAnimationFrame(_rafId);
    _keyDownSub?.cancel();
    _keyUpSub?.cancel();
    _blurSub?.cancel();
    _resizeSub?.cancel();
    super.dispose();
  }

  void _scheduleInitialPlacement() {
    web.window.requestAnimationFrame(
      ((JSNumber _) {
        if (!mounted) return;
        _applyCamera();
        _applyPeople();
      }).toJS,
    );
  }

  void _reset() {
    _px = 150;
    _ex = 340;
    _tx = null;
    _cs = 0;
    _onArrive = null;
    _settledNotes.clear();
    _knownNotes.clear();
    component.onPlayerMoved(_px);
    _scheduleInitialPlacement();
  }

  void _pulseTalk(String speaker) {
    final root = _sceneKey.currentNode;
    if (root == null) return;
    final talking = root.querySelectorAll('.talk');
    for (var i = 0; i < talking.length; i++) {
      (talking.item(i) as web.Element?)?.classList.remove('talk');
    }
    final target = root.querySelector('#p-$speaker');
    if (target != null) {
      target.getBoundingClientRect();
      target.classList.add('talk');
    }
  }

  double _eveSpot() {
    final candidates = [190, -190, 330, -330].map((d) => _px + d).where((x) => x > 70 && x < worldEnd - 90).toList();
    for (final c in candidates) {
      if ((c - rosaX).abs() > 150 && (c - idrisX).abs() > 150) return c;
    }
    return candidates.isEmpty ? 340 : candidates.first;
  }

  void _walkTo(double x, {bool fast = true, VoidCallback? onArrive}) {
    _tx = x.clamp(90, worldEnd - 60);
    _fast = fast;
    _onArrive = onArrive;
    if (_reducedMotion) {
      _px = _tx!;
      _tx = null;
      _ex = _eveSpot();
      _applyCamera();
      _applyPeople();
      component.onPlayerMoved(_px);
      final cb = _onArrive;
      _onArrive = null;
      cb?.call();
      return;
    }
    _startLoop();
  }

  void _startLoop() {
    if (_rafId != 0) return;
    _lastTime = web.window.performance.now();
    _rafId = web.window.requestAnimationFrame(_tick.toJS);
  }

  void _tick(JSNumber nowJs) {
    _rafId = 0;
    if (!mounted) return;
    final now = nowJs.toDartDouble;
    final dt = math.min(0.05, (now - _lastTime) / 1000.0);
    _lastTime = now;

    var v = 0.0;
    if (_keyLeft || _keyRight) {
      _tx = null;
      _onArrive = null;
      v = (_keyRight ? 1.0 : 0.0) - (_keyLeft ? 1.0 : 0.0);
      _px = (_px + v * 460 * dt).clamp(90, worldEnd - 60);
    } else if (_tx != null) {
      final delta = _tx! - _px;
      final step = (_fast ? 1150.0 : 520.0) * dt;
      v = delta == 0 ? 0.0 : delta.sign;
      if (delta.abs() <= step) {
        _px = _tx!;
        _tx = null;
        final cb = _onArrive;
        _onArrive = null;
        component.onPlayerMoved(_px);
        cb?.call();
      } else {
        _px += v * step;
      }
    }

    final eveDelta = _eveSpot() - _ex;
    final eveMove = eveDelta.abs() < 2
        ? 0.0
        : eveDelta.sign * math.min(eveDelta.abs(), math.max(90.0, eveDelta.abs() * 3) * dt);
    _ex += eveMove;

    final far = _applyCamera();
    _applyPeople(walking: v != 0);
    component.onPlayerMoved(_px);

    if (v != 0 || eveMove.abs() > 0.1 || far) {
      _startLoop();
    }
  }

  bool _applyCamera() {
    final root = _sceneKey.currentNode;
    final cam = root?.querySelector('#cam');
    if (root == null || cam == null) return false;
    final b = root.getBoundingClientRect();
    if (b.height <= 0 || b.width <= 0) return false;
    final s0 = b.height / 640.0;
    final fin = component.finale && web.window.innerWidth >= 700;
    final s = fin ? math.min(s0, b.width / 2640.0) : s0;
    final vw = b.width / s;
    final focus = fin ? 1660.0 : _px + (_ex > _px ? 60 : -60);
    final want = fin
        ? 1660.0 - vw / 2
        : (vw > worldEnd + 60 ? (worldEnd - vw) / 2 : (focus - vw / 2).clamp(0.0, worldEnd + 60 - vw));
    if (_cs == 0 || _reducedMotion || (_tx == null && (want - _cx).abs() < 1)) {
      _cx = want;
      _cs = s;
    } else {
      _cx += (want - _cx) * 0.12;
      _cs = s;
    }
    cam.setAttribute('transform', 'matrix($_cs 0 0 $_cs ${-_cx * _cs} 0)');
    return (want - _cx).abs() > 1;
  }

  void _applyPeople({bool walking = false}) {
    final root = _sceneKey.currentNode;
    if (root == null) return;
    final you = root.querySelector('#p-you');
    final eve = root.querySelector('#p-eve');
    you?.setAttribute('transform', 'translate($_px $floorY)');
    eve?.setAttribute('transform', 'translate($_ex $floorY)');
    if (you != null) {
      if (walking) {
        you.classList.add('walk');
      } else {
        you.classList.remove('walk');
      }
    }
  }

  void _onClickScene(web.Event event) {
    final target = event.target;
    if (target == null || !target.isA<web.Element>()) return;
    final el = target as web.Element;
    final hook = el.closest('.hook');
    if (hook != null) {
      final slot = int.tryParse(hook.getAttribute('data-h') ?? '');
      if (slot != null) _activateHook(slot);
      return;
    }
    final personEl = el.closest('[data-p]');
    final person = personEl?.getAttribute('data-p');
    if (person == 'rosa' || person == 'idris') {
      final pos = person == 'rosa' ? rosaX : idrisX;
      _walkTo(pos - (_px > pos ? -105 : 105), fast: true);
      return;
    }
    if (!component.finale && event.isA<web.MouseEvent>() && _cs > 0) {
      final me = event as web.MouseEvent;
      final b = _sceneKey.currentNode?.getBoundingClientRect();
      if (b != null) {
        _walkTo((me.clientX - b.left) / _cs + _cx, fast: false);
      }
    }
  }

  void _activateHook(int slot) {
    if (!component.hasSelectedNoteInHand) {
      component.onHookSelected(slot);
      return;
    }
    _walkTo(placeX(slot) - 20, fast: true, onArrive: () => component.onHookSelected(slot));
  }

  void _onKeyDown(web.KeyboardEvent e) {
    final target = e.target;
    if (target != null && target.isA<web.Element>()) {
      final el = target as web.Element;
      final hook = el.closest('.hook');
      if (hook != null && (e.key == 'Enter' || e.key == ' ')) {
        e.preventDefault();
        final slot = int.tryParse(hook.getAttribute('data-h') ?? '');
        if (slot != null) _activateHook(slot);
        return;
      }
      final tag = el.tagName.toUpperCase();
      if (tag == 'TEXTAREA' || tag == 'PRE') return;
    }
    if (e.metaKey || e.ctrlKey || e.altKey || component.finale) return;
    if (e.key == 'ArrowLeft' || e.key == 'ArrowRight') {
      e.preventDefault();
      _onArrive = null;
      if (e.key == 'ArrowLeft') _keyLeft = true;
      if (e.key == 'ArrowRight') _keyRight = true;
      if (_reducedMotion) {
        _px = (_px + (e.key == 'ArrowLeft' ? -60 : 60)).clamp(90, worldEnd - 60);
        _ex = _eveSpot();
        _applyCamera();
        _applyPeople();
        component.onPlayerMoved(_px);
      } else {
        _startLoop();
      }
    }
  }

  void _onKeyUp(web.KeyboardEvent e) {
    if (e.key == 'ArrowLeft') _keyLeft = false;
    if (e.key == 'ArrowRight') _keyRight = false;
  }

  @override
  Component build(BuildContext context) {
    final nearGoal =
        component.goalSpeaker == 'eve' ||
        (component.goalSpeaker == 'rosa' && (_px - rosaX).abs() < 150) ||
        (component.goalSpeaker == 'idris' && (_px - idrisX).abs() < 150);
    final wallMarkup = buildWallSvg(
      places: component.places,
      ruleNote: component.ruleNote,
      openQuestionNote: component.openQuestionNote,
      automationNote: component.automationNote,
      translationNote: component.translationNote,
      priceProblemAdded: component.priceProblemAdded,
      quoteAutomationRemoved: component.quoteAutomationRemoved,
      declineSlicesAdded: component.declineSlicesAdded,
      orderingStage: component.orderingStage,
      hasSelectedNoteInHand: component.hasSelectedNoteInHand,
      settledNotes: _settledNotes,
    );
    final markMarkup = nearGoal ? '' : buildGoalMarkSvg(component.goalSpeaker);
    final camTransform = _cs > 0 ? 'matrix($_cs 0 0 $_cs ${-_cx * _cs} 0)' : 'matrix(1 0 0 1 0 0)';
    final svgMarkup =
        '<svg class="world" role="group"><g id="cam" transform="$camTransform">'
        '${buildBackgroundSvg()}'
        '<g id="wall">$wallMarkup</g>'
        '<g>${buildMidgroundSvg()}</g>'
        '<g id="folk">'
        '${buildPersonGroupSvg('rosa', rosaX)}'
        '${buildPersonGroupSvg('idris', idrisX)}'
        '${buildPersonGroupSvg('eve', _ex)}'
        '${buildPersonGroupSvg('you', _px)}'
        '<g id="mark">$markMarkup</g>'
        '</g></g></svg>';

    return section(
      key: _sceneKey,
      id: 'scene',
      attributes: {'aria-label': 'The workshop. Use the left and right arrow keys to walk.'},
      events: {'click': _onClickScene},
      [RawText(svgMarkup)],
    );
  }
}
