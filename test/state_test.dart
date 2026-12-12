import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/state/content_cubit.dart';
import 'package:portfolio/core/state/content_state.dart';
import 'package:portfolio/modules/experience/bloc/role_expansion_cubit.dart';
import 'package:portfolio/modules/personal/bloc/device_preview_cubit.dart';
import 'package:portfolio/modules/personal/model/personal_detail_model.dart';
import 'package:portfolio/modules/home/bloc/home_bloc.dart';
import 'package:portfolio/modules/home/state/home_state.dart';

import 'fakes.dart';

void main() {
  test('ContentCubit emits loaded data', () async {
    final cubit = ContentCubit<int>(FakeRepository.value(7));
    await cubit.load();
    expect(cubit.state, isA<ContentLoaded<int>>());
    expect((cubit.state as ContentLoaded<int>).data, 7);
  });

  test('ContentCubit reports a failure and recovers on retry', () async {
    var fail = true;
    final cubit = ContentCubit<int>(FakeRepository(() async {
      if (fail) throw StateError('offline');
      return 1;
    }));
    await cubit.load();
    expect(cubit.state, isA<ContentFailed<int>>());
    fail = false;
    await cubit.load();
    expect(cubit.state, isA<ContentLoaded<int>>());
  });

  test('HomeBloc reveals only after every section and the fonts are in',
      () async {
    final a = ContentCubit<int>(FakeRepository.value(1));
    final b = ContentCubit<int>(FakeRepository.value(2));
    final fonts = Completer<void>();
    final home = HomeBloc({'A': a, 'B': b},
        fonts: fonts.future, minimumDisplay: Duration.zero);

    await a.load();
    await b.load();
    await pumpEventQueue();
    expect(home.state.doneCount, 2);
    expect(home.state.revealed, isFalse, reason: 'fonts still loading');

    fonts.complete();
    await pumpEventQueue();
    await Future<void>.delayed(Duration.zero);
    expect(home.state.revealed, isTrue);
  });

  test('HomeBloc marks a failed section and retries it', () async {
    final repo = FakeRepository<int>(() async => throw StateError('x'));
    final a = ContentCubit<int>(repo);
    final home = HomeBloc({'A': a}, fonts: Future.value());
    await a.load();
    await pumpEventQueue();
    expect(home.state.steps['A'], LoadStep.failed);
    expect(home.state.anyFailed, isTrue);
    home.retry('A');
    expect(repo.calls, 2);
  });

  test('RoleExpansionCubit toggles, expands and collapses', () {
    final c = RoleExpansionCubit();
    expect(c.state, {0});
    c.toggle(0);
    expect(c.state, isEmpty);
    c.expand(3);
    c.expand(3);
    expect(c.state, {3});
    c.expandAll([0, 1, 2]);
    expect(c.state, {0, 1, 2});
    c.collapseAll();
    expect(c.state, isEmpty);
  });

  test('DevicePreviewCubit answers after a delay and ignores taps meanwhile',
      () async {
    const q1 = ChatReply(id: 'a', label: 'Q1?', answer: 'A1');
    const q2 = ChatReply(id: 'b', label: 'Q2?', answer: 'A2');
    final c = DevicePreviewCubit(replyDelay: const Duration(milliseconds: 5));
    c.ask(q1);
    c.ask(q2); // ignored: still typing
    expect(c.state.typing, isTrue);
    expect(c.state.messages, [(fromKunal: false, text: 'Q1?')]);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(c.state.typing, isFalse);
    expect(c.state.messages.last, (fromKunal: true, text: 'A1'));
    expect(c.state.asked, {'a'});

    c.ask(q2);
    c.startOver(); // cancels the pending answer
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(c.state.messages, isEmpty);
    expect(c.state.asked, isEmpty);
    await c.close();
  });
}
