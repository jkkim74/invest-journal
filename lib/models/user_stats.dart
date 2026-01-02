class UserStats {
  final int currentStreak;
  final int longestStreak;
  final int level;
  final String levelTitle;
  final int totalTrades;
  final int principleFollowedCount;
  final int principleViolatedCount;
  final double principleAdherenceRate;
  final double totalProfitLoss;
  final double totalReturn;
  final DateTime lastTradeDate;

  UserStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.level,
    required this.levelTitle,
    required this.totalTrades,
    required this.principleFollowedCount,
    required this.principleViolatedCount,
    required this.principleAdherenceRate,
    required this.totalProfitLoss,
    required this.totalReturn,
    required this.lastTradeDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'level': level,
      'levelTitle': levelTitle,
      'totalTrades': totalTrades,
      'principleFollowedCount': principleFollowedCount,
      'principleViolatedCount': principleViolatedCount,
      'principleAdherenceRate': principleAdherenceRate,
      'totalProfitLoss': totalProfitLoss,
      'totalReturn': totalReturn,
      'lastTradeDate': lastTradeDate.millisecondsSinceEpoch,
    };
  }

  factory UserStats.fromMap(Map<String, dynamic> map) {
    return UserStats(
      currentStreak: map['currentStreak'] as int,
      longestStreak: map['longestStreak'] as int,
      level: map['level'] as int,
      levelTitle: map['levelTitle'] as String,
      totalTrades: map['totalTrades'] as int,
      principleFollowedCount: map['principleFollowedCount'] as int,
      principleViolatedCount: map['principleViolatedCount'] as int,
      principleAdherenceRate: (map['principleAdherenceRate'] as num).toDouble(),
      totalProfitLoss: (map['totalProfitLoss'] as num).toDouble(),
      totalReturn: (map['totalReturn'] as num).toDouble(),
      lastTradeDate: DateTime.fromMillisecondsSinceEpoch(map['lastTradeDate'] as int),
    );
  }

  factory UserStats.initial() {
    return UserStats(
      currentStreak: 0,
      longestStreak: 0,
      level: 1,
      levelTitle: '초보 투자자',
      totalTrades: 0,
      principleFollowedCount: 0,
      principleViolatedCount: 0,
      principleAdherenceRate: 0.0,
      totalProfitLoss: 0.0,
      totalReturn: 0.0,
      lastTradeDate: DateTime.now(),
    );
  }

  UserStats copyWith({
    int? currentStreak,
    int? longestStreak,
    int? level,
    String? levelTitle,
    int? totalTrades,
    int? principleFollowedCount,
    int? principleViolatedCount,
    double? principleAdherenceRate,
    double? totalProfitLoss,
    double? totalReturn,
    DateTime? lastTradeDate,
  }) {
    return UserStats(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      level: level ?? this.level,
      levelTitle: levelTitle ?? this.levelTitle,
      totalTrades: totalTrades ?? this.totalTrades,
      principleFollowedCount: principleFollowedCount ?? this.principleFollowedCount,
      principleViolatedCount: principleViolatedCount ?? this.principleViolatedCount,
      principleAdherenceRate: principleAdherenceRate ?? this.principleAdherenceRate,
      totalProfitLoss: totalProfitLoss ?? this.totalProfitLoss,
      totalReturn: totalReturn ?? this.totalReturn,
      lastTradeDate: lastTradeDate ?? this.lastTradeDate,
    );
  }

  String getLevelTitle() {
    if (level >= 10) return '마스터 투자자';
    if (level >= 7) return '원칙 투자자';
    if (level >= 4) return '성장하는 투자자';
    if (level >= 2) return '배우는 투자자';
    return '초보 투자자';
  }
}
