int fromSource(String source) {
  final cleaned = _stripStringsAndComments(source);
  const tokens = ['if', 'switch', 'while', 'for', '&&', '||'];

  var complexity = 1;
  for (final token in tokens) {
    complexity += _count(cleaned, token);
  }
  return complexity;
}

int _count(String src, String token) {
  if (token == '&&' || token == '||') {
    return RegExp(RegExp.escape(token)).allMatches(src).length;
  }
  return RegExp('\\b${RegExp.escape(token)}\\b').allMatches(src).length;
}

String _stripStringsAndComments(String source) {
  final comments = RegExp(r'//.*$|/\*[\s\S]*?\*/', multiLine: true);
  final noComments = source.replaceAll(comments, ' ');
  final strings = RegExp("\"(?:\\\\.|[^\"\\\\])*\"|'(?:\\\\.|[^'\\\\])*'");
  return noComments.replaceAll(strings, ' ');
}
