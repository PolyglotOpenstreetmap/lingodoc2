import 'package:highlight/highlight.dart' show Mode;

/// Typst language mode for syntax highlighting.
///
/// A Typst file mixes two worlds: *code* (after `#`, inside call arguments)
/// and *markup* (the body text, usually inside `[...]` content blocks). Both
/// are highlighted:
///
/// - code: keywords, literals, strings, numbers, `#function` names, comments
/// - markup: headings, `*strong*`, `_emphasis_`, list and enum markers,
///   term lists, `` `raw` `` text, `$math$`, `<labels>`, `@references`, links
///
/// Body text itself keeps the editor's default colour, so the structure
/// stands out against it.
final Mode typstMode = Mode(
  refs: {
    'lineComment': Mode(
      className: 'comment',
      begin: r'//',
      end: r'$',
      relevance: 0,
    ),
    'blockComment': Mode(
      className: 'comment',
      begin: r'/\*',
      end: r'\*/',
      relevance: 0,
    ),
    'string': Mode(
      className: 'string',
      begin: '"',
      end: '"',
      contains: [Mode(begin: r'\\.')],
    ),
    'rawBlock': Mode(className: 'string', begin: '```', end: '```'),
    'raw': Mode(className: 'string', begin: '`', end: '`'),
    'math': Mode(
      className: 'variable',
      begin: r'\$',
      end: r'\$',
      contains: [Mode(begin: r'\\.')],
      relevance: 0,
    ),
    'number': Mode(
      className: 'number',
      begin: r'\b\d+(\.\d+)?(pt|mm|cm|in|em|fr|deg|rad|%)?',
      relevance: 0,
    ),

    // `\*`, `\_`, `\#` ...: an escaped character never starts markup.
    'escape': Mode(begin: r'\\[^\s]', relevance: 0),

    // #let, #import, ... : code keywords introduced from markup.
    'hashKeyword': Mode(
      className: 'keyword',
      begin:
          r'#(let|set|show|import|include|if|else|for|while|return|context)\b',
      relevance: 10,
    ),
    // #name(...) : a call. The arguments are code, so prose rules stop
    // applying until the closing parenthesis.
    'hashCall': Mode(
      begin: r'#[a-zA-Z_][\w-]*(\.[a-zA-Z_][\w-]*)*\(',
      returnBegin: true,
      end: r'\)',
      keywords: _codeKeywords,
      contains: [
        // The name takes the opening parenthesis with it (unstyled), so
        // that parenthesis is not mistaken for a nested group.
        Mode(
          className: 'built_in',
          begin: r'#[a-zA-Z_][\w-]*(\.[a-zA-Z_][\w-]*)*',
          end: r'\(',
          excludeEnd: true,
        ),
        Mode(ref: 'codeParens'),
        ..._codeAtoms,
      ],
      relevance: 10,
    ),
    // #name without arguments: a variable or a call taking only [content].
    'hashName': Mode(
      className: 'built_in',
      begin: r'#[a-zA-Z_][\w-]*(\.[a-zA-Z_][\w-]*)*',
      relevance: 10,
    ),
    // ( ... ) in code: arrays, dictionaries, argument lists.
    'codeParens': Mode(
      begin: r'\(',
      end: r'\)',
      keywords: _codeKeywords,
      contains: [Mode(self: true), ..._codeAtoms],
      relevance: 0,
    ),

    // [ ... ] : markup. No class of its own, so prose keeps the default
    // colour; nested blocks recurse.
    'content': Mode(begin: r'\[', end: r'\]', contains: _markup, relevance: 0),

    // = Heading (to the end of the line, or of the enclosing block)
    'heading': Mode(
      className: 'section',
      begin: r'^[ \t]*=+[ \t]+',
      end: r'$|(?=\])',
      contains: [
        Mode(ref: 'escape'),
        Mode(ref: 'lineComment'),
        Mode(ref: 'label'),
      ],
      relevance: 10,
    ),
    // - item, + item, 1. item, / Term: description
    'listMarker': Mode(
      className: 'bullet',
      begin: r'^[ \t]*([-+]|\d+\.)[ \t]',
      relevance: 0,
    ),
    'termMarker': Mode(
      className: 'bullet',
      begin: r'^[ \t]*/[ \t]+[^:\n\]]+:',
      relevance: 0,
    ),
    // *strong* and _emphasis_, kept to one line so a stray marker cannot
    // restyle the rest of the file.
    'strong': Mode(
      className: 'strong',
      // (The first character is part of the begin pattern: this highlighter
      // re-tests a match in isolation, so a lookahead would never succeed.)
      begin: r'\*[^\s*]',
      end: r'\*|$',
      contains: [Mode(ref: 'escape')],
      relevance: 0,
    ),
    'emphasis': Mode(
      className: 'emphasis',
      begin: r'\b_[^\s_]',
      end: r'_\b|$',
      contains: [Mode(ref: 'escape')],
      relevance: 0,
    ),
    'label': Mode(
      className: 'symbol',
      begin: r'<[a-zA-Z_][\w:.-]*>',
      relevance: 0,
    ),
    'reference': Mode(
      className: 'link',
      begin: r'@[a-zA-Z_][\w:.-]*[\w]|@[a-zA-Z_]',
      relevance: 0,
    ),
    'url': Mode(
      className: 'link',
      begin: r'https?://[^\s\]\)<>]+',
      relevance: 0,
    ),
  },
  case_insensitive: false,
  // The top level is markup as far as Typst is concerned, but LingoDoc
  // chapters are mostly `#let x = ( lang: [ ... ] )`, so code keywords and
  // numbers are recognised here too.
  keywords: _codeKeywords,
  contains: [
    ..._markup,
    Mode(ref: 'codeParens'),
    Mode(ref: 'number'),
  ],
);

const Map<String, String> _codeKeywords = {
  'keyword':
      'let set show import include if else for while in return break continue '
      'as not and or context',
  'literal': 'true false none auto',
};

/// What can appear in code besides nested parentheses.
final List<Mode> _codeAtoms = [
  Mode(ref: 'lineComment'),
  Mode(ref: 'blockComment'),
  Mode(ref: 'string'),
  Mode(ref: 'rawBlock'),
  Mode(ref: 'raw'),
  Mode(ref: 'math'),
  Mode(ref: 'content'),
  Mode(ref: 'label'),
  Mode(ref: 'number'),
];

/// What can appear in body text.
final List<Mode> _markup = [
  Mode(ref: 'lineComment'),
  Mode(ref: 'blockComment'),
  Mode(ref: 'escape'),
  Mode(ref: 'url'),
  Mode(ref: 'rawBlock'),
  Mode(ref: 'raw'),
  Mode(ref: 'math'),
  Mode(ref: 'string'),
  Mode(ref: 'hashKeyword'),
  Mode(ref: 'hashCall'),
  Mode(ref: 'hashName'),
  Mode(ref: 'heading'),
  Mode(ref: 'listMarker'),
  Mode(ref: 'termMarker'),
  Mode(ref: 'strong'),
  Mode(ref: 'emphasis'),
  Mode(ref: 'label'),
  Mode(ref: 'reference'),
  Mode(ref: 'content'),
];
