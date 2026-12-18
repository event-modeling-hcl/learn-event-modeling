import 'dart:async';
import 'dart:js_interop';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:web/web.dart' as web;

import 'bounded_contexts/workshop/api.dart';
import 'composition/workshop_controller.dart';
import 'platform/browser/local_storage_json_storage.dart';
import 'platform/event_store/json_event_store.dart';
import 'ui/blueprint_studio_overlay.dart';
import 'ui/event_store_sidebar.dart';
import 'ui/help_overlay.dart';
import 'ui/workshop_content.dart';
import 'ui/workshop_panel.dart';
import 'ui/workshop_scene.dart';
import 'ui/workshop_svg.dart';

/// Root Jaspr client application for Eve's workshop.
class App extends StatefulComponent {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final WorkshopController _controller;
  final SceneBridge _sceneBridge = SceneBridge();

  WorkshopSnapshot? _snapshot;
  double _playerX = 150;
  String? _selectedHandNote;
  String _whyMessage = '';
  String _yesMessage = '';
  List<int?> _gwtSelection = [null, null, null];
  String _pinkDraft = defaultOpenQuestion;
  String _copyStatus = '';
  String _jsonCopyStatus = '';
  bool _fileOpen = false;
  bool _sidebarOpen = false;
  EventSidebarTab _sidebarTab = EventSidebarTab.events;
  bool _helpOpen = false;
  bool _blueprintOpen = false;
  int _blueprintIteration = 1;
  BlueprintTab _blueprintTab = BlueprintTab.board;
  String _blueprintCopyStatus = '';
  String _lastPulsed = '';
  StreamSubscription<web.KeyboardEvent>? _globalKeySub;

  @override
  void initState() {
    super.initState();
    final store = JsonEventStore(
      storage: const LocalStorageJsonStorage(key: 'eve-workshop-1'),
      extractTags: (e) => workshopEventTags(e as WorkshopEvent),
      encode: (e) => encodeWorkshopEvent(e as WorkshopEvent),
      decode: decodeWorkshopEvent,
    );
    _controller = WorkshopController(eventStore: store);
    _globalKeySub = web.EventStreamProviders.keyDownEvent.forTarget(web.window).listen(_onGlobalKeyDown);
    unawaited(_reload(restoreReply: true));
  }

  @override
  void dispose() {
    _globalKeySub?.cancel();
    super.dispose();
  }

  void _onGlobalKeyDown(web.KeyboardEvent e) {
    if (e.key == 'Escape') {
      if (_blueprintOpen) {
        setState(() => _blueprintOpen = false);
      } else if (_helpOpen) {
        setState(() => _helpOpen = false);
      } else if (_sidebarOpen) {
        setState(() => _sidebarOpen = false);
      }
      return;
    }
    final target = e.target;
    if (target != null && target.isA<web.Element>()) {
      final tag = (target as web.Element).tagName.toUpperCase();
      if (tag == 'TEXTAREA' || tag == 'INPUT') return;
    }
    if (e.key == '?') {
      e.preventDefault();
      setState(() => _helpOpen = !_helpOpen);
    }
  }

  Future<void> _reload({bool restoreReply = false}) async {
    final snap = await _controller.loadSnapshot();
    if (!mounted) return;
    setState(() {
      _snapshot = snap;
      if (restoreReply && _yesMessage.isEmpty) {
        if (snap.stage == SessionLifecycleState.writingRule && snap.wall.ruleNote) {
          _yesMessage = ruleSuccessReply;
        } else if (snap.lastEveReply != null && snap.currentQuestion.questionId == null) {
          _yesMessage = snap.lastEveReply!;
        }
      }
    });
    _pulseCurrentSpeaker();
  }

  String _goalSpeaker(WorkshopSnapshot snap) {
    return switch (snap.stage) {
      SessionLifecycleState.listening =>
        snap.rosaPhrases.hiddenFactCount > 0 ? 'rosa' : (snap.idrisPhrases.hiddenFactCount > 0 ? 'idris' : 'eve'),
      SessionLifecycleState.findingInformation => 'rosa',
      SessionLifecycleState.askingAboutRule => 'idris',
      _ => 'eve',
    };
  }

