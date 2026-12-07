/// Exact rational arithmetic from decimal input. No binary floating point.
/// Round half away from zero only at a concept's output boundary.
class Dec implements Comparable<Dec> {
  final BigInt n, d;
  factory Dec(BigInt n, [BigInt? denominator]) {
    var d = denominator ?? BigInt.one;
    if (d == BigInt.zero) throw ArgumentError('Division by zero');
    if (d.isNegative) {
      n = -n;
      d = -d;
    }
    final g = n.gcd(d);
    return Dec._(n ~/ g, d ~/ g);
  }
  const Dec._(this.n, this.d);
  factory Dec.parse(Object value) {
    if (value is! String || !RegExp(r'^-?\d+(\.\d{1,12})?$').hasMatch(value)) {
      throw FormatException('Expected decimal string with at most 12 places');
    }
    final parts = value.split('.');
    return Dec(
      BigInt.parse(parts.join()),
      BigInt.from(10).pow(parts.length == 1 ? 0 : parts[1].length),
    );
  }
  factory Dec.i(int value) => Dec(BigInt.from(value));
  static final zero = Dec.i(0), one = Dec.i(1);
  Dec operator +(Dec b) => Dec(n * b.d + b.n * d, d * b.d);
  Dec operator -(Dec b) => Dec(n * b.d - b.n * d, d * b.d);
  Dec operator *(Dec b) => Dec(n * b.n, d * b.d);
  Dec operator /(Dec b) => Dec(n * b.d, d * b.n);
  bool operator <(Dec b) => compareTo(b) < 0;
  bool operator >(Dec b) => compareTo(b) > 0;
  bool operator <=(Dec b) => compareTo(b) <= 0;
  bool operator >=(Dec b) => compareTo(b) >= 0;
  @override
  int compareTo(Dec b) => (n * b.d).compareTo(b.n * d);
  @override
  bool operator ==(Object other) =>
      other is Dec && n == other.n && d == other.d;
  @override
  int get hashCode => Object.hash(n, d);
  Dec min(Dec b) => this < b ? this : b;
  Dec max(Dec b) => this > b ? this : b;
  String fixed([int places = 2]) {
    final scale = BigInt.from(10).pow(places), a = n.abs() * scale;
    var q = a ~/ d;
    if ((a % d) * BigInt.two >= d) q += BigInt.one;
    final s = q.toString().padLeft(places + 1, '0');
    final sign = n.isNegative && q != BigInt.zero ? '-' : '';
    return places == 0
        ? '$sign$s'
        : '$sign${s.substring(0, s.length - places)}.${s.substring(s.length - places)}';
  }

  Dec rounded([int places = 2]) => Dec.parse(fixed(places));
  Map<String, String> get exact => {
    'numerator': n.toString(),
    'denominator': d.toString(),
  };
}
