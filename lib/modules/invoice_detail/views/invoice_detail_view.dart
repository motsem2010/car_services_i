import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_services_i/models/services_record.dart';
import 'package:car_services_i/services_utils/sqlite_helper.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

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

  // Extract date from datetime string
  String getDate() {
    final dateStr = widget.invoice['Date'] ?? '';
    if (dateStr.isEmpty) return '';
    try {
      final dateTime = DateTime.parse(dateStr);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateStr.split(' ')[0];
    }
  }

  // Extract time from datetime string
  String getTime() {
    final dateStr = widget.invoice['Date'] ?? '';
    if (dateStr.isEmpty) return '';
    try {
      final dateTime = DateTime.parse(dateStr);
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      final parts = dateStr.split(' ');
      return parts.length > 1 ? parts[1].substring(0, 5) : '';
    }
  }

  Future<void> _generatePdf() async {
    try {
      final pdf = pw.Document();

      // Calculate totals
      double totalAmount = widget.invoice['Total_Amount']?.toDouble() ?? 0.0;
      double discountAmount =
          widget.invoice['Discount_Amount']?.toDouble() ?? 0.0;
      double finalAmount = totalAmount - discountAmount;
      double totalPaid = 0.0;
      double totalDebt = 0.0;
      for (var record in serviceRecords) {
        totalPaid += double.tryParse(record.paid ?? '0') ?? 0.0;
        totalDebt += double.tryParse(record.debt ?? '0') ?? 0.0;
      }
      final ttf = await fontFromAssetBundle('assets/digital/janna.ttf');
      final image = await imageFromAssetBundle('assets/images/bg.png');

      pdf.addPage(
        pw.Page(
          textDirection: pw.TextDirection.rtl,
          pageFormat: PdfPageFormat.a4,
          theme: ttf != null ? pw.ThemeData.withFont(base: ttf) : null,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'invoice'.tr,
                      style: pw.TextStyle(
                        fontSize: 32,
                        fontWeight: pw.FontWeight.bold,
                        font: ttf,
                      ),
                    ),
                    pw.Image(image, width: 70, height: 70),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('invoiceDate'.tr + ': ' + getDate()),
                        pw.Text('invoiceTime'.tr + ': ' + getTime()),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  widget.invoice['Invoice_Number'] ?? '',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Divider(),
                pw.SizedBox(height: 20),

                // Invoice Details
                pw.Text(
                  'taxNumber'.tr +
                      ': ' +
                      (widget.invoice['Tax_Number'] ?? 'N/A'),
                ),
                pw.Text(
                  'vehicleId'.tr +
                      ': ' +
                      (widget.invoice['Vehicle_ID']?.toString() ?? ''),
                ),
                pw.SizedBox(height: 20),

                // Services Table
                pw.Text(
                  'invoiceServices'.tr,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    font: ttf,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    // Header row
                    pw.TableRow(
                      decoration: pw.BoxDecoration(color: PdfColors.grey300),
                      children: [
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'invoiceNo'.tr,
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              font: ttf,
                            ),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'serviceType'.tr,
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              font: ttf,
                            ),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'invoiceCost'.tr,
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              font: ttf,
                            ),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'invoicePaid'.tr,
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              font: ttf,
                            ),
                          ),
                        ),
                        pw.Padding(
                          padding: pw.EdgeInsets.all(8),
                          child: pw.Text(
                            'invoiceDebt'.tr,
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              font: ttf,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Data rows
                    ...serviceRecords.asMap().entries.map((entry) {
                      int index = entry.key;
                      ServiceRecord record = entry.value;
                      return pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text((index + 1).toString()),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text(record.type ?? ''),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text(
                              (record.cost ?? '0') + ' ' + 'invoiceJD'.tr,
                            ),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text(
                              (record.paid ?? '0') + ' ' + 'invoiceJD'.tr,
                            ),
                          ),
                          pw.Padding(
                            padding: pw.EdgeInsets.all(8),
                            child: pw.Text(
                              (record.debt ?? '0') + ' ' + 'invoiceJD'.tr,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ],
                ),
                pw.SizedBox(height: 20),

                // Summary
                pw.Container(
                  padding: pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(border: pw.Border.all()),
                  child: pw.Column(
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            'subtotal'.tr,
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 18,
                              font: ttf,
                            ),
                          ),
                          pw.Text(
                            '${totalAmount.toStringAsFixed(2)} ' +
                                'invoiceJD'.tr,
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 18,
                              font: ttf,
                            ),
                          ),
                        ],
                      ),
                      if (discountAmount > 0) ...[
                        pw.SizedBox(height: 8),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('invoiceDiscount'.tr),
                            pw.Text(
                              '${discountAmount.toStringAsFixed(2)} ' +
                                  'invoiceJD'.tr,
                            ),
                          ],
                        ),
                      ],
                      pw.Divider(),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            'invoiceTotal'.tr,
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 14,
                              font: ttf,
                            ),
                          ),
                          pw.Text(
                            '${finalAmount.toStringAsFixed(2)} ' +
                                'invoiceJD'.tr,
                            style: pw.TextStyle(
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 14,
                              font: ttf,
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 8),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('invoicePaid'.tr),
                          pw.Text(
                            '${totalPaid.toStringAsFixed(2)} ' + 'invoiceJD'.tr,
                          ),
                        ],
                      ),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('invoiceDebt'.tr),
                          pw.Text(
                            '${totalDebt.toStringAsFixed(2)} ' + 'invoiceJD'.tr,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );

      // Save PDF
      // final output = await getApplicationDocumentsDirectory();
      final fileName = "invoice_${widget.invoice['Invoice_Number']}.pdf";
      // await file.writeAsBytes(await pdf.save());
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Debts PDF',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      debugPrint(outputPath);

      //   String? outputPath = await FilePicker.platform.saveFile(
      //   dialogTitle: 'Save Debts PDF',
      //   fileName: 'debts_summary.pdf',
      //   type: FileType.custom,
      //   allowedExtensions: ['pdf'],
      // );
      if (outputPath != null) {
        if (!outputPath.toLowerCase().endsWith('.pdf')) outputPath += '.pdf';
        final file = File(outputPath);
        // await file.writeAsBytes(await pdf.save());
        await Printing.sharePdf(
          bytes: await pdf.save(),
          filename: fileName,
          //file.absolute.path,
        );
        Get.snackbar(
          'Success',
          'PDF saved to: $outputPath',
          duration: const Duration(seconds: 5),
        );
      }

      // Open print dialog
      // await Printing.layoutPdf(
      //   onLayout: (PdfPageFormat format) async => pdf.save(),
      // );
    } catch (e) {
      debugPrint('$e');
      Get.snackbar('error'.tr, 'Failed to generate PDF: $e');
      print('PDF Generation Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('invoiceDetails'.tr),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf),
            onPressed: _generatePdf,
            tooltip: 'savePdf'.tr,
          ),
          IconButton(
            icon: Icon(Icons.print),
            onPressed: _generatePdf,
            tooltip: 'printInvoice'.tr,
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

                  // Service Records Table with Borders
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
                      'invoice'.tr,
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
                    Row(
                      children: [
                        Text(
                          'invoiceDate'.tr + ': ',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        Text(
                          getDate(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          'invoiceTime'.tr + ': ',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        Text(
                          getTime(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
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
                    'taxNumber'.tr,
                    widget.invoice['Tax_Number'] ?? 'N/A',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'vehicleId'.tr,
                    widget.invoice['Vehicle_ID']?.toString() ?? '',
                  ),
                ),
              ],
            ),
            if (widget.invoice['Notes'] != null &&
                widget.invoice['Notes']!.toString().isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 16),
                child: _buildInfoItem('Notes'.tr, widget.invoice['Notes']),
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
              'invoiceServices'.tr,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            // Table with Borders
            Table(
              border: TableBorder.all(
                color: Colors.grey.shade300,
                width: 1,
                borderRadius: BorderRadius.circular(4),
              ),
              columnWidths: {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(3),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(2),
                4: FlexColumnWidth(2),
                5: FlexColumnWidth(2),
              },
              children: [
                // Header Row
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey[100]),
                  children: [
                    _buildTableHeaderCell('invoiceNo'.tr),
                    _buildTableHeaderCell('serviceType'.tr),
                    _buildTableHeaderCell('invoiceDate'.tr),
                    _buildTableHeaderCell('invoiceCost'.tr),
                    _buildTableHeaderCell('invoicePaid'.tr),
                    _buildTableHeaderCell('invoiceDebt'.tr),
                  ],
                ),
                // Data Rows
                if (serviceRecords.isEmpty)
                  TableRow(
                    children: List.generate(
                      6,
                      (_) => Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            'noServiceRecords'.tr,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  ...serviceRecords.asMap().entries.map((entry) {
                    int index = entry.key;
                    ServiceRecord record = entry.value;
                    return TableRow(
                      decoration: BoxDecoration(
                        color: index % 2 == 0 ? Colors.white : Colors.grey[50],
                      ),
                      children: [
                        _buildTableDataCell((index + 1).toString()),
                        _buildTableDataCell(
                          record.type ?? 'Service',
                          subtitle: record.service_name_en,
                        ),
                        _buildTableDataCell(record.date ?? ''),
                        _buildTableDataCell(
                          '${record.cost ?? '0'} ${'invoiceJD'.tr}',
                          fontWeight: FontWeight.w500,
                        ),
                        _buildTableDataCell(
                          '${record.paid ?? '0'} ${'invoiceJD'.tr}',
                          textColor: Colors.green,
                          fontWeight: FontWeight.w500,
                        ),
                        _buildTableDataCell(
                          '${record.debt ?? '0'} ${'invoiceJD'.tr}',
                          textColor: Colors.orange,
                          fontWeight: FontWeight.w500,
                        ),
                      ],
                    );
                  }).toList(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeaderCell(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
          color: Colors.grey[700],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildTableDataCell(
    String text, {
    String? subtitle,
    Color? textColor,
    FontWeight? fontWeight,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: textColor,
              fontWeight: fontWeight,
            ),
          ),
          if (subtitle != null && subtitle.isNotEmpty)
            Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey)),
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
            _buildSummaryRow('subtotal'.tr, totalAmount),
            if (discountAmount > 0) ...[
              SizedBox(height: 12),
              _buildSummaryRow(
                'invoiceDiscount'.tr,
                discountAmount,
                isDiscount: true,
              ),
            ],
            SizedBox(height: 12),
            Divider(),
            SizedBox(height: 12),
            _buildSummaryRow('invoiceTotal'.tr, finalAmount, isTotal: true),
            SizedBox(height: 8),
            _buildSummaryRow('invoicePaid'.tr, totalPaid, color: Colors.green),
            SizedBox(height: 8),
            _buildSummaryRow('invoiceDebt'.tr, totalDebt, color: Colors.orange),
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
          '${isDiscount ? '-' : ''}${amount.toStringAsFixed(2)} ${'invoiceJD'.tr}',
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