  bool _isNearGoal(String goal) {
    if (goal == 'eve') return true;
    final targetX = goal == 'rosa' ? rosaX : idrisX;
    return (_playerX - targetX).abs() < 150;
  }

  int _standingSlot() {
    final k = ((_playerX - wallX0) / wallDx).round();
    return (k >= 0 && k < 6 && (_playerX - placeX(k)).abs() < 110) ? k : -1;
  }

  /// Animates the talking person once for each new reply of Eve.
  void _pulseCurrentSpeaker() {
    final snap = _snapshot;
    if (snap == null) return;
    final goal = _goalSpeaker(snap);
    final speaker = _yesMessage.isNotEmpty || _whyMessage.isNotEmpty ? 'eve' : (!_isNearGoal(goal) ? 'eve' : goal);
    final text = _yesMessage.isNotEmpty ? _yesMessage : _whyMessage;
    if (text.isNotEmpty && text != _lastPulsed) {
      _lastPulsed = text;
      _sceneBridge.pulseTalk(speaker);
    }
  }

  Future<void> _onStart() async {
    _whyMessage = '';
    _yesMessage = '';
    await _controller.startWorkshop();
    await _reload();
  }

  void _onAskWall() {
    setState(() {
      _whyMessage = '';
      _yesMessage = wallExplanation;
    });
    _pulseCurrentSpeaker();
  }

  void _onAskDomainEvent() {
    setState(() {
      _whyMessage = '';
      _yesMessage = domainAndEventExplanation;
    });
    _pulseCurrentSpeaker();
  }

  void _onWalkToGoal() {
    final snap = _snapshot;
    if (snap == null) return;
    final goal = _goalSpeaker(snap);
    if (goal == 'rosa' || goal == 'idris') {
      final pos = goal == 'rosa' ? rosaX : idrisX;
      _sceneBridge.walkTo(pos - (_playerX > pos ? -105 : 105), fast: true);
    }
  }

  Future<void> _onSelectPhrase(String expert, String phrase) async {
    final sid = _snapshot?.activeSessionId;
    if (sid == null) return;
    final res = await _controller.selectPhrase(sid, expert, phrase);
    _whyMessage = res.eveQuestion ?? '';
    _yesMessage = '';
    await _reload();
  }

  void _onSelectHandNote(String factName) {
    setState(() {
      _selectedHandNote = _selectedHandNote == factName ? null : factName;
      _whyMessage = '';
    });
  }

  Future<void> _onHangAtSlot(int zeroBasedSlot) async {
    final sid = _snapshot?.activeSessionId;
    if (sid == null) return;
    final res = await _controller.hangFactNote(sid, _selectedHandNote, zeroBasedSlot + 1);
    if (res.hung) {
      _selectedHandNote = null;
      _whyMessage = '';
    } else {
      _whyMessage = res.eveQuestion ?? '';
    }
    _yesMessage = '';
    await _reload();
  }

  Future<void> _onAnswerOption(String questionId, String option) async {
    final sid = _snapshot?.activeSessionId;
    if (sid == null) return;
    final res = await _controller.answerQuestion(sid, questionId, option);
    if (res.eveReply != null) {
      _yesMessage = res.eveReply!;
      _whyMessage = '';
    } else {
      _whyMessage = res.eveQuestion ?? '';
      _yesMessage = '';
    }
    await _reload();
  }

  void _onSelectGwt(int col, int idx) {
    setState(() {
      final next = List<int?>.of(_gwtSelection);
      next[col] = idx;
      _gwtSelection = next;
      _whyMessage = '';
    });
  }

