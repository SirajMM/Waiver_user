import 'dart:io';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../backend/model/my_rides/my_rides_model.dart';

// ── PDF generation ───────────────────────────────────────────
Future<File> _generatePdf(Result item) async {
  final pdf = pw.Document();
  final yellow = PdfColor.fromHex('#D4E157');
  final green = PdfColor.fromHex('#1D9E75');
  final red = PdfColor.fromHex('#E24B4A');
  final gray = PdfColor.fromHex('#6B6B6B');
  final lgray = PdfColor.fromHex('#F5F5F5');
  final divider = PdfColor.fromHex('#E0E0E0');

  final receipt = item;
  final rideId = (item.id ?? '').length > 8 ? item.id!.substring(0, 8) : (item.id ?? '');

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(0),
      build: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Yellow top bar
          pw.Container(
            width: double.infinity,
            height: 12,
            color: yellow,
          ),

          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header row
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Invoice',
                            style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 4),
                        pw.Text('Ride receipt — Waiver', style: pw.TextStyle(fontSize: 10, color: gray)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('Invoice No.', style: pw.TextStyle(fontSize: 9, color: gray)),
                        pw.Text('#$rideId',
                            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 4),
                        pw.Text(receipt.createdAt.toString(),
                            style: pw.TextStyle(fontSize: 9, color: gray)),
                        pw.SizedBox(height: 6),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: pw.BoxDecoration(
                            color: PdfColor.fromHex('#EAF3DE'),
                            borderRadius: pw.BorderRadius.circular(12),
                          ),
                          child: pw.Text('Completed',
                              style: pw.TextStyle(
                                  fontSize: 9, fontWeight: pw.FontWeight.bold, color: green)),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 20),
                pw.Divider(color: divider, thickness: 0.5),
                pw.SizedBox(height: 16),

                // From / To
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('FROM',
                              style: pw.TextStyle(fontSize: 8, color: gray, letterSpacing: 0.8)),
                          pw.SizedBox(height: 6),
                          pw.Text(item.driver ?? 'Driver',
                              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 3),
                          pw.Text('Chauffeur Driver', style: pw.TextStyle(fontSize: 9, color: gray)),
                        ],
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('TO',
                              style: pw.TextStyle(fontSize: 8, color: gray, letterSpacing: 0.8)),
                          pw.SizedBox(height: 6),
                          pw.Text(item.passenger ?? 'Passenger',
                              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 3),
                          pw.Text('Passenger', style: pw.TextStyle(fontSize: 9, color: gray)),
                        ],
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 16),
                pw.Divider(color: divider, thickness: 0.5),
                pw.SizedBox(height: 12),

                // Route
                pw.Text('ROUTE', style: pw.TextStyle(fontSize: 8, color: gray, letterSpacing: 0.8)),
                pw.SizedBox(height: 10),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Column(
                      children: [
                        pw.Container(
                          width: 10,
                          height: 10,
                          decoration: pw.BoxDecoration(
                            shape: pw.BoxShape.circle,
                            border: pw.Border.all(color: green, width: 1.5),
                          ),
                        ),
                        pw.Container(width: 1.5, height: 20, color: divider),
                        pw.Container(
                          width: 10,
                          height: 10,
                          decoration: pw.BoxDecoration(
                            shape: pw.BoxShape.circle,
                            color: red,
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(width: 12),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(item.startLocation ?? '', style: pw.TextStyle(fontSize: 10)),
                          pw.SizedBox(height: 14),
                          pw.Text(item.endLocation ?? '',
                              style: pw.TextStyle(fontSize: 10, color: gray)),
                        ],
                      ),
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: pw.BoxDecoration(
                        color: lgray,
                        borderRadius: pw.BorderRadius.circular(10),
                        border: pw.Border.all(color: divider),
                      ),
                      child: pw.Text(
                        item.rideType == 'ONE' ? 'One way trip' : 'Round trip',
                        style: pw.TextStyle(fontSize: 8, color: gray),
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 16),
                pw.Divider(color: divider, thickness: 0.5),
                pw.SizedBox(height: 12),

                // Invoice table header
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: pw.BoxDecoration(
                    color: lgray,
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('DESCRIPTION',
                          style: pw.TextStyle(fontSize: 9, color: gray, fontWeight: pw.FontWeight.bold)),
                      pw.Text('AMOUNT',
                          style: pw.TextStyle(fontSize: 9, color: gray, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ),
                pw.SizedBox(height: 6),

                // Invoice rows
                _pdfRow('Trip fare', 'Rs. ${receipt.fare}', divider),
                if ((double.tryParse(receipt.referralDiscount ?? '0') ?? 0) > 0)
                  _pdfDiscountRow(
                      'Referral discount', '- Rs. ${receipt.referralDiscount}', green, divider),
                _pdfRow('Promo', 'Rs. 0.0', divider),
                _pdfRow('Tax', 'Rs. 0.0', divider),
                // if ((double.tryParse(receipt.tip) ?? 0) > 0)
                //   _pdfRow('Tip', 'Rs. ${receipt.tip}', divider),
                // if ((double.tryParse(receipt.walletAmount) ?? 0) > 0)
                //   _pdfDiscountRow(
                //       'Wallet', '- Rs. ${receipt.walletAmount}',
                //       green, divider),

                pw.SizedBox(height: 8),

                // Grand total
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: pw.BoxDecoration(
                    color: yellow,
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Grand Total',
                          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.Text('Rs. ${receipt.total}',
                          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                ),

                pw.SizedBox(height: 20),
                pw.Divider(color: divider, thickness: 0.5),
                pw.SizedBox(height: 12),

                // Payment method
                // pw.Text('PAYMENT METHOD',
                //     style: pw.TextStyle(fontSize: 8, color: gray, letterSpacing: 0.8)),
                pw.SizedBox(height: 10),
                pw.Row(
                  children: [
                    pw.Container(
                      width: 32,
                      height: 32,
                      decoration: pw.BoxDecoration(
                        color: yellow,
                        shape: pw.BoxShape.circle,
                      ),
                      alignment: pw.Alignment.center,
                      child: pw.Text('Rs',
                          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                    ),
                    pw.SizedBox(width: 10),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        // pw.Text(receipt.paymentLabel,
                        //     style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                        pw.Text('Payment collected at drop-off',
                            style: pw.TextStyle(fontSize: 9, color: gray)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          pw.Spacer(),

          // Footer
          pw.Container(
            width: double.infinity,
            color: PdfColors.black,
            padding: const pw.EdgeInsets.symmetric(vertical: 12, horizontal: 40),
            child: pw.Column(
              children: [
                pw.Text(
                  'Waiver Ride Services  |  support@waiver.com  |  waiver.com',
                  style: pw.TextStyle(color: PdfColors.white, fontSize: 8),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'This is a system-generated invoice. No signature required.',
                  style: pw.TextStyle(color: PdfColor.fromHex('#AAAAAA'), fontSize: 7),
                  textAlign: pw.TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/invoice_${rideId}.pdf');
  await file.writeAsBytes(await pdf.save());
  return file;
}

pw.Widget _pdfRow(String label, String value, PdfColor divider) {
  return pw.Column(
    children: [
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label, style: pw.TextStyle(fontSize: 10, color: PdfColor.fromHex('#6B6B6B'))),
            pw.Text(value, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
          ],
        ),
      ),
      pw.Divider(color: divider, thickness: 0.3),
    ],
  );
}

pw.Widget _pdfDiscountRow(String label, String value, PdfColor valueColor, PdfColor divider) {
  return pw.Column(
    children: [
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(label, style: pw.TextStyle(fontSize: 10, color: PdfColor.fromHex('#6B6B6B'))),
            pw.Text(value,
                style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: valueColor)),
          ],
        ),
      ),
      pw.Divider(color: divider, thickness: 0.3),
    ],
  );
}

// // ── Download / open PDF ──────────────────────────────────────
// Future<void> _downloadPdf(id) async {
//   try {
//     // Request storage permission on Android
//     if (Platform.isAndroid) {
//       final status = await Permission.storage.request();
//       if (!status.isGranted) {
//         Get.snackbar('Permission denied', 'Storage permission is required to save the invoice.',
//             snackPosition: SnackPosition.BOTTOM);
//         return;
//       }
//     }
//
//     final tmpFile = await _generatePdf();
//
//     // Copy to Downloads on Android, Documents on iOS
//     final Directory saveDir;
//     if (Platform.isAndroid) {
//       saveDir = Directory('/storage/emulated/0/Download');
//     } else {
//       saveDir = await getApplicationDocumentsDirectory();
//     }
//
//     final rideId = (id ?? '').length > 8
//         ? id!.substring(0, 8)
//         : (id ?? 'invoice');
//     final savedFile = await tmpFile.copy('${saveDir.path}/invoice_$rideId.pdf');
//
//     Get.snackbar(
//       'Invoice saved',
//       'Saved to ${savedFile.path}',
//       snackPosition: SnackPosition.BOTTOM,
//       duration: const Duration(seconds: 3),
//       mainButton: TextButton(
//         onPressed: () => OpenFilex.open(savedFile.path),
//         child: const Text('Open', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
//       ),
//     );
//   } catch (e) {
//     Get.snackbar('Error', 'Could not generate invoice: $e', snackPosition: SnackPosition.BOTTOM);
//   } finally {
//   }
// }

// ── Open PDF inline viewer ───────────────────────────────────
Future<void> openPdfViewer(Result item) async {
  try {
    final file = await _generatePdf(item);
    await OpenFilex.open(file.path);
  } catch (e) {
    Get.snackbar('Error', 'Could not open invoice: $e', snackPosition: SnackPosition.BOTTOM);
  } finally {}
}
