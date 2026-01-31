class ExpensesExtendedModel {
  int? id;
  String? expenseType;
  double? amount;
  DateTime? date;
  String? notes;
  Map<String, dynamic>? rawData;

  ExpensesExtendedModel({
    this.id,
    this.expenseType,
    this.amount,
    this.date,
    this.notes,
    this.rawData,
  });

  ExpensesExtendedModel.fromJson(Map<String, dynamic> json) {
    rawData = json;
    // Attempt to map common fields if they exist, otherwise rely on rawData
    id = int.tryParse(json['ID']?.toString() ?? '');
    expenseType = json['Expense Type']; // Guessing field name
    amount = double.tryParse(json['Amount']?.toString() ?? '');
    date = json['Date'] != null
        ? DateTime.tryParse(json['Date'].toString())
        : null;
    notes = json['Notes'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (rawData != null) {
      data.addAll(rawData!);
    }
    // Update generic fields if set explicitly
    if (id != null) data['ID'] = id;
    if (expenseType != null) data['Expense Type'] = expenseType;
    if (amount != null) data['Amount'] = amount;
    return data;
  }
}
