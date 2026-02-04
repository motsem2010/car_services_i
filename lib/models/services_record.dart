class ServiceRecord {
  int? id; // Added for Database Primary Key
  String? date;
  String? type;
  String? cost;
  String? paid;
  String? debt;
  List<String>? tags;
  int? service_id;
  int? vehicle_id;
  int? user_id;
  String? service_name_en;
  String? service_name_ar;
  String? owner_name;
  int? subservices_id;
  String? subservices_name_en;
  String? subservices_name_ar;
  int? invoiceId; // Link to parent invoice

  ServiceRecord({
    this.id,
    this.date,
    this.type,
    this.cost,
    this.paid,
    this.debt,
    this.tags,
    this.service_id,
    this.vehicle_id,
    this.user_id,
    this.service_name_en,
    this.service_name_ar,
    this.owner_name,
    this.subservices_id,
    this.subservices_name_en,
    this.subservices_name_ar,
    this.invoiceId,
  });

  ServiceRecord.fromJson(Map<String, dynamic> json) {
    id = json['ID'];
    date = json['Date'];
    type = json['Type'];
    cost = json['Cost'];
    paid = json['Paid'];
    debt = json['Debt'];
    // Handle tags if stored as JSON string or handle simple assignment if list
    // For now assuming simple string list or skipping if complex
    // tags = json['Tags'];
    service_id = json['Service_ID'];
    vehicle_id = json['Vehicle_ID'];
    user_id = json['User_ID'];
    service_name_en = json['Service_Name_En'];
    service_name_ar = json['Service_Name_Ar'];
    owner_name = json['Owner_Name'];
    subservices_id = json['Subservices_ID'];
    subservices_name_en = json['Subservices_Name_En'];
    subservices_name_ar = json['Subservices_Name_Ar'];
    invoiceId = json['Invoice_ID'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (id != null) data['ID'] = id;
    data['Date'] = date;
    data['Type'] = type;
    data['Cost'] = cost;
    data['Paid'] = paid;
    data['Debt'] = debt;
    // data['Tags'] = tags; // Need to serialize tags if used
    data['Service_ID'] = service_id;
    data['Vehicle_ID'] = vehicle_id;
    data['User_ID'] = user_id;
    data['Service_Name_En'] = service_name_en;
    data['Service_Name_Ar'] = service_name_ar;
    data['Owner_Name'] = owner_name;
    data['Subservices_ID'] = subservices_id;
    data['Subservices_Name_En'] = subservices_name_en;
    data['Subservices_Name_Ar'] = subservices_name_ar;
    data['Invoice_ID'] = invoiceId;
    return data;
  }
}
