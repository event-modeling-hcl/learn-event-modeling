import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../bounded_contexts/workshop/api.dart';
import '../composition/workshop_controller.dart';
import 'blueprint_studio_overlay.dart';
import 'workshop_content.dart';
import 'workshop_svg.dart';

/// Bottom dialogue and interaction panel driven by the six read-model slices.
class WorkshopPanel extends StatelessComponent {
  const WorkshopPanel({
    super.key,
    required this.snapshot,
    required this.goalSpeaker,
    required this.nearGoal,
    required this.standingSlot,
    required this.selectedHandNote,
    required this.whyMessage,
    required this.yesMessage,
    required this.activeSpeaker,
    required this.gwtSelection,
    required this.pinkDraft,
    required this.copyStatus,
    required this.fileOpen,
    required this.onStart,
    required this.onAskWall,
    required this.onAskDomainEvent,
    required this.onWalkToGoal,
    required this.onSelectPhrase,
    required this.onSelectHandNote,
    required this.onHangAtSlot,
    required this.onAnswerOption,
    required this.onSelectGwt,
    required this.onTryRule,
    required this.onPinkChanged,
    required this.onHangOpenQuestion,
    required this.onContinue,
    required this.onCopyFile,
    required this.onOpenBlueprint,
    required this.onRestart,
  });

  final WorkshopSnapshot snapshot;
  final String goalSpeaker;
  final bool nearGoal;
  final int standingSlot;
  final String? selectedHandNote;
  final String whyMessage;
  final String yesMessage;
  final String activeSpeaker;
  final List<int?> gwtSelection;
  final String pinkDraft;
  final String copyStatus;
  final bool fileOpen;

  final VoidCallback onStart;
  final VoidCallback onAskWall;
  final VoidCallback onAskDomainEvent;
  final VoidCallback onWalkToGoal;
  final void Function(String expert, String phrase) onSelectPhrase;
  final void Function(String factName) onSelectHandNote;
  final void Function(int zeroBasedSlot) onHangAtSlot;
  final void Function(String questionId, String option) onAnswerOption;
  final void Function(int col, int idx) onSelectGwt;
  final VoidCallback onTryRule;
  final void Function(String value) onPinkChanged;
  final VoidCallback onHangOpenQuestion;
  final VoidCallback onContinue;
  final VoidCallback onCopyFile;
  final void Function(int iteration, BlueprintTab tab) onOpenBlueprint;
  final VoidCallback onRestart;

  @override
  Component build(BuildContext context) {
    final (speaker, words, body) = _buildContent();
    return section(
      id: 'panel',
      attributes: {'aria-live': 'polite'},
      [
        div(id: 'in', [
          div(id: 'face', classes: speaker, [RawText(portraitSvg(speaker))]),
          div(id: 'say', [
            h2([.text(speakerNames[speaker] ?? 'Eve')]),
            p(classes: 'words', words),
            if (yesMessage.isNotEmpty)
              p(classes: 'why yes', [.text(yesMessage)])
            else if (whyMessage.isNotEmpty)
              p(classes: 'why', [.text('${speaker == 'eve' ? '' : 'Eve asks: '}$whyMessage')]),
            ...body,
          ]),
        ]),
      ],
    );
  }

