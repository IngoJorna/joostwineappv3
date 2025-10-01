import 'package:collection/collection.dart';


class SearchQuery {
  final List<String> include;
  final List<String> exclude;

  SearchQuery({required this.include, required this.exclude});
}

class SearchQueryParser {
  static SearchQuery parse(String query) {
    final include = <String>[];
    final exclude = <String>[];
    final terms = query.split(RegExp(r'\s+'));
    for (final term in terms) {
      if (term.isEmpty) continue;
      if (term.startsWith('-')) {
        exclude.add(term.substring(1).toLowerCase());
      } else {
        include.add(term.toLowerCase());
      }
    }
    return SearchQuery(include: include, exclude: exclude);
  }
}
