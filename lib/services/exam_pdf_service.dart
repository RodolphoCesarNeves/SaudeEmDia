import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:read_pdf_text/read_pdf_text.dart';
import 'package:pdfx/pdfx.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'exam_result_parser.dart';

class ImportedExamPdf {
  final String path;
  final String fileName;
  final String extractedText;
  final bool usedOcr;
  const ImportedExamPdf({required this.path, required this.fileName, required this.extractedText, this.usedOcr = false});
}

class ExamPdfService {
  Future<ImportedExamPdf?> pickAndImport() async {
    final selected = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['pdf']);
    if (selected == null) return null;
    final bytes = await selected.readAsBytes();
    if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw const FormatException('O arquivo selecionado não parece ser um PDF válido.');
    }
    final directory = await getApplicationDocumentsDirectory();
    final folder = Directory('${directory.path}/exam_pdfs');
    if (!await folder.exists()) await folder.create(recursive: true);
    final safeName = selected.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final path = '${folder.path}/${DateTime.now().microsecondsSinceEpoch}_$safeName';
    await File(path).writeAsBytes(bytes, flush: true);

    var extracted = '';
    var usedOcr = false;
    if (Platform.isAndroid || Platform.isIOS) {
      try { extracted = (await ReadPdfText.getPDFtext(path)).trim(); } catch (_) { extracted = ''; }
      if (extracted.length < 120 || ExamResultParser.parse(extracted).length < 2) {
        try {
          final ocrText = await _extractTextWithOcr(path);
          final existingCount = ExamResultParser.parse(extracted).length;
          final ocrCount = ExamResultParser.parse(ocrText).length;
          if (ocrCount > existingCount || ocrText.trim().length > extracted.length) {
            extracted = ocrText;
            usedOcr = true;
          }
        } catch (_) {
          // Keep the original PDF attached if native OCR is unavailable.
        }
      }
    }
    return ImportedExamPdf(path: path, fileName: selected.name, extractedText: extracted, usedOcr: usedOcr);
  }

  Future<String> _extractTextWithOcr(String path) async {
    final document = await PdfDocument.openFile(path);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final temporaryDirectory = await getTemporaryDirectory();
    final buffer = StringBuffer();
    try {
      for (var pageNumber = 1; pageNumber <= document.pagesCount; pageNumber++) {
        final page = await document.getPage(pageNumber);
        try {
          final rendered = await page.render(
            width: page.width * 2,
            height: page.height * 2,
            format: PdfPageImageFormat.jpeg,
            backgroundColor: '#FFFFFF',
          );
          if (rendered == null) continue;
          final imageFile = File('${temporaryDirectory.path}/exam_ocr_${DateTime.now().microsecondsSinceEpoch}_$pageNumber.jpg');
          try {
            await imageFile.writeAsBytes(rendered.bytes, flush: true);
            final recognized = await recognizer.processImage(InputImage.fromFilePath(imageFile.path));
            if (recognized.text.trim().isNotEmpty) {
              buffer.writeln('--- PÁGINA $pageNumber ---');
              buffer.writeln(recognized.text);
              buffer.writeln();
            }
          } finally {
            if (await imageFile.exists()) await imageFile.delete();
          }
        } finally {
          await page.close();
        }
      }
      return buffer.toString();
    } finally {
      await recognizer.close();
      await document.close();
    }
  }

  Future<void> delete(String path) async {
    if (path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
