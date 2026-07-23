class Verb {
  final String base;
  final String spanish;
  final String past;
  final String participle;
  final String pronunciation;
  final String type;

  const Verb({
    required this.base,
    required this.spanish,
    required this.past,
    required this.participle,
    required this.pronunciation,
    required this.type,
  });

  factory Verb.fromJson(Map<String, dynamic> json) => Verb(
        base: json['base'] as String,
        spanish: json['spanish'] as String,
        past: json['past'] as String,
        participle: json['participle'] as String,
        pronunciation: json['pronunciation'] as String,
        type: json['type'] as String,
      );
}
