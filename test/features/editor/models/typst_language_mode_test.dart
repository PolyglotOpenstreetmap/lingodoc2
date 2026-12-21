import 'package:flutter_test/flutter_test.dart';
import 'package:highlight/highlight.dart';
import 'package:lingodoc/features/editor/models/typst_language_mode.dart';

/// Flattens the highlight tree into (class, text) pairs for every classed
/// span, plus the unclassed text collected under the key `null`.
List<(String?, String)> _spans(String source) {
  final hl = Highlight()..registerLanguage('typst', typstMode);
  final result = hl.parse(source, language: 'typst');
  final out = <(String?, String)>[];
  void walk(Node node, String? cls) {
    final c = node.className ?? cls;
    if (node.value != null) out.add((c, node.value!));
    for (final child in node.children ?? const <Node>[]) {
      walk(child, c);
    }
  }

  for (final node in result.nodes ?? const <Node>[]) {
    walk(node, null);
  }
  return out;
}

String _classOf(String source, String text) {
  final hit = _spans(source).where((s) => s.$2.contains(text)).toList();
  expect(hit, isNotEmpty, reason: '"$text" not found as a span in: $source');
  return hit.first.$1 ?? 'plain';
}

void main() {
  const chapter = '''
// A chapter
#import "../lang.typ": current-lang

#let lang-content = (
  en: [
    = Introduction <intro>

    Welcome to *this* project, see _the guide_ and @intro.
    More at https://example.com/docs today.

    - first item
    + second item
    3. third item
    / Term: its description

    Use `raw text` and \$x^2\$ here, but \\*not strong\\*.
    #figure(image("a.png", width: 80%), caption: [A *bold* caption])
    #v(1em)
  ],
  nl: [
    == Inleiding
    Gewone tekst.
  ],
)

#lang-content.at(current-lang, default: lang-content.en)
''';

  test('body text is plain, not one colour for the whole block', () {
    expect(_classOf(chapter, 'Welcome to'), 'plain');
    expect(_classOf(chapter, 'Gewone tekst'), 'plain');
  });

  test('markup inside content blocks', () {
    expect(_classOf(chapter, 'Introduction'), 'section');
    expect(_classOf(chapter, 'Inleiding'), 'section');
    expect(_classOf(chapter, 'this'), 'strong');
    expect(_classOf(chapter, 'the guide'), 'emphasis');
    expect(_classOf(chapter, '@intro'), 'link');
    expect(_classOf(chapter, 'https://example.com/docs'), 'link');
    expect(_classOf(chapter, '<intro>'), 'symbol');
    expect(_classOf(chapter, 'raw text'), 'string');
    expect(_classOf(chapter, 'x^2'), 'variable');
    expect(_classOf(chapter, '3.'), 'bullet');
    expect(_classOf(chapter, '/ Term:'), 'bullet');
  });

  test('list markers', () {
    final bullets = _spans(
      chapter,
    ).where((s) => s.$1 == 'bullet').map((s) => s.$2.trim()).toList();
    expect(bullets, containsAll(['-', '+', '3.', '/ Term:']));
  });

  test('escaped markers do not start markup', () {
    expect(_classOf(chapter, 'not strong'), 'plain');
  });

  test('code: keywords, calls, strings, numbers, comments', () {
    expect(_classOf(chapter, '#import'), 'keyword');
    expect(_classOf(chapter, '#let'), 'keyword');
    expect(_classOf(chapter, '#figure'), 'built_in');
    expect(_classOf(chapter, '#v'), 'built_in');
    expect(_classOf(chapter, '#lang-content.at'), 'built_in');
    expect(_classOf(chapter, 'a.png'), 'string');
    expect(_classOf(chapter, '80%'), 'number');
    expect(_classOf(chapter, 'A chapter'), 'comment');
    expect(_classOf(chapter, 'bold'), 'strong');
  });

  test('markup resumes after a call with arguments', () {
    const source = '[#link("https://a.b")[site] and *more* text]';
    expect(_classOf(source, 'more'), 'strong');
    expect(_classOf(source, 'text'), 'plain');
  });

  test('top-level markup, as in main.typ', () {
    const source = '= Title\n\nSome *bold* text.\n#set text(size: 11pt)\n';
    expect(_classOf(source, 'Title'), 'section');
    expect(_classOf(source, 'bold'), 'strong');
    expect(_classOf(source, '#set'), 'keyword');
    expect(_classOf(source, '11pt'), 'number');
  });

  test('an unclosed marker stops at the end of its line', () {
    const source = '[a *dangling marker\nnext line stays plain]';
    expect(_classOf(source, 'next line stays plain'), 'plain');
  });
}
