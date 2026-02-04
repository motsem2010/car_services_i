import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';

class InvoiceDetailView extends StatefulWidget {
  final Map<String, dynamic> invoice;

  const InvoiceDetailView({Key? key, required this.invoice}) : super(key: key);

  @override
  State<InvoiceDetailView> createState() => _InvoiceDetailViewState();
}

class _InvoiceDetailViewState extends State<InvoiceDetailView> {
  List<ServiceRecord> serviceRecords = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadInvoiceDetails();
  }

  Future<void> loadInvoiceDetails() async {
    try {
      final records = await SqliteHelper.getServiceRecordsByInvoiceId(
        widget.invoice['ID'],
      );
      setState(() {
        serviceRecords = records;
        isLoading = false;
      });
    } catch (e) {
      print('Error loading invoice details: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Invoice Details'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.print),
            onPressed: () {
              // TODO: Implement print functionality
              Get.snackbar('Print', 'Print functionality coming soon');
            },
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Invoice Header
                  _buildInvoiceHeader(),
                  SizedBox(height: 40),

                  // Service Records Table
                  _buildServiceRecordsTable(),
                  SizedBox(height: 40),

                  // Invoice Summary
                  _buildInvoiceSummary(),
                ],
              ),
            ),
    );
  }

  Widget _buildInvoiceHeader() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'INVOICE',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      widget.invoice['Invoice_Number'] ?? '',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Date',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    Text(
                      widget.invoice['Date'] ?? '',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 24),
            Divider(),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'Tax Number',
                    widget.invoice['Tax_Number'] ?? 'N/A',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'Vehicle ID',
                    widget.invoice['Vehicle_ID']?.toString() ?? '',
                  ),
                ),
              ],
            ),
            if (widget.invoice['Notes'] != null &&
                widget.invoice['Notes']!.toString().isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 16),
                child: _buildInfoItem('Notes', widget.invoice['Notes']),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildServiceRecordsTable() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Services',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            // Table Header
            Container(
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(flex: 1, child: _buildTableHeaderCell('No.')),
                  Expanded(
                    flex: 3,
                    child: _buildTableHeaderCell('Service Type'),
                  ),
                  Expanded(flex: 2, child: _buildTableHeaderCell('Date')),
                  Expanded(flex: 2, child: _buildTableHeaderCell('Cost')),
                  Expanded(flex: 2, child: _buildTableHeaderCell('Paid')),
                  Expanded(flex: 2, child: _buildTableHeaderCell('Debt')),
                ],
              ),
            ),
            SizedBox(height: 8),
            // Table Rows
            if (serviceRecords.isEmpty)
              Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'No service records found',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...serviceRecords.asMap().entries.map((entry) {
                int index = entry.key;
                ServiceRecord record = entry.value;
                return _buildServiceRow(index + 1, record);
              }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeaderCell(String text) {
    return Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: Colors.grey[700],
      ),
    );
  }

  Widget _buildServiceRow(int index, ServiceRecord record) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: Text(
              index.toString(),
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.type ?? 'Service',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                if (record.service_name_en != null)
                  Text(
                    record.service_name_en!,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
          ),
          Expanded(flex: 2, child: Text(record.date ?? '')),
          Expanded(
            flex: 2,
            child: Text(
              '${record.cost ?? '0'} JD',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${record.paid ?? '0'} JD',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${record.debt ?? '0'} JD',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceSummary() {
    double totalAmount = widget.invoice['Total_Amount']?.toDouble() ?? 0.0;
    double discountAmount =
        widget.invoice['Discount_Amount']?.toDouble() ?? 0.0;
    double finalAmount = totalAmount - discountAmount;

    // Calculate totals from service records
    double totalPaid = 0.0;
    double totalDebt = 0.0;
    for (var record in serviceRecords) {
      totalPaid += double.tryParse(record.paid ?? '0') ?? 0.0;
      totalDebt += double.tryParse(record.debt ?? '0') ?? 0.0;
    }

    return Card(
      elevation: 2,
      color: Colors.blue.shade50,
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            _buildSummaryRow('Subtotal', totalAmount),
            if (discountAmount > 0) ...[
              SizedBox(height: 12),
              _buildSummaryRow('Discount', discountAmount, isDiscount: true),
            ],
            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 12),
            _buildSummaryRow('Total', finalAmount, isTotal: true),
            SizedBox(height: 8),
            _buildSummaryRow('Paid', totalPaid, color: Colors.green),
            SizedBox(height: 8),
            _buildSummaryRow('Debt', totalDebt, color: Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount, {
    bool isTotal = false,
    bool isDiscount = false,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 20 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: color ?? (isTotal ? Colors.blue : Colors.black87),
          ),
        ),
        Text(
          '${isDiscount ? '-' : ''}${amount.toStringAsFixed(2)} JD',
          style: TextStyle(
            fontSize: isTotal ? 24 : 16,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: color ?? (isTotal ? Colors.blue : Colors.black87),
          ),
        ),
      ],
    );
  }
}