  Future<void> _onTryRule() async {
    final sid = _snapshot?.activeSessionId;
    if (sid == null || _gwtSelection.contains(null)) return;
    final g = gwtRuleColumns[0].options[_gwtSelection[0]!];
    final w = gwtRuleColumns[1].options[_gwtSelection[1]!];
    final t = gwtRuleColumns[2].options[_gwtSelection[2]!];
    final res = await _controller.writeRule(sid, g, w, t);
    if (res.accepted) {
      _yesMessage = ruleSuccessReply;
      _whyMessage = '';
    } else {
      _whyMessage = res.eveQuestion ?? '';
      _yesMessage = '';
    }
    await _reload();
  }

  Future<void> _onHangOpenQuestion() async {
    final sid = _snapshot?.activeSessionId;
    if (sid == null) return;
    _whyMessage = '';
    _yesMessage = '';
    await _controller.hangOpenQuestion(sid, _pinkDraft);
    await _reload();
  }

  Future<void> _onContinue() async {
    final snap = _snapshot;
    final sid = snap?.activeSessionId;
    if (snap == null || sid == null) return;
    final stage = snap.stage;

    // Closing Eve's reply inside a multi-question stage records no event.
    const multiQuestionStages = {
      SessionLifecycleState.namingDecisions,
      SessionLifecycleState.learningAutomations,
      SessionLifecycleState.reviewing,
      SessionLifecycleState.iterationTwo,
      SessionLifecycleState.iterationThree,
    };
    if (multiQuestionStages.contains(stage) && snap.currentQuestion.questionId != null) {
      setState(() {
        _yesMessage = '';
        _whyMessage = '';
      });
      return;
    }

    _yesMessage = '';
    _whyMessage = '';
    _gwtSelection = [null, null, null];
    await _controller.continueWorkshop(sid);
    await _reload();

    if (stage == SessionLifecycleState.listening) {
      _sceneBridge.walkTo(placeX(0) - 20, fast: true);
    } else if (stage == SessionLifecycleState.writingRule) {
      _sceneBridge.walkTo(placeX(1) + 180, fast: true);
    } else if (stage == SessionLifecycleState.learningAutomations) {
      _sceneBridge.walkTo(placeX(2) - 150, fast: true);
    }
  }

  Future<void> _onCopyFile() async {
    final text = _snapshot?.result.modelFile ?? '';
    try {
      await web.window.navigator.clipboard.writeText(text).toDart;
      setState(() => _copyStatus = 'Copied.');
    } catch (_) {
      setState(() {
        _fileOpen = true;
        _copyStatus = 'The browser blocked the copy. Select the text below.';
      });
    }
  }

  Future<void> _onCopyBlueprintModel(String text) async {
    try {
      await web.window.navigator.clipboard.writeText(text).toDart;
      setState(() => _blueprintCopyStatus = 'Copied.');
    } catch (_) {
      setState(() => _blueprintCopyStatus = 'Copy blocked.');
    }
  }

  Future<void> _onCopyEventJson() async {
    final text = _snapshot?.rawJson ?? '[]';
    try {
      await web.window.navigator.clipboard.writeText(text).toDart;
      setState(() => _jsonCopyStatus = 'Copied.');
    } catch (_) {
      setState(() => _jsonCopyStatus = 'Copy blocked.');
    }
  }

  Future<void> _onRestart() async {
    final sid = _snapshot?.activeSessionId;
    if (sid != null) {
      await _controller.restartWorkshop(sid);
    }
    _selectedHandNote = null;
    _whyMessage = '';
    _yesMessage = sid != null ? restartEventStoreExplanation : '';
    _gwtSelection = [null, null, null];
    _pinkDraft = defaultOpenQuestion;
    _copyStatus = '';
    _fileOpen = false;
    _lastPulsed = '';
    _sceneBridge.reset();
    await _reload();
  }

  Future<void> _onClearStorage() async {
    _controller.clearStorage();
    _selectedHandNote = null;
    _whyMessage = '';
    _yesMessage = '';
    _gwtSelection = [null, null, null];
    _pinkDraft = defaultOpenQuestion;
    _copyStatus = '';
    _jsonCopyStatus = '';
    _fileOpen = false;
    _helpOpen = false;
    _lastPulsed = '';
    _sceneBridge.reset();
    await _reload();
  }

