import '../entities/entities.dart';

class MyUser {
  final String userId;
  final String email;
  final String name;
  final bool hasActiveCart;
  final List<String> bookmarkedBookIds;
  final List<BookmarkedImpressionEntity> bookmarkedImpressions;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastLoginDate;
  // Runtime-only flag (from Firebase custom claims). Not persisted to Firestore.
  final bool isAdmin;

  MyUser({
    required this.userId,
    required this.email,
    required this.name,
    required this.hasActiveCart,
    this.lastLoginDate, // Nullable, directly assigned
    List<String>? bookmarkedBookIds,
    List<BookmarkedImpressionEntity>? bookmarkedImpressions,
    int? currentStreak,
    int? longestStreak,
    bool? isAdmin,
  })  : bookmarkedBookIds = bookmarkedBookIds ?? const [],
        bookmarkedImpressions = bookmarkedImpressions ?? const [],
        currentStreak = currentStreak ?? 0,
        longestStreak = longestStreak ?? 0,
        isAdmin = isAdmin ?? false;

  static final MyUser empty = MyUser(
    userId: '',
    email: '',
    name: '',
    hasActiveCart: false,
    bookmarkedBookIds: const [],
    bookmarkedImpressions: const [],
    currentStreak: 0,
    longestStreak: 0,
    lastLoginDate: null,
    isAdmin: false,
  );

  MyUserEntity toEntity() {
    return MyUserEntity(
      userId: userId,
      email: email,
      name: name,
      hasActiveCart: hasActiveCart,
      bookmarkedBookIds: bookmarkedBookIds,
      bookmarkedImpressions:
          bookmarkedImpressions.map((e) => e.toDocument()).toList(),
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastLoginDate: lastLoginDate,
    );
  }

  static MyUser fromEntity(MyUserEntity entity) {
    return MyUser(
      userId: entity.userId,
      email: entity.email,
      name: entity.name,
      hasActiveCart: entity.hasActiveCart,
      bookmarkedBookIds: entity.bookmarkedBookIds,
      bookmarkedImpressions: (entity.bookmarkedImpressions ?? [])
          .map((e) => BookmarkedImpressionEntity.fromDocument(e))
          .toList(),
      currentStreak: entity.currentStreak,
      longestStreak: entity.longestStreak,
      lastLoginDate: entity.lastLoginDate,
      // isAdmin is runtime-only; set in AuthenticationBloc from claims
    );
  }

  MyUser copyWith({
    String? userId,
    String? email,
    String? name,
    bool? hasActiveCart,
    List<String>? bookmarkedBookIds,
    List<BookmarkedImpressionEntity>? bookmarkedImpressions,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastLoginDate,
    bool? isAdmin,
  }) {
    return MyUser(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      name: name ?? this.name,
      hasActiveCart: hasActiveCart ?? this.hasActiveCart,
      bookmarkedBookIds: bookmarkedBookIds ?? this.bookmarkedBookIds,
      bookmarkedImpressions:
          bookmarkedImpressions ?? this.bookmarkedImpressions,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastLoginDate: lastLoginDate ?? this.lastLoginDate,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }

  @override
  String toString() {
    return 'MyUser: $userId, $email, $name, $hasActiveCart, Bookmarks: ${bookmarkedBookIds.join(', ')}, Impression Bookmarks: ${bookmarkedImpressions.length}, Current Streak: $currentStreak, Longest Streak: $longestStreak, Last Login: $lastLoginDate, isAdmin: $isAdmin';
  }
}
