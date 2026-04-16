import 'dart:io';
import 'package:flutter/material.dart';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/task.dart';

class ExportService {
  static final ExportService instance = ExportService._init();
  ExportService._init();

  // ═══════════════════════════════
  // CSV Export
  // ═══════════════════════════════
  Future<void> exportToCSV(BuildContext context, List<Task> tasks) async {
    try {
      List<List<dynamic>> rows = [
        // Header row
        [
          'ID',
          'Title',
          'Description',
          'Due Date',
          'Due Time',
          'Category',
          'Completed',
          'Repeating',
          'Repeat Days',
          'Progress'
        ],
      ];

      // Data rows
      for (final task in tasks) {
        rows.add([
          task.id,
          task.title,
          task.description,
          task.dueDate,
          task.dueTime,
          task.category,
          task.isCompleted ? 'Yes' : 'No',
          task.isRepeating ? 'Yes' : 'No',
          task.repeatDays,
          '${task.progress}%',
        ]);
      }

      String csv = const ListToCsvConverter().convert(rows);

      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/tasks_export.csv';
      final file = File(path);
      await file.writeAsString(csv);

      await Share.shareXFiles(
        [XFile(path)],
        text: 'Task Manager - Tasks Export',
        subject: 'My Tasks CSV',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ CSV export done!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ CSV export fail: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ═══════════════════════════════
  // PDF Export
  // ═══════════════════════════════
  Future<void> exportToPDF(BuildContext context, List<Task> tasks) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              // Title
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Task Manager - Tasks Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),

              // Tasks list
              ...tasks.map((task) {
                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 16),
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius:
                    const pw.BorderRadius.all(pw.Radius.circular(8)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Title row
                      pw.Row(
                        mainAxisAlignment:
                        pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            task.title,
                            style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: pw.BoxDecoration(
                              color: task.isCompleted
                                  ? PdfColors.green100
                                  : PdfColors.orange100,
                              borderRadius: const pw.BorderRadius.all(
                                  pw.Radius.circular(10)),
                            ),
                            child: pw.Text(
                              task.isCompleted ? 'Completed' : 'Pending',
                              style: pw.TextStyle(
                                fontSize: 11,
                                color: task.isCompleted
                                    ? PdfColors.green800
                                    : PdfColors.orange800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 6),

                      // Description
                      if (task.description.isNotEmpty)
                        pw.Text(
                          task.description,
                          style: const pw.TextStyle(
                              fontSize: 12, color: PdfColors.grey600),
                        ),
                      pw.SizedBox(height: 6),

                      // Details
                      pw.Row(
                        children: [
                          pw.Text('📅 Date: ${task.dueDate}  ',
                              style: const pw.TextStyle(fontSize: 11)),
                          pw.Text('📁 Category: ${task.category}  ',
                              style: const pw.TextStyle(fontSize: 11)),
                          if (task.progress > 0)
                            pw.Text('📊 Progress: ${task.progress}%',
                                style:
                                const pw.TextStyle(fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ];
          },
        ),
      );

      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/tasks_export.pdf';
      final file = File(path);
      await file.writeAsBytes(await pdf.save());

      await Share.shareXFiles(
        [XFile(path)],
        text: 'Task Manager - Tasks Report',
        subject: 'My Tasks PDF',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ PDF export done!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ PDF export fail: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ═══════════════════════════════
  // Email Export
  // ═══════════════════════════════
  Future<void> exportViaEmail(
      BuildContext context, List<Task> tasks) async {
    try {
      final StringBuffer emailBody = StringBuffer();
      emailBody.writeln('Task Manager - My Tasks\n');
      emailBody.writeln('=' * 40);

      for (final task in tasks) {
        emailBody.writeln('\n📌 ${task.title}');
        emailBody.writeln('   Status: ${task.isCompleted ? "✅ Completed" : "⏳ Pending"}');
        emailBody.writeln('   Date: ${task.dueDate}');
        if (task.dueTime.isNotEmpty) {
          emailBody.writeln('   Time: ${task.dueTime}');
        }
        emailBody.writeln('   Category: ${task.category}');
        if (task.description.isNotEmpty) {
          emailBody.writeln('   Description: ${task.description}');
        }
        if (task.progress > 0) {
          emailBody.writeln('   Progress: ${task.progress}%');
        }
        emailBody.writeln('-' * 30);
      }

      await Share.share(
        emailBody.toString(),
        subject: 'My Tasks from Task Manager',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Email shared successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Email export fail: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}