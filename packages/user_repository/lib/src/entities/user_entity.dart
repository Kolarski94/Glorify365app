class MyUserEntity {
  String userId;
  String email;
  String name;
  bool hasActiveCart;
  List<String> bookmarkedBookIds; // Added for bookmarks
  List<Map<String, dynamic>>?
      bookmarkedImpressions; // Added for impression bookmarks
  int currentStreak; // Added for streak
  int longestStreak; // Added for streak
  DateTime? lastLoginDate; // Added for streak

  MyUserEntity({
    required this.userId,
    required this.email,
    required this.name,
    required this.hasActiveCart,
    this.bookmarkedBookIds = const [], // Initialize with empty list
    this.bookmarkedImpressions = const [], // Initialize with empty list
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastLoginDate,
  });

  Map<String, Object?> toDocument() {
    return {
      'userId': userId,
      'email': email,
      'name': name,
      'hasActiveCart': hasActiveCart,
      'bookmarkedBookIds': bookmarkedBookIds, // Add to document
      'bookmarkedImpressions': bookmarkedImpressions, // Add to document
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastLoginDate':
          lastLoginDate?.toIso8601String(), // Store as ISO 8601 string
    };
  }

  static MyUserEntity fromDocument(Map<String, dynamic> doc) {
    return MyUserEntity(
      userId: doc['userId'],
      email: doc['email'],
      name: doc['name'],
      hasActiveCart: doc['hasActiveCart'],
      bookmarkedBookIds: List<String>.from(doc['bookmarkedBookIds'] ??
          []), // Get from document, default to empty list
      bookmarkedImpressions: doc['bookmarkedImpressions'] != null
          ? List<Map<String, dynamic>>.from(doc['bookmarkedImpressions'])
          : [], // Get from document, default to empty list
      currentStreak: doc['currentStreak'] ?? 0,
      longestStreak: doc['longestStreak'] ?? 0,
      lastLoginDate: doc['lastLoginDate'] != null
          ? DateTime.tryParse(doc['lastLoginDate'])
          : null, // Parse from ISO 8601 string
    );
  }
}
