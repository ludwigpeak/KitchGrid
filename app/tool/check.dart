int passed = 0;
void test(String name, void Function() body) {
  try { body(); passed++; print('PASS $name'); }
  catch(e) { throw StateError('FAIL $name: $e'); }
}
void expect(Object? actual, Object? expected) {
  if(expected is Check) { if(!expected.matches(actual)) throw StateError('Expectation failed: $actual'); }
  else if(actual != expected) { throw StateError('Expected $expected, got $actual'); }
}
abstract class Check { bool matches(Object? value); }
class TypeCheck<T> implements Check { @override bool matches(Object? v) => v is T; }
Check isA<T>() => TypeCheck<T>();
class ThrowsCheck implements Check {
  final Check check;
  ThrowsCheck(this.check);
  @override bool matches(Object? v) {
    if(v is! Function) return false;
    try { v(); return false; } catch(e) { return check.matches(e); }
  }
}
Check throwsA(Check check) => ThrowsCheck(check);
