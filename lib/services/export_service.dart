import 'dart:io';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/transaction.dart';
import '../constants/app_constants.dart';

class ExportService {
  
  Future<void> exportToCSV(List<AppTransaction> transactions) async {
    List<List<dynamic>> rows = [];
    rows.add(['Date', 'Time', 'Type', 'Category', 'Amount', 'Notes']); // Header

    for (var t in transactions) {
      final category = AppConstants.allCategories.firstWhere((c) => c.id == t.categoryId, orElse: () => AppConstants.expenseCategories[0]);
      rows.add([
        DateFormat('yyyy-MM-dd').format(t.date),
        DateFormat('HH:mm:ss').format(t.date),
        t.type.toString().split('.').last,
        category.name,
        t.amount.toStringAsFixed(2),
        t.notes,
      ]);
    }

    String csvData = const ListToCsvConverter().convert(rows);
    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/expenses_report.csv';
    final file = File(path);
    await file.writeAsString(csvData);

    await Share.shareXFiles([XFile(path)], text: 'Here is my expense report (CSV).');
  }

  Future<void> exportToPDF(List<AppTransaction> transactions, String currencySymbol, String currencyCode) async {
    final pdf = pw.Document();
    
    // Sort by date descending
    transactions.sort((a, b) => b.date.compareTo(a.date));

    // Calculate totals
    double totalIncome = 0;
    double totalExpense = 0;
    for (var t in transactions) {
      if (t.type == TransactionType.income) totalIncome += t.amount;
      else totalExpense += t.amount;
    }

    // Use Currency Code (e.g. INR, USD) instead of Symbol for PDF compatibility
    final currencyDisplay = currencyCode; 

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                   pw.Text('Expense Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                   pw.Text('Generated: ${DateFormat('yyyy-MM-dd').format(DateTime.now())}', style: const pw.TextStyle(fontSize: 12)),
                ],
              )
            ),
            pw.SizedBox(height: 20),
            
            // Summary Box
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(border: pw.Border.all()),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                   pw.Column(children: [pw.Text('Total Income'), pw.Text('$currencyDisplay ${totalIncome.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.green, fontWeight: pw.FontWeight.bold))]),
                   pw.Column(children: [pw.Text('Total Expense'), pw.Text('$currencyDisplay ${totalExpense.toStringAsFixed(2)}', style: pw.TextStyle(color: PdfColors.red, fontWeight: pw.FontWeight.bold))]),
                   pw.Column(children: [pw.Text('Balance'), pw.Text('$currencyDisplay ${(totalIncome - totalExpense).toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))]),
                ]
              )
            ),
            pw.SizedBox(height: 20),

            // Transactions Table
            pw.Table.fromTextArray(
              context: context,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
              headers: ['Date', 'Category', 'Note', 'Amount'],
              data: transactions.map((t) {
                final category = AppConstants.allCategories.firstWhere((c) => c.id == t.categoryId, orElse: () => AppConstants.expenseCategories[0]);
                final isIncome = t.type == TransactionType.income;
                return [
                  DateFormat('yyyy-MM-dd HH:mm').format(t.date),
                  category.name,
                  t.notes,
                  '${isIncome ? "+" : "-"}$currencyDisplay ${t.amount.toStringAsFixed(2)}',
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/expenses_report.pdf';
    final file = File(path);
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles([XFile(path)], text: 'Here is my expense report (PDF).');
  }
}
