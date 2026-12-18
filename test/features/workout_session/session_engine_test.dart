import 'package:flutter_test/flutter_test.dart';
import 'package:kinetik/features/workout_session/domain/engine/session_engine.dart';
import 'package:kinetik/features/workout_session/domain/entities/session_plan.dart';
import 'package:kinetik/features/workout_session/domain/entities/session_state.dart';

void main() {
  const plan = SessionPlan(title: 'T', source: SessionSource.quick, steps: [
    SessionStep(kind: StepKind.work, exerciseId: 'plank', name: 'Plank', seconds: 3),
    SessionStep.rest(seconds: 2),
    SessionStep(kind: StepKind.work, exerciseId: 'squat', name: 'Squats', reps: 10),
    SessionStep.rest(seconds: 2),
    SessionStep(kind: StepKind.work, exerciseId: 'crunch', name: 'Crunches', reps: 12),
  ]);
  final start = SessionState.start(plan, DateTime(2026, 1, 1));

  SessionState ticks(SessionState s, int n) {
    for (var i = 0; i < n; i++) {
      s = SessionEngine.tick(s);
    }
    return s;
  }

  test('a timed step counts down and moves on by itself', () {
    var s = ticks(start, 2);
    expect(s.index, 0);
    expect(s.remaining, 1);
    s = SessionEngine.tick(s);
    expect(s.index, 1, reason: 'now resting');
    expect(s.workDone, 1);
    expect(s.remaining, 2);
    expect(s.elapsed, 3);
  });

  test('a rep step waits for Done', () {
    var s = ticks(start, 5); // plank 3 + rest 2
    expect(s.index, 2);
    s = ticks(s, 30);
    expect(s.index, 2, reason: 'reps have no timer');
    s = SessionEngine.advance(s);
    expect(s.index, 3);
    expect(s.workDone, 2);
  });

  test('pause stops the clock', () {
    var s = SessionEngine.togglePause(start);
    s = ticks(s, 10);
    expect(s.remaining, 3);
    expect(s.elapsed, 0);
  });

  test('skip does not count the move and jumps over its rest', () {
    final s = SessionEngine.skip(start);
    expect(s.index, 2);
    expect(s.workDone, 0);
  });

  test('previous goes back to the last work step', () {
    var s = SessionEngine.skip(start); // at squats
    s = SessionEngine.previous(s);
    expect(s.index, 0);
    expect(s.remaining, 3);
  });

  test('finishing the last step ends the session', () {
    var s = SessionEngine.skip(SessionEngine.skip(start)); // at crunches
    s = SessionEngine.advance(s);
    expect(s.finished, isTrue);
    expect(SessionEngine.tick(s), s);
  });

  test('extra rest only applies to rests', () {
    expect(SessionEngine.extendRest(start, 20).remaining, 3);
    final resting = ticks(start, 3);
    expect(SessionEngine.extendRest(resting, 20).remaining, 22);
  });

  test('tidy drops leading, doubled and trailing rests', () {
    final t = SessionPlan.tidy(const [
      SessionStep.rest(seconds: 5),
      SessionStep(kind: StepKind.work, name: 'A', seconds: 10),
      SessionStep.rest(seconds: 5),
      SessionStep.rest(seconds: 5),
      SessionStep(kind: StepKind.work, name: 'B', seconds: 10),
      SessionStep.rest(seconds: 5),
    ]);
    expect(t.map((s) => s.kind), [StepKind.work, StepKind.rest, StepKind.work]);
  });
}
