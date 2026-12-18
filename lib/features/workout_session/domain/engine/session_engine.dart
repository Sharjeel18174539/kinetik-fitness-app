import '../entities/session_state.dart';

/// The player's rules as pure functions, so they are tested without timers.
class SessionEngine {
  SessionEngine._();

  /// One second passes. A timed step that reaches zero moves on by itself.
  static SessionState tick(SessionState s) {
    if (s.paused || s.finished) return s;
    final next = s.copyWith(elapsed: s.elapsed + 1);
    if (!next.step.isTimed) return next;
    if (next.remaining > 1) return next.copyWith(remaining: next.remaining - 1);
    return advance(next);
  }

  /// Finish the current step (counted as done) and go to the next.
  static SessionState advance(SessionState s) {
    if (s.finished) return s;
    final done = s.step.isWork ? s.workDone + 1 : s.workDone;
    return _goTo(s.copyWith(workDone: done), s.index + 1);
  }

  /// Skip the current step without counting it. Skipping a work step also skips the rest after it.
  static SessionState skip(SessionState s) {
    if (s.finished) return s;
    var target = s.index + 1;
    if (s.step.isWork && target < s.plan.steps.length && !s.plan.steps[target].isWork) target++;
    return _goTo(s, target);
  }

  /// Back to the previous work step.
  static SessionState previous(SessionState s) {
    var target = s.index - 1;
    while (target > 0 && !s.plan.steps[target].isWork) {
      target--;
    }
    if (target < 0) target = 0;
    return _goTo(s.copyWith(finished: false), target);
  }

  static SessionState togglePause(SessionState s) => s.finished ? s : s.copyWith(paused: !s.paused);

  /// Adds time to the current rest ("+20s").
  static SessionState extendRest(SessionState s, int seconds) =>
      s.step.isWork || s.finished ? s : s.copyWith(remaining: s.remaining + seconds);

  static SessionState _goTo(SessionState s, int index) {
    if (index >= s.plan.steps.length) return s.copyWith(finished: true, remaining: 0);
    return s.copyWith(index: index, remaining: s.plan.steps[index].seconds ?? 0);
  }
}
