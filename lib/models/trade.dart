class Trade {
  final String id;
  final String type; // 'buy' or 'sell'
  final String stockCode;
  final String stockName;
  final double price;
  final int quantity;
  final double totalAmount;
  final DateTime date;
  final String reason;
  final String emotionState; // 'calm', 'excited', 'worried', 'greedy'
  final bool principleFollowed;
  final String notes;
  final DateTime createdAt;

  Trade({
    required this.id,
    required this.type,
    required this.stockCode,
    required this.stockName,
    required this.price,
    required this.quantity,
    required this.totalAmount,
    required this.date,
    required this.reason,
    required this.emotionState,
    required this.principleFollowed,
    required this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'stockCode': stockCode,
      'stockName': stockName,
      'price': price,
      'quantity': quantity,
      'totalAmount': totalAmount,
      'date': date.millisecondsSinceEpoch,
      'reason': reason,
      'emotionState': emotionState,
      'principleFollowed': principleFollowed,
      'notes': notes,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Trade.fromMap(Map<String, dynamic> map) {
    return Trade(
      id: map['id'] as String,
      type: map['type'] as String,
      stockCode: map['stockCode'] as String,
      stockName: map['stockName'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      totalAmount: (map['totalAmount'] as num).toDouble(),
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      reason: map['reason'] as String,
      emotionState: map['emotionState'] as String,
      principleFollowed: map['principleFollowed'] as bool,
      notes: map['notes'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  Trade copyWith({
    String? id,
    String? type,
    String? stockCode,
    String? stockName,
    double? price,
    int? quantity,
    double? totalAmount,
    DateTime? date,
    String? reason,
    String? emotionState,
    bool? principleFollowed,
    String? notes,
    DateTime? createdAt,
  }) {
    return Trade(
      id: id ?? this.id,
      type: type ?? this.type,
      stockCode: stockCode ?? this.stockCode,
      stockName: stockName ?? this.stockName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      totalAmount: totalAmount ?? this.totalAmount,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      emotionState: emotionState ?? this.emotionState,
      principleFollowed: principleFollowed ?? this.principleFollowed,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
