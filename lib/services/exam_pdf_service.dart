import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class ImportedExamPdf {
  final String path;
  final String fileName;
  final String extractedText;
  const ImportedExamPdf({required this.path,required this.fileName,required this.extractedText});
}

class ExamPdfService {
  Future<ImportedExamPdf?> pickAndImport() async {
    final files=await FilePicker.pickFiles(type:FileType.custom,allowedExtensions:['pdf'],allowMultiple:false);
    if(files.isEmpty)return null;
    final selected=files.first;
    final bytes=await selected.readAsBytes();
    if(bytes.length<5 || String.fromCharCodes(bytes.take(5))!='%PDF-') {
      throw const FormatException('O arquivo selecionado não parece ser um PDF válido.');
    }
    final directory=await getApplicationDocumentsDirectory();
    final folder=Directory('${directory.path}/exam_pdfs');
    if(!await folder.exists())await folder.create(recursive:true);
    final safeName=selected.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'),'_');
    final path='${folder.path}/${DateTime.now().microsecondsSinceEpoch}_$safeName';
    await File(path).writeAsBytes(bytes,flush:true);
    String extracted='';
    try {
      final document=PdfDocument(inputBytes:bytes);
      try { extracted=PdfTextExtractor(document).extractText(layoutText:true); }
      finally { document.dispose(); }
    } catch (_) {
      // O arquivo continua anexado; a leitura integral pode ser feita no leitor PDF.
      extracted='';
    }
    return ImportedExamPdf(path:path,fileName:selected.name,extractedText:extracted);
  }

  Future<void> open(String path) async {
    if(path.isEmpty || !await File(path).exists()) {
      throw const FileSystemException('O PDF não está disponível no armazenamento do aplicativo.');
    }
    // OpenFilex is invoked by the UI to avoid coupling the PDF service to platform UI.
  }

  Future<void> delete(String path) async {
    if(path.isEmpty)return;
    final file=File(path);
    if(await file.exists())await file.delete();
  }
}
