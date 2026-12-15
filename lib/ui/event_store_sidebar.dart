import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../bounded_contexts/workshop/api.dart';
import '../composition/workshop_controller.dart';

enum EventSidebarTab { events, state }

/// Slide-out sidebar inspecting the live localStorage Event Store and computed read models.
class EventStoreSidebar extends StatelessComponent {
  const EventStoreSidebar({
    super.key,
    required this.open,
    required this.activeTab,
    required this.snapshot,
    required this.jsonCopyStatus,
    required this.onSelectTab,
    required this.onCopyJson,
    required this.onClose,
  });

  final bool open;
  final EventSidebarTab activeTab;
  final WorkshopSnapshot snapshot;
  final String jsonCopyStatus;
  final void Function(EventSidebarTab tab) onSelectTab;
  final VoidCallback onCopyJson;
  final VoidCallback onClose;

  @override
  Component build(BuildContext context) {
    final events = snapshot.eventLog;
    return aside(
      id: 'event-drawer',
      classes: open ? 'drawer open' : 'drawer',
      attributes: {
        'aria-label': 'Event Store Inspector',
        'aria-hidden': '${!open}',
      },
      [
        div(classes: 'drawer-head', [
          div([
            h2([.text('Event Store')]),
            p(classes: 'drawer-sub', [
              code([.text("localStorage['eve-workshop-1']")]),
            ]),
          ]),
          button(
            type: .button,
            classes: 'drawer-close',
            attributes: {'aria-label': 'Close Event Store sidebar'},
            onClick: onClose,
            [.text('×')],
          ),
        ]),
        div(
          classes: 'drawer-tabs',
          attributes: {'role': 'tablist'},
          [
            button(
              type: .button,
              classes: activeTab == EventSidebarTab.events ? 'tab active' : 'tab',
              attributes: {'role': 'tab', 'aria-selected': '${activeTab == EventSidebarTab.events}'},
              onClick: () => onSelectTab(EventSidebarTab.events),
              [.text('Events (${events.length})')],
            ),
            button(
              type: .button,
              classes: activeTab == EventSidebarTab.state ? 'tab active' : 'tab',
              attributes: {'role': 'tab', 'aria-selected': '${activeTab == EventSidebarTab.state}'},
              onClick: () => onSelectTab(EventSidebarTab.state),
              [.text('Computed State')],
            ),
          ],
        ),
        div(classes: 'drawer-body', [
          if (activeTab == EventSidebarTab.events) _buildEventsTab(events) else _buildStateTab(),
        ]),
      ],
    );
  }

  Component _buildEventsTab(List<WorkshopEvent> events) {
    if (events.isEmpty) {
      return p(classes: 'drawer-empty', [
        .text('No events recorded yet. Select “I am ready” to append '),
        code([.text('WorkshopStartedEvent')]),
        .text('.'),
      ]);
    }
    return div(classes: 'ev-list', [
      for (var i = events.length - 1; i >= 0; i--) _buildEventCard(i + 1, events[i], isLatest: i == events.length - 1),
    ]);
  }

  Component _buildEventCard(int seq, WorkshopEvent event, {required bool isLatest}) {
    final encoded = encodeWorkshopEvent(event);
    final typeName = encoded['type'] as String;
    final session = encoded['sessionId'] as String;
    final payloadEntries = encoded.entries.where((e) => e.key != 'type' && e.key != 'sessionId').toList();
    final tone = _eventTone(event);
    return article(
      classes: isLatest ? 'ev-card latest' : 'ev-card',
      [
        div(classes: 'ev-meta', [
          span(classes: 'ev-seq', [.text('#$seq')]),
          span(classes: 'ev-badge $tone', [.text(typeName)]),
          span(classes: 'ev-sid', [.text(session)]),
        ]),
        if (payloadEntries.isNotEmpty)
          dl(classes: 'ev-fields', [
            for (final entry in payloadEntries) ...[
              dt([.text(entry.key)]),
              dd([.text('${entry.value}')]),
            ],
          ]),
      ],
    );
  }

  String _eventTone(WorkshopEvent event) {
    return switch (event) {
      FactFoundEvent() || FactNoteHungEvent() => 'fact',
      PhraseStruckEvent() || FactNoteMisplacedEvent() || AnswerMissedEvent() || RuleAttemptRejectedEvent() => 'miss',
      OpenQuestionHungEvent() => 'hot',
      WorkshopRestartedEvent() => 'restart',
      _ => 'flow',
    };
  }

  Component _buildStateTab() {
    final wall = snapshot.wall;
    final hungCount = wall.places.where((place) => place.factName != null).length;
    final decisionCount = wall.places.where((place) => place.decisionName != null).length;
    final listCount = wall.places.where((place) => place.listName != null).length;
    return div(classes: 'state-cards', [
      _stateCard('session', [
        ('activeSessionId', snapshot.activeSessionId?.value ?? 'none (welcome)'),
        ('stage', snapshot.stage?.name ?? 'welcome'),
      ]),
      _stateCard('workshop_progress', [
        ('currentStep', snapshot.progress.currentStep.value),
        (
          'doneSteps',
          snapshot.progress.doneSteps.isEmpty ? '[]' : snapshot.progress.doneSteps.map((step) => step.value).join(', '),
        ),
      ]),
      _stateCard('phrases_heard', [
        ('rosa', '${3 - snapshot.rosaPhrases.hiddenFactCount}/3 facts (${snapshot.rosaPhrases.heard.length} heard)'),
        ('idris', '${3 - snapshot.idrisPhrases.hiddenFactCount}/3 facts (${snapshot.idrisPhrases.heard.length} heard)'),
      ]),
      _stateCard('notes_in_hand', [
        (
          'notes',
          snapshot.notesInHand.notes.isEmpty ? '[]' : snapshot.notesInHand.notes.map((n) => n.value).join(', '),
        ),
      ]),
      _stateCard('wall', [
        ('facts hung', '$hungCount / 6'),
        ('decisions', '$decisionCount / 6'),
        ('lists', '$listCount / 3'),
        ('ruleNote', '${wall.ruleNote}'),
        ('openQuestionNote', '${wall.openQuestionNote}'),
      ]),
      _stateCard('current_question', [
        ('questionId', snapshot.currentQuestion.questionId?.value ?? 'none'),
        (
          'struckOptions',
          snapshot.currentQuestion.struckOptions.isEmpty
              ? '[]'
              : snapshot.currentQuestion.struckOptions.map((o) => o.value).join(', '),
        ),
      ]),
      _stateCard('workshop_result', [
        (
          'topicsToRethink',
          snapshot.result.topicsToRethink.isEmpty ? '[]' : snapshot.result.topicsToRethink.join(', '),
        ),
      ]),
      details(classes: 'raw-json', [
        summary([.text('Raw localStorage JSON')]),
        div(classes: 'raw-actions', [
          button(type: .button, classes: 'raw-copy', onClick: onCopyJson, [.text('Copy JSON')]),
          if (jsonCopyStatus.isNotEmpty) span(classes: 'raw-status', [.text(jsonCopyStatus)]),
        ]),
        pre([.text(snapshot.rawJson)]),
      ]),
    ]);
  }

  Component _stateCard(String title, List<(String, String)> rows) {
    return div(classes: 'st-card', [
      h3([.text(title)]),
      dl(classes: 'ev-fields', [
        for (final (k, v) in rows) ...[
          dt([.text(k)]),
          dd([.text(v)]),
        ],
      ]),
    ]);
  }
}
