class InvestmentPrinciple {
  final String id;
  final String category; // 'philosophy', 'buy', 'sell', 'risk'
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  InvestmentPrinciple({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'title': title,
      'description': description,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory InvestmentPrinciple.fromMap(Map<String, dynamic> map) {
    return InvestmentPrinciple(
      id: map['id'] as String,
      category: map['category'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }

  InvestmentPrinciple copyWith({
    String? id,
    String? category,
    String? title,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InvestmentPrinciple(
      id: id ?? this.id,
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