  (String, List<Component>, List<Component>) _buildContent() {
    final stage = snapshot.stage;
    if (!nearGoal && (goalSpeaker == 'rosa' || goalSpeaker == 'idris')) {
      final name = goalSpeaker == 'rosa' ? 'Rosa' : 'Idris';
      final List<Component> words = switch (stage) {
        SessionLifecycleState.listening => <Component>[
          .text('Two people know this shop. Each one knows a different half. '),
          b([.text('Listen to $name.')]),
        ],
        SessionLifecycleState.findingInformation => <Component>[
          .text('Rosa needs something from us. '),
          b([.text('Go to Rosa.')]),
        ],
        _ => <Component>[
          .text('Idris looks unhappy. '),
          b([.text('Ask him what is wrong.')]),
        ],
      };
      return (
        'eve',
        words,
        [
          div(classes: 'row', [
            button(type: .button, classes: 'go', onClick: onWalkToGoal, [.text('Go to $name')]),
          ]),
          p(classes: 'small', [
            .text('You can also walk with the arrow keys, swipe or hold ◀ ▶ on touch screens, or tap a person.'),
          ]),
        ],
      );
    }

    if (stage == null) {
      return (
        'eve',
        [
          .text(welcomePromptPrefix),
          b([.text(welcomePromptBold)]),
          .text(welcomePromptSuffix),
        ],
        [
          div(key: const ValueKey('welcome-actions'), classes: 'row', [
            button(type: .button, classes: 'go', onClick: onStart, [.text('I am ready')]),
            if (yesMessage != domainAndEventExplanation)
              button(type: .button, onClick: onAskDomainEvent, [.text('What is a domain and an event?')]),
            if (yesMessage != wallExplanation)
              button(type: .button, onClick: onAskWall, [.text('What is the paper on the wall?')]),
          ]),
        ],
      );
    }

    if (stage == SessionLifecycleState.listening) {
      if (goalSpeaker == 'eve') {
        return (
          'eve',
          [
            .text(
              'You hold six facts in your hand. Each one happened, and each one changed the shop. Now they need an order.',
            ),
          ],
          [
            div(classes: 'row', [
              button(type: .button, classes: 'go', onClick: onContinue, [.text('Hang them on the wall')]),
            ]),
          ],
        );
      }
      final heardState = goalSpeaker == 'rosa' ? snapshot.rosaPhrases : snapshot.idrisPhrases;
      final heardByPhrase = {for (final h in heardState.heard) h.phrase: h};
      final segments = expertTalks[goalSpeaker] ?? const [];
      return (
        goalSpeaker,
        [
          for (final seg in segments)
            switch (seg) {
              TalkText(:final text) => .text(text),
              TalkPhrase(:final phrase) => _phraseButton(goalSpeaker, phrase, heardByPhrase[phrase]),
            },
        ],
        [
          p(classes: 'small', [
            .text(
              'This bike shop is our domain. Select the words that tell a domain event — a concrete fact that happened and changed the shop. '
              '${heardState.hiddenFactCount} are still hidden.',
            ),
          ]),
        ],
      );
    }

    if (stage == SessionLifecycleState.ordering) {
      final notes = snapshot.notesInHand.notes;
      if (notes.isEmpty) {
        return (
          'eve',
          [.text('Look at the light. You can now walk through the whole story of one repair, from left to right.')],
          [
            div(classes: 'row', [
              button(type: .button, classes: 'go', onClick: onContinue, [.text('Continue')]),
            ]),
          ],
        );
      }
      final slotEmpty = standingSlot >= 0 && standingSlot < 6 && snapshot.wall.places[standingSlot].factName == null;
      return (
        'eve',
        [
          .text('Time goes from left to right along the wall. '),
          b([.text('Take a note, then select its place.')]),
        ],
        [
          div(classes: 'row hand', [
            for (final note in notes)
              button(
                type: .button,
                attributes: {'aria-pressed': '${selectedHandNote == note.value}'},
                onClick: () => onSelectHandNote(note.value),
                [.text(note.value)],
              ),
          ]),
          if (selectedHandNote != null && slotEmpty)
            div(classes: 'row', [
              button(
                type: .button,
                classes: 'go',
                onClick: () => onHangAtSlot(standingSlot),
                [.text('Hang it here, at place ${standingSlot + 1}')],
              ),
            ]),
        ],
      );
    }

    if (stage == SessionLifecycleState.writingRule) {
      final done = yesMessage.isNotEmpty || snapshot.wall.ruleNote;
      return (
        'eve',
        [
          .text('Now write the rule, so that nobody can read it in two ways. '),
          b([.text("Protect Rosa's money.")]),
        ],
        done
            ? [
                div(classes: 'row', [
                  button(type: .button, classes: 'go', onClick: onContinue, [.text('Continue')]),
                ]),
              ]
            : [
                div(classes: 'gwt', [
                  for (var col = 0; col < gwtRuleColumns.length; col++)
                    div([
                      h3([.text(gwtRuleColumns[col].heading)]),
                      div(classes: 'pick', [
                        for (var i = 0; i < gwtRuleColumns[col].options.length; i++)
                          button(
                            type: .button,
                            attributes: {'aria-pressed': '${gwtSelection[col] == i}'},
                            onClick: () => onSelectGwt(col, i),
                            [.text(gwtRuleColumns[col].options[i])],
                          ),
                      ]),
                    ]),
                ]),
                div(classes: 'row', [
                  button(
                    type: .button,
                    classes: 'go',
                    disabled: gwtSelection.contains(null),
                    onClick: onTryRule,
                    [.text('Try the rule')],
                  ),
                ]),
              ],
      );
    }

    if (stage == SessionLifecycleState.writingOpenQuestion) {
      return (
        'eve',
        [.text('A good wall shows what nobody knows. Write the question, in your own words.')],
        [
          label(htmlFor: 'pink', [.text('Your open question')]),
          textarea(
            id: 'pink',
            rows: 2,
            attributes: {'maxlength': '180'},
            onInput: onPinkChanged,
            [.text(pinkDraft)],
          ),
          div(classes: 'row', [
            button(type: .button, classes: 'go', onClick: onHangOpenQuestion, [.text('Hang the pink note')]),
          ]),
        ],
      );
    }

    if (stage == SessionLifecycleState.finished) {
      final topics = snapshot.result.topicsToRethink;
      final summaryText = topics.isEmpty
          ? 'You made no mistake.'
          : 'Think again tomorrow about ${_joinTopics(topics)}.';
      return (
        'eve',
        [
          .text(
            'Iteration 1 is complete! $summaryText Your event model is a real blueprint: inspect the Full Board, '
            'the Shop App UI, and the Slice Architecture — then enter Iteration 2!',
          ),
        ],
        [
          div(classes: 'row', [
            button(
              type: .button,
              classes: 'go',
              onClick: onContinue,
              [.text('Start Iteration 2: Customer Feedback →')],
            ),
            button(
              type: .button,
              onClick: () => onOpenBlueprint(1, BlueprintTab.board),
              [.text('Full Board')],
            ),
            button(
              type: .button,
              onClick: () => onOpenBlueprint(1, BlueprintTab.shopUi),
              [.text('Shop App UI')],
            ),
            button(
              type: .button,
              onClick: () => onOpenBlueprint(1, BlueprintTab.architecture),
              [.text('Slice Architecture')],
            ),
            button(type: .button, onClick: onCopyFile, [.text('Copy .em.hcl')]),
            if (copyStatus.isNotEmpty)
              span(
                id: 'ok',
                attributes: {'role': 'status'},
                styles: const Styles(alignSelf: .center),
                [.text(copyStatus)],
              ),
          ]),
          details(id: 'file', open: fileOpen, [
            summary([.text('Read the Iteration 1 .em.hcl file')]),
            pre(attributes: {'tabindex': '0'}, [.text(snapshot.result.modelFile)]),
          ]),
        ],
      );
    }

    if (stage == SessionLifecycleState.completed) {
      return (
        'eve',
        [
          .text(
            'All 3 iterations are complete! You modeled the shop with screens, actors, automations, and translations, '
            'shipped a 1-slice fix in Iteration 2, and deleted an obsolete slice while keeping Event Store history in Iteration 3.',
          ),
        ],
        [
          div(classes: 'row', [
            button(
              type: .button,
              classes: 'go',
              onClick: () => onOpenBlueprint(3, BlueprintTab.board),
              [.text('Open Iteration 3 Board')],
            ),
            button(
              type: .button,
              onClick: () => onOpenBlueprint(2, BlueprintTab.shopUi),
              [.text('Iter 2 Before/After UI')],
            ),
            button(
              type: .button,
              onClick: () => onOpenBlueprint(3, BlueprintTab.architecture),
              [.text('Slice Architecture')],
            ),
            button(
              type: .button,
              onClick: () => onOpenBlueprint(3, BlueprintTab.model),
              [.text('View All .em.hcl Files')],
            ),
            button(type: .button, onClick: onRestart, [.text('Play again')]),
          ]),
          p(classes: 'small', [
            .text(
              'Because domain events are the only interface between slices, you stay truly agile with zero coupling.',
            ),
          ]),
        ],
      );
    }

    // Question stages: namingDecisions, findingInformation, askingAboutRule, askingAboutOpenQuestion, reviewing.
    final activeQId = yesMessage.isNotEmpty
        ? (snapshot.lastAnsweredQuestionId ?? snapshot.currentQuestion.questionId?.value)
        : (snapshot.currentQuestion.questionId?.value ?? snapshot.lastAnsweredQuestionId);
    final spec = activeQId == null ? null : questionPrompts[activeQId];
    if (spec == null) {
      return (
        'eve',
        [.text('Continue to the next step.')],
        [
          div(classes: 'row', [
            button(type: .button, classes: 'go', onClick: onContinue, [.text('Continue')]),
          ]),
        ],
      );
    }
    final struck = {for (final opt in snapshot.currentQuestion.struckOptions) opt.value};
    final intro = snapshot.currentQuestion.reviewIntro;
    final words = <Component>[
      if (intro != null && yesMessage.isEmpty) .text('$intro '),
      for (final (text, isBold) in spec.parts) isBold ? b([.text(text)]) : Component.text(text),
    ];
    final showContinue = yesMessage.isNotEmpty || snapshot.currentQuestion.questionId == null;
    final iterNum = stage == SessionLifecycleState.iterationTwo
        ? 2
        : (stage == SessionLifecycleState.iterationThree ? 3 : null);
    final continueLabel = switch ((stage, snapshot.currentQuestion.questionId)) {
      (SessionLifecycleState.iterationTwo, null) => 'Start Iteration 3: Delete & Evolve →',
      (SessionLifecycleState.iterationThree, null) => 'Finish All 3 Iterations',
      _ => 'Continue',
    };
    return (
      spec.speaker,
      words,
      [
        if (showContinue)
          div(key: ValueKey('continue-$stage-${activeQId ?? 'done'}'), classes: 'row', [
            button(type: .button, classes: 'go', onClick: onContinue, [.text(continueLabel)]),
            if (iterNum != null)
              button(
                type: .button,
                onClick: () => onOpenBlueprint(iterNum, BlueprintTab.shopUi),
                [.text('Inspect Iter $iterNum UI & Board')],
              ),
          ])
        else
          div(key: ValueKey('options-$activeQId'), classes: 'row', [
            for (final opt in spec.options)
              button(
                type: .button,
                disabled: struck.contains(opt),
                onClick: () => onAnswerOption(activeQId!, opt),
                [.text(opt)],
              ),
          ]),
        if (!showContinue && iterNum != null)
          div(key: ValueKey('iter-shortcuts-$iterNum'), classes: 'row', [
            button(
              type: .button,
              onClick: () => onOpenBlueprint(iterNum, BlueprintTab.shopUi),
              [.text('Inspect Iter $iterNum Shop UI')],
            ),
            button(
              type: .button,
              onClick: () => onOpenBlueprint(iterNum, BlueprintTab.board),
              [.text('Inspect Iter $iterNum Full Board')],
            ),
            button(
              type: .button,
              onClick: () => onOpenBlueprint(iterNum, BlueprintTab.architecture),
              [.text('Slice Architecture')],
            ),
          ]),
      ],
    );
  }

  Component _phraseButton(String expert, String phrase, HeardPhrase? heard) {
    final isGot = heard != null && !heard.struck;
    final isStruck = heard != null && heard.struck;
    final cls = isGot ? 'ph got' : (isStruck ? 'ph no' : 'ph');
    return button(
      type: .button,
      classes: cls,
      disabled: isGot || isStruck,
      onClick: () => onSelectPhrase(expert, phrase),
      [.text(isGot ? (heard.factName ?? phrase) : phrase)],
    );
  }

  String _joinTopics(List<String> topics) {
    if (topics.length == 1) return topics.first;
    return '${topics.sublist(0, topics.length - 1).join(', ')} and ${topics.last}';
  }
}
