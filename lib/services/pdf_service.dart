import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/task_model.dart';
import '../models/note_model.dart';

class PdfService {
  static Future<void> generateAndShareReport({
    required String userEmail,
    required List<Task> tasks,
    required List<Note> notes,
  }) async {
    final pdf = pw.Document();

    final completedTasks = tasks.where((t) => t.isCompleted == 1).length;
    final pendingTasks = tasks.length - completedTasks;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header Group
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "SMART TASK MANAGER",
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.deepPurple900,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text("Productivity & Task Report Summary",
                        style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text("User: $userEmail", style: const pw.TextStyle(fontSize: 9)),
                    pw.Text("Date: ${DateTime.now().toString().split(' ')[0]}",
                        style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
              ],
            ),
            pw.Divider(thickness: 1.5, color: PdfColors.deepPurple),
            pw.SizedBox(height: 15),

            // Statistics Group
            pw.Text("Performance Metrics",
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.deepPurple900)),
            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard("Total Tasks", "${tasks.length}"),
                _buildStatCard("Completed", "$completedTasks"),
                _buildStatCard("Pending", "$pendingTasks"),
                _buildStatCard("Quick Notes", "${notes.length}"),
              ],
            ),
            pw.SizedBox(height: 25),

            // Tasks List Table
            pw.Text("Current Task Backlog",
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.deepPurple900)),
            pw.SizedBox(height: 8),
            if (tasks.isEmpty)
              pw.Text("No active tasks found for this user account.",
                  style: const pw.TextStyle(fontStyle: pw.FontStyle.italic, color: PdfColors.grey600))
            else
              pw.TableHelper.fromTextArray(
                headers: ["Title", "Category", "Priority", "Due Date", "Status"],
                data: tasks.map((task) {
                  return [
                    task.title,
                    task.category,
                    task.priority,
                    task.dueDate.split('T')[0],
                    task.isCompleted == 1 ? "Completed" : "Pending",
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.deepPurple900),
                cellStyle: const pw.TextStyle(fontSize: 9),
                cellHeight: 22,
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.center,
                  2: pw.Alignment.center,
                  3: pw.Alignment.center,
                  4: pw.Alignment.center,
                },
              ),
            pw.SizedBox(height: 25),

            // Notes Summaries
            pw.Text("Quick Notes Log",
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.deepPurple900)),
            pw.SizedBox(height: 8),
            if (notes.isEmpty)
              pw.Text("No notes saved in this session.",
                  style: const pw.TextStyle(fontStyle: pw.FontStyle.italic, color: PdfColors.grey600))
            else
              pw.ListView.builder(
                itemCount: notes.length,
                itemBuilder: (pw.Context context, int index) {
                  final note = notes[index];
                  return pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 8),
                    padding: const pw.EdgeInsets.all(6),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                    ),
                    child: pw.Column(
                      cross: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(note.title,
                                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                            pw.Text(note.date.split('T')[0],
                                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
                          ],
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(note.content, style: const pw.TextStyle(fontSize: 9)),
                      ],
                    ),
                  );
                },
              ),
          ];
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 16),
            child: pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
            ),
          );
        },
      ),
    );

    // Save PDF file temporarily
    final output = await getTemporaryDirectory();
    final file = File("${output.path}/smart_task_manager_report.pdf");
    await file.writeAsBytes(await pdf.save());

    // Share natively via ShareXFiles
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: "Smart Task Manager Productivity Report",
      text: "Hi! Check out my generated task productivity overview PDF report.",
    );
  }

  static pw.Widget _buildStatCard(String label, String value) {
    return pw.Container(
      width: 110,
      padding: const pw.EdgeInsets.all(6),
      decoration: const pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.deepPurple900,
            ),
          ),
        ],
      ),
    );
  }
}
