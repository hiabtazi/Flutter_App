// lib/models/term_model.dart

class Term {
  final String id;
  final String term;

  Term({
    required this.id,
    required this.term,
  });

  factory Term.fromJson(Map<String, dynamic> json) {
    return Term(
      id: json['\$id'],
      term: json['term'] ?? '', 
    );
  }
}