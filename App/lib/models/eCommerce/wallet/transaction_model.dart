class TransactionModel {
  final int id;
  final String transactionId;
  final double amount;
  final String type;
  final String purpose;
  final String? note;
  final String createdAt;

  TransactionModel({
    required this.id,
    required this.transactionId,
    required this.amount,
    required this.type,
    required this.purpose,
    this.note,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      transactionId: json['transaction_id'],
      amount: (json['amount'] as num).toDouble(),
      type: json['type'],
      purpose: json['purpose'],
      note: json['note'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'amount': amount,
      'type': type,
      'purpose': purpose,
      'note': note,
      'created_at': createdAt,
    };
  }
}
