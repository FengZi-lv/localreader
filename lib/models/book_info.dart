/// Model representing book information
class BookInfo {
  final String bookName;
  final String bookAuthor;
  final String bookMainURL;
  final String bookCover;
  final String? bookDic;
  final Map<String, CatalogueItem>? bookCatalogue;

  BookInfo({
    required this.bookName,
    required this.bookAuthor,
    required this.bookMainURL,
    required this.bookCover,
    this.bookDic,
    this.bookCatalogue,
  });

  factory BookInfo.fromJson(Map<String, dynamic> json) {
    return BookInfo(
      bookName: json['bookName'] as String? ?? '',
      bookAuthor: json['bookAuthor'] as String? ?? '',
      bookMainURL: json['bookMainURL'] as String? ?? '',
      bookCover: (json['bookCover'] is List)
          ? (json['bookCover'] as List).last as String
          : json['bookCover'] as String? ?? '',
      bookDic: json['bookDic'] as String?,
      bookCatalogue: json['bookCatalogue'] != null
          ? (json['bookCatalogue'] as Map<String, dynamic>).map(
              (key, value) => MapEntry(
                key,
                CatalogueItem.fromJson(value as Map<String, dynamic>),
              ),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookName': bookName,
      'bookAuthor': bookAuthor,
      'bookMainURL': bookMainURL,
      'bookCover': bookCover,
      if (bookDic != null) 'bookDic': bookDic,
      if (bookCatalogue != null)
        'bookCatalogue': bookCatalogue!.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
    };
  }

  BookInfo copyWith({
    String? bookName,
    String? bookAuthor,
    String? bookMainURL,
    String? bookCover,
    String? bookDic,
    Map<String, CatalogueItem>? bookCatalogue,
  }) {
    return BookInfo(
      bookName: bookName ?? this.bookName,
      bookAuthor: bookAuthor ?? this.bookAuthor,
      bookMainURL: bookMainURL ?? this.bookMainURL,
      bookCover: bookCover ?? this.bookCover,
      bookDic: bookDic ?? this.bookDic,
      bookCatalogue: bookCatalogue ?? this.bookCatalogue,
    );
  }
}

/// Model representing a catalogue item (chapter)
class CatalogueItem {
  final String name;
  final List<String> url;
  final String status;
  final String localPath;

  CatalogueItem({
    required this.name,
    required this.url,
    this.status = 'undownloaded',
    this.localPath = '',
  });

  factory CatalogueItem.fromJson(Map<String, dynamic> json) {
    return CatalogueItem(
      name: json['name'] as String? ?? json['title'] as String? ?? '',
      url: json['url'] is List
          ? (json['url'] as List).map((e) => e.toString()).toList()
          : [json['url'].toString()],
      status: json['status'] as String? ?? 'undownloaded',
      localPath: json['localPath'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'url': url,
      'status': status,
      'localPath': localPath,
    };
  }

  CatalogueItem copyWith({
    String? name,
    List<String>? url,
    String? status,
    String? localPath,
  }) {
    return CatalogueItem(
      name: name ?? this.name,
      url: url ?? this.url,
      status: status ?? this.status,
      localPath: localPath ?? this.localPath,
    );
  }
}
