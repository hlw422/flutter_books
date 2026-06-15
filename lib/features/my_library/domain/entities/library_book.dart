class LibraryBook {
  final String id;
  final String title;
  final String? author;
  final String? thumbnail;
  final String link;
  final String? publisher;
  final String? info;
  final String? format;
  final String? description;
  final DateTime addedAt;

  const LibraryBook({
    required this.id,
    required this.title,
    this.author,
    this.thumbnail,
    required this.link,
    this.publisher,
    this.info,
    this.format,
    this.description,
    required this.addedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LibraryBook &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
