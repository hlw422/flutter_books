class Book {
  final String id;
  final String title;
  final String? author;
  final String? thumbnail;
  final String link;
  final String? publisher;
  final String? info;

  const Book({
    required this.id,
    required this.title,
    this.author,
    this.thumbnail,
    required this.link,
    this.publisher,
    this.info,
  });

  String get format {
    if (info == null) return 'unknown';
    final lower = info!.toLowerCase();
    if (lower.contains('pdf')) return 'PDF';
    if (lower.contains('epub')) return 'Epub';
    if (lower.contains('cbr')) return 'Cbr';
    if (lower.contains('cbz')) return 'Cbz';
    return 'unknown';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Book && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