  void _onPlayerMoved(double nextX) {
    final snap = _snapshot;
    if (snap == null) {
      _playerX = nextX;
      return;
    }
    final goal = _goalSpeaker(snap);
    final oldNear = _isNearGoal(goal);
    final oldSlot = _standingSlot();
    _playerX = nextX;
    final newNear = _isNearGoal(goal);
    final newSlot = _standingSlot();
    if (oldNear != newNear || (snap.stage == SessionLifecycleState.ordering && oldSlot != newSlot)) {
      setState(() {});
    }
  }

  @override
  Component build(BuildContext context) {
    final snap = _snapshot;
    if (snap == null) {
      return main_(classes: _sidebarOpen ? 'with-drawer' : null, [
        header([
          h1([.text("Eve's workshop")]),
        ]),
      ]);
    }
    final progress = snap.progress;
    final doneSet = {for (final s in progress.doneSteps) s.value};
    final currentStep = progress.currentStep.value;
    final stepIndex = workshopSteps.indexOf(currentStep).clamp(0, workshopSteps.length - 1);
    final goal = _goalSpeaker(snap);
    final nearGoal = _isNearGoal(goal);
    final allDone = doneSet.length >= workshopSteps.length;
    final isFinale = snap.stage == SessionLifecycleState.finished || snap.stage == SessionLifecycleState.completed;

    return main_(classes: _sidebarOpen ? 'with-drawer' : null, [
      header([
        h1([.text("Eve's workshop")]),
        ul(id: 'steps', [
          for (final step in workshopSteps)
            li(
              classes: doneSet.contains(step) ? 'done' : (!allDone && step == currentStep ? 'now' : ''),
              attributes: !allDone && step == currentStep ? {'aria-current': 'step'} : null,
              [.text(step)],
            ),
        ]),
        span(id: 'short', [.text('Step ${stepIndex + 1} of ${workshopSteps.length}: $currentStep')]),
        span(classes: 'header-actions', [
          button(
            id: 'blueprint-toggle',
            type: .button,
            onClick: () => setState(() => _blueprintOpen = true),
            [.text('Blueprint')],
          ),
          button(
            id: 'events-toggle',
            type: .button,
            attributes: {
              'aria-pressed': '$_sidebarOpen',
              'aria-expanded': '$_sidebarOpen',
              'aria-controls': 'event-drawer',
            },
            onClick: () => setState(() {
              _sidebarOpen = !_sidebarOpen;
              _jsonCopyStatus = '';
            }),
            [.text('Events (${snap.eventLog.length})')],
          ),
          button(id: 'again', type: .button, onClick: _onRestart, [.text('Restart')]),
        ]),
      ]),
      div(classes: 'stage-wrap', [
        WorkshopScene(
          bridge: _sceneBridge,
          places: snap.wall.places,
          ruleNote: snap.wall.ruleNote,
          openQuestionNote: snap.wall.openQuestionNote,
          automationNote: snap.wall.automationNote,
          translationNote: snap.wall.translationNote,
          priceProblemAdded: snap.wall.priceProblemAdded,
          quoteAutomationRemoved: snap.wall.quoteAutomationRemoved,
          declineSlicesAdded: snap.wall.declineSlicesAdded,
          orderingStage: snap.stage == SessionLifecycleState.ordering,
          hasSelectedNoteInHand: _selectedHandNote != null,
          finale: isFinale,
          goalSpeaker: goal,
          onPlayerMoved: _onPlayerMoved,
          onHookSelected: _onHangAtSlot,
        ),
        button(
          id: 'help-hint',
          type: .button,
          classes: 'help-hint',
          attributes: {
            'aria-haspopup': 'dialog',
            'aria-expanded': '$_helpOpen',
            'title': 'How to play (?)',
          },
          onClick: () => setState(() => _helpOpen = true),
          [
            span(classes: 'help-badge', [.text('?')]),
            span(classes: 'help-label', [.text('How to play')]),
          ],
        ),
        div(
          classes: isFinale ? 'touch-pad finale-only-mobile' : 'touch-pad',
          attributes: {'role': 'group', 'aria-label': 'Touch walk controls'},
          [
            button(
              id: 'walk-left',
              type: .button,
              classes: 'touch-btn',
              attributes: {'aria-label': 'Walk left'},
              events: {
                'pointerdown': (e) {
                  e.preventDefault();
                  _sceneBridge.startWalk(-1);
                },
                'pointerup': (_) => _sceneBridge.stopWalk(),
                'pointercancel': (_) => _sceneBridge.stopWalk(),
                'pointerleave': (_) => _sceneBridge.stopWalk(),
                'contextmenu': (e) => e.preventDefault(),
              },
              [.text('◀')],
            ),
            button(
              id: 'walk-right',
              type: .button,
              classes: 'touch-btn',
              attributes: {'aria-label': 'Walk right'},
              events: {
                'pointerdown': (e) {
                  e.preventDefault();
                  _sceneBridge.startWalk(1);
                },
                'pointerup': (_) => _sceneBridge.stopWalk(),
                'pointercancel': (_) => _sceneBridge.stopWalk(),
                'pointerleave': (_) => _sceneBridge.stopWalk(),
                'contextmenu': (e) => e.preventDefault(),
              },
              [.text('▶')],
            ),
          ],
        ),
      ]),
      WorkshopPanel(
        snapshot: snap,
        goalSpeaker: goal,
        nearGoal: nearGoal,
        standingSlot: _standingSlot(),
        selectedHandNote: _selectedHandNote,
        whyMessage: _whyMessage,
        yesMessage: _yesMessage,
        activeSpeaker: goal,
        gwtSelection: _gwtSelection,
        pinkDraft: _pinkDraft,
        copyStatus: _copyStatus,
        fileOpen: _fileOpen,
        onStart: _onStart,
        onAskWall: _onAskWall,
        onAskDomainEvent: _onAskDomainEvent,
        onWalkToGoal: _onWalkToGoal,
        onSelectPhrase: _onSelectPhrase,
        onSelectHandNote: _onSelectHandNote,
        onHangAtSlot: _onHangAtSlot,
        onAnswerOption: _onAnswerOption,
        onSelectGwt: _onSelectGwt,
        onTryRule: _onTryRule,
        onPinkChanged: (v) => _pinkDraft = v,
        onHangOpenQuestion: _onHangOpenQuestion,
        onContinue: _onContinue,
        onCopyFile: _onCopyFile,
        onOpenBlueprint: (iter, tab) => setState(() {
          _blueprintIteration = iter;
          _blueprintTab = tab;
          _blueprintCopyStatus = '';
          _blueprintOpen = true;
        }),
        onRestart: _onRestart,
      ),
      EventStoreSidebar(
        open: _sidebarOpen,
        activeTab: _sidebarTab,
        snapshot: snap,
        jsonCopyStatus: _jsonCopyStatus,
        onSelectTab: (tab) => setState(() => _sidebarTab = tab),
        onCopyJson: _onCopyEventJson,
        onClearStorage: _onClearStorage,
        onClose: () => setState(() => _sidebarOpen = false),
      ),
      HelpOverlay(
        open: _helpOpen,
        onClose: () => setState(() => _helpOpen = false),
        onClearStorage: _onClearStorage,
      ),
      BlueprintStudioOverlay(
        open: _blueprintOpen,
        iteration: _blueprintIteration,
        tab: _blueprintTab,
        iterationOneModel: snap.result.modelFile,
        copyStatus: _blueprintCopyStatus,
        onSelectIteration: (iter) => setState(() {
          _blueprintIteration = iter;
          _blueprintCopyStatus = '';
        }),
        onSelectTab: (tab) => setState(() {
          _blueprintTab = tab;
          _blueprintCopyStatus = '';
        }),
        onCopyModel: _onCopyBlueprintModel,
        onClose: () => setState(() => _blueprintOpen = false),
      ),
    ]);
  }
}
