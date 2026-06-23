class TransactionModel {
  final int? id;
  final String type;
  final double amount; // 總金額 = 單價 × 數量
  final int? categoryId;
  final String date;
  final String? note;
  final int quantity;

  double get unitPrice => amount / quantity;

  const TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    this.categoryId,
    required this.date,
    this.note,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'type': type,
        'amount': amount,
        'category_id': categoryId,
        'date': date,
        'note': note,
        'quantity': quantity,
      };

  factory TransactionModel.fromMap(Map<String, dynamic> map) => TransactionModel(
        id: map['id'] as int?,
        type: map['type'] as String,
        amount: (map['amount'] as num).toDouble(),
        categoryId: map['category_id'] as int?,
        date: map['date'] as String,
        note: map['note'] as String?,
        quantity: (map['quantity'] as int?) ?? 1,
      );

  TransactionModel copyWith({
    int? id,
    String? type,
    double? amount,
    int? categoryId,
    String? date,
    String? note,
    int? quantity,
  }) =>
      TransactionModel(
        id: id ?? this.id,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        categoryId: categoryId ?? this.categoryId,
        date: date ?? this.date,
        note: note ?? this.note,
        quantity: quantity ?? this.quantity,
      );
}
