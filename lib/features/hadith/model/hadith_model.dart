class HadithModel {
  final String text;
  final String textBengali;
  final String book;
  final int number;
  final String? chapter;
  final String? grade;
  final String? narrator;

  const HadithModel({
    required this.text,
    required this.textBengali,
    required this.book,
    required this.number,
    this.chapter,
    this.grade,
    this.narrator,
  });

  String get bookDisplayName {
    const names = {
      'bukhari': 'সহীহ বুখারী',
      'muslim': 'সহীহ মুসলিম',
      'abu-daud': 'আবু দাউদ',
      'abudawud': 'আবু দাউদ',
      'tirmidzi': 'তিরমিজি',
      'tirmidhi': 'তিরমিজি',
      'nasai': 'নাসাঈ',
      'ibnmajah': 'ইবনে মাজাহ',
    };
    return names[book] ?? book;
  }

  /// Formatted reference string (e.g. সহীহ বুখারী • হাদিস নং: ১)
  String get referenceText => '$bookDisplayName • হাদিস নং: $number';

  /// Full version of Hadith (Bengali if available, otherwise original text)
  String get fullText => textBengali.isNotEmpty ? textBengali : text;

  /// Compatible getter returning full text
  String get shortText => fullText;

  Map<String, dynamic> toJson() => {
        'text': text,
        'textBengali': textBengali,
        'book': book,
        'number': number,
        if (chapter != null) 'chapter': chapter,
        if (grade != null) 'grade': grade,
        if (narrator != null) 'narrator': narrator,
      };

  factory HadithModel.fromJson(Map<String, dynamic> json) => HadithModel(
        text: json['text'] ?? '',
        textBengali: json['textBengali'] ?? '',
        book: json['book'] ?? '',
        number: json['number'] ?? 0,
        chapter: json['chapter'],
        grade: json['grade'],
        narrator: json['narrator'],
      );
}
