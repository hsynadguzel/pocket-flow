import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../database/database_service.dart';

class PdfGenerator {
  static Future<void> generateAndShareReport(DatabaseService dbService) async {
    final pdf = pw.Document();
    
    // Download Roboto fonts dynamically to support Turkish characters perfectly
    final font = await PdfGoogleFonts.robotoRegular();
    final boldFont = await PdfGoogleFonts.robotoBold();
    
    final transactions = dbService.transactions;
    final totalIncome = dbService.totalIncome;
    final totalExpense = dbService.totalExpense;
    final totalBalance = dbService.totalBalance;
    
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: dbService.currencySymbol);
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');
    
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(
          base: font,
          bold: boldFont,
        ),
        build: (pw.Context context) {
          return [
            // Header Banner
            pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 20),
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.indigo, width: 2),
                ),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'POCKET FLOW',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.indigo,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Kişisel Finans ve Harcama Raporu',
                        style: const pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Tarih: ${DateFormat('dd.MM.yyyy').format(DateTime.now())}',
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                      ),
                      pw.Text(
                        'Saat: ${DateFormat('HH:mm').format(DateTime.now())}',
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),

            // Stat Cards
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard('Toplam Gelir', currencyFormat.format(totalIncome), PdfColors.green),
                _buildStatCard('Toplam Gider', currencyFormat.format(totalExpense), PdfColors.red),
                _buildStatCard('Net Bakiye', currencyFormat.format(totalBalance), totalBalance >= 0 ? PdfColors.indigo800 : PdfColors.red800),
              ],
            ),
            pw.SizedBox(height: 28),

            // Title for transaction list
            pw.Text(
              'İşlem Geçmişi',
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.indigo900,
              ),
            ),
            pw.SizedBox(height: 10),

            // Transactions Table
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: {
                0: const pw.FlexColumnWidth(3), // Date
                1: const pw.FlexColumnWidth(4), // Title
                2: const pw.FlexColumnWidth(3), // Category
                3: const pw.FlexColumnWidth(2), // Type
                4: const pw.FlexColumnWidth(3), // Amount
              },
              children: [
                // Header Row
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.indigo700),
                  children: [
                    _buildHeaderCell('Tarih'),
                    _buildHeaderCell('Başlık'),
                    _buildHeaderCell('Kategori'),
                    _buildHeaderCell('Tür'),
                    _buildHeaderCell('Tutar', align: pw.Alignment.centerRight),
                  ],
                ),
                // Data Rows
                ...transactions.map((tx) {
                  return pw.TableRow(
                    children: [
                      _buildCell(dateFormat.format(tx.date)),
                      _buildCell(tx.title),
                      _buildCell(tx.category),
                      _buildCell(tx.isIncome ? 'Gelir' : 'Gider'),
                      _buildCell(
                        '${tx.isIncome ? '+' : '-'}${currencyFormat.format(tx.amount)}',
                        align: pw.Alignment.centerRight,
                        color: tx.isIncome ? PdfColors.green800 : PdfColors.red800,
                        bold: true,
                      ),
                    ],
                  );
                }),
              ],
            ),
          ];
        },
      ),
    );

    // Share/Save dialog triggers natively
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'pocket-flow-finans-raporu.pdf',
    );
  }

  static pw.Widget _buildStatCard(String label, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        margin: const pw.EdgeInsets.symmetric(horizontal: 4),
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: PdfColors.grey100,
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
          border: pw.Border.all(color: PdfColors.grey200, width: 1),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static pw.Widget _buildHeaderCell(String text, {pw.Alignment align = pw.Alignment.centerLeft}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Container(
        alignment: align,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontWeight: pw.FontWeight.bold,
            fontSize: 10,
          ),
        ),
      ),
    );
  }

  static pw.Widget _buildCell(
    String text, {
    pw.Alignment align = pw.Alignment.centerLeft,
    PdfColor color = PdfColors.black,
    bool bold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Container(
        alignment: align,
        child: pw.Text(
          text,
          style: pw.TextStyle(
            color: color,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            fontSize: 9,
          ),
        ),
      ),
    );
  }
}
