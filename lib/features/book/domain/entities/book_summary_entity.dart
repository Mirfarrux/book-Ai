class BookSummaryEntity {
  String? title;
  String? author;
  String? summary;
  int rating;
  bool isFavorite;

  BookSummaryEntity({
    this.title,
    this.author,
    this.summary,
    this.rating = 0,
    this.isFavorite = false,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'summary': summary,
    'rating': rating,
    'isFavorite': isFavorite,
  };

  factory BookSummaryEntity.fromJson(Map<String, dynamic> json) => BookSummaryEntity(
    title: json['title'] as String?,
    author: json['author'] as String?,
    summary: json['summary'] as String?,
    rating: json['rating'] as int? ?? 0,
    isFavorite: json['isFavorite'] as bool? ?? false,
  );
}