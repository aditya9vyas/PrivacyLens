import 'dart:ui';

class Mask {
  Mask(this.label, this.rect);
  final String label;
  final Rect rect;
  bool active = true;
  bool blur = false;
  Path? path;
  double strength = 12;
  bool contains(Offset p) => path?.contains(p) ?? rect.contains(p);
}

final rules = {
  'Email': RegExp(
    r'[\w.+-]+\s*@\s*[\w-]+(?:\s*\.\s*[\w-]+)*\s*\.\s*[a-zA-Z]{2,}',
  ),
  'PAN': RegExp(r'\b[A-Z]{5}\s*\d{4}\s*[A-Z]\b', caseSensitive: false),
  'IP address': RegExp(r'\b(?:\d{1,3}\s*\.\s*){3}\d{1,3}\b'),
  'Card': RegExp(r'\b(?:\d[ -]?){12,18}\d\b'),
  'Phone': RegExp(
    r'(?:\+?\d{1,3}[ -]?)?(?:\d{5}[ -]?\d{5}|\(?\d{3}\)?[ -]?\d{3}[ -]?\d{4})\b',
  ),
  'Aadhaar': RegExp(r'\b\d{4}[ -]?\d{4}[ -]?\d{4}\b'),
};

List<Mask> detect(List<dynamic> lines) {
  final result = <Mask>[];
  for (final List line in lines) {
    var text = '';
    final words = <(int, int, Rect)>[];
    for (final List w in line) {
      final start = text.length;
      text += (w[0] as String).replaceAll(RegExp('[‐‑–—]'), '-');
      words.add((
        start,
        text.length,
        Rect.fromLTRB(w[1] * 1.0, w[2] * 1.0, w[3] * 1.0, w[4] * 1.0),
      ));
      text += ' ';
    }
    final used = <Rect>{};
    for (final rule in rules.entries) {
      for (final m in rule.value.allMatches(text)) {
        final boxes = words
            .where((w) => w.$1 < m.end && w.$2 > m.start)
            .map((w) => w.$3)
            .toList();
        if (boxes.isEmpty || boxes.every(used.contains)) continue;
        used.addAll(boxes);
        result.add(
          Mask(
            rule.key,
            boxes.reduce((a, b) => a.expandToInclude(b)).inflate(5),
          ),
        );
      }
    }
  }
  return result;
}
