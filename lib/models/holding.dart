class Holding {
  final String id;
  final String stockCode;
  final String stockName;
  final double avgPrice;
  final int quantity;
  final double currentPrice;
  final double unrealizedProfit;
  final DateTime buyDate;
  final DateTime lastUpdated;

  Holding({
    required this.id,
    required this.stockCode,
    required this.stockName,
    required this.avgPrice,
    required this.quantity,
    required this.currentPrice,
    required this.unrealizedProfit,
    required this.buyDate,
    required this.lastUpdated,
  });

  double get totalValue => currentPrice * quantity;
  double get totalCost => avgPrice * quantity;
  double get profitPercentage => ((currentPrice - avgPrice) / avgPrice) * 100;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'stockCode': stockCode,
      'stockName': stockName,
      'avgPrice': avgPrice,
      'quantity': quantity,
      'currentPrice': currentPrice,
      'unrealizedProfit': unrealizedProfit,
      'buyDate': buyDate.millisecondsSinceEpoch,
      'lastUpdated': lastUpdated.millisecondsSinceEpoch,
    };
  }

  factory Holding.fromMap(Map<String, dynamic> map) {
    return Holding(
      id: map['id'] as String,
      stockCode: map['stockCode'] as String,
      stockName: map['stockName'] as String,
      avgPrice: (map['avgPrice'] as num).toDouble(),
      quantity: map['quantity'] as int,
      currentPrice: (map['currentPrice'] as num).toDouble(),
      unrealizedProfit: (map['unrealizedProfit'] as num).toDouble(),
      buyDate: DateTime.fromMillisecondsSinceEpoch(map['buyDate'] as int),
      lastUpdated: DateTime.fromMillisecondsSinceEpoch(map['lastUpdated'] as int),
    );
  }

  Holding copyWith({
    String? id,
    String? stockCode,
    String? stockName,
    double? avgPrice,
    int? quantity,
    double? currentPrice,
    double? unrealizedProfit,
    DateTime? buyDate,
    DateTime? lastUpdated,
  }) {
    return Holding(
      id: id ?? this.id,
      stockCode: stockCode ?? this.stockCode,
      stockName: stockName ?? this.stockName,
      avgPrice: avgPrice ?? this.avgPrice,
      quantity: quantity ?? this.quantity,
      currentPrice: currentPrice ?? this.currentPrice,
      unrealizedProfit: unrealizedProfit ?? this.unrealizedProfit,
      buyDate: buyDate ?? this.buyDate,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
