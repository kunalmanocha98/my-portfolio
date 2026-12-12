import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/state/content_cubit.dart';
import 'package:portfolio/core/state/content_state.dart';
import 'package:portfolio/modules/experience/bloc/role_expansion_cubit.dart';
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
}
