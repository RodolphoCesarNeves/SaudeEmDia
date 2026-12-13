import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import '../../domain/exam_catalog.dart';
import '../../domain/exam_result_record.dart';
import '../../services/exam_pdf_service.dart';
import '../../services/exam_result_parser.dart';
import '../../services/exam_result_repository.dart';

class ExamResultsPage extends StatefulWidget {
  const ExamResultsPage({super.key});
  @override State<ExamResultsPage> createState()=>_ExamResultsPageState();
}

class _ExamResultsPageState extends State<ExamResultsPage> {
  final repository=ExamResultRepository();
  final pdfService=ExamPdfService();
  final search=TextEditingController();
  final specialtyFilter=TextEditingController();
  List<ExamResultRecord> records=[];
  bool loading=true;
  int selectedYear=DateTime.now().year;
  String examFilter='Todos';
  DateTimeRange? dateRange;
  String chartExam='Todos';
  String chartAnalyte='';

  @override void initState(){super.initState();_load();}
  @override void dispose(){search.dispose();specialtyFilter.dispose();super.dispose();}
  Future<void> _load() async {final data=await repository.load();if(!mounted)return;setState((){records=data;loading=false;});}
  Future<void> _save() async {records.sort((a,b)=>b.performedAt.compareTo(a.performedAt));await repository.save(records);debugPrint('EXAM_HISTORY saved count=${records.length} complaints=${records.map((r)=>r.complaint).join('|')}');if(mounted)setState((){});}
  String _date(DateTime d)=>'${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';
  String _dateTime(DateTime d)=>'${_date(d)} às ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';

  Future<void> _edit([ExamResultRecord? old]) async {
    var complaintText=old?.complaint??'';
    var specialtyText=old?.specialty??'';
    var category=old==null?ExamCatalog.categories.first:ExamCatalog.categoryOf(old.examType);
    var exam=old?.examType??ExamCatalog.examsIn(category).first;
    var performedAt=old?.performedAt??DateTime.now();
    var pdfPath=old?.pdfPath??'';
    var pdfFileName=old?.pdfFileName??'';
    var extractedText=old?.extractedText??'';
    var analytes=[...(old?.results??const <ExamAnalyteResult>[])];
    var importing=false;
    final formKey=GlobalKey<FormState>();

    Future<void> addAnalyte(StateSetter setD,[ExamAnalyteResult? existing]) async {
      var nameText=existing?.name??'';
      var valueText=existing?.value??'';
      var unitText=existing?.unit??'';
      var referenceText=existing?.referenceRange??'';
      final analyteFormKey=GlobalKey<FormState>();
      final valid=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
        title:Text(existing==null?'Adicionar resultado':'Editar resultado'),
        content:Form(key:analyteFormKey,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
          TextFormField(initialValue:nameText,decoration:const InputDecoration(labelText:'Exame / marcador'),autofocus:true,onChanged:(v)=>nameText=v,onSaved:(v)=>nameText=v??''),
          TextFormField(initialValue:valueText,decoration:const InputDecoration(labelText:'Resultado / valor'),onChanged:(v)=>valueText=v,onSaved:(v)=>valueText=v??''),
          TextFormField(initialValue:unitText,decoration:const InputDecoration(labelText:'Unidade (ex.: mg/dL, %, U/L)'),onChanged:(v)=>unitText=v,onSaved:(v)=>unitText=v??''),
          TextFormField(initialValue:referenceText,decoration:const InputDecoration(labelText:'Referência do laboratório (opcional)'),onChanged:(v)=>referenceText=v,onSaved:(v)=>referenceText=v??''),
        ]))),
        actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:(){analyteFormKey.currentState!.save();Navigator.pop(ctx,nameText.trim().isNotEmpty&&valueText.trim().isNotEmpty);},child:const Text('Salvar'))],
      ));
      debugPrint('ANALYTE_FORM dialog valid=$valid name=$nameText value=$valueText unit=$unitText');
      final item = valid == true
          ? ExamAnalyteResult(
              id: existing?.id ?? 'manual_${DateTime.now().microsecondsSinceEpoch}',
              name: nameText.trim(),
              value: valueText.trim(),
              unit: unitText.trim(),
              referenceRange: referenceText.trim(),
            )
          : null;
      if (item != null) {
        setD(() {
          debugPrint('ANALYTE_FORM before update existing=${existing?.id} analytes=${analytes.map((e)=>'${e.name}:${e.value}').join('|')} new=${item.name}:${item.value}');
          if (existing == null) {
            analytes.add(item);
          } else {
            final i = analytes.indexWhere((e) => e.id == existing.id);
            if (i >= 0) analytes[i] = item;
          }
          debugPrint('ANALYTE_FORM after update analytes=${analytes.map((e)=>'${e.name}:${e.value}').join('|')}');
        });
      }
    }

    final saved=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(
      title:Text(old==null?'Cadastrar resultado de exame':'Editar resultado de exame'),
      content:SizedBox(width:MediaQuery.of(ctx).size.width < 520 ? MediaQuery.of(ctx).size.width * 0.85 : 480,child:Form(key:formKey,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        DropdownButtonFormField<String>(value:category,isExpanded:true,decoration:const InputDecoration(labelText:'Categoria'),items:ExamCatalog.categories.map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setD((){category=v??category;exam=ExamCatalog.examsIn(category).first;})),
        DropdownButtonFormField<String>(value:exam,decoration:const InputDecoration(labelText:'Tipo de exame'),isExpanded:true,items:ExamCatalog.examsIn(category).map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setD(()=>exam=v??exam)),
        TextFormField(initialValue:complaintText,decoration:const InputDecoration(labelText:'Queixa / motivo do exame'),onChanged:(v){complaintText=v;debugPrint('EXAM_FORM complaint changed: $v');},onSaved:(v){complaintText=v??'';debugPrint('EXAM_FORM complaint saved: $complaintText');},validator:(v){debugPrint('EXAM_FORM complaint validate: $v');return v==null||v.trim().isEmpty?'Informe o motivo ou queixa':null;}),
        TextFormField(initialValue:specialtyText,decoration:const InputDecoration(labelText:'Especialidade que solicitou o exame'),onChanged:(v){specialtyText=v;debugPrint('EXAM_FORM specialty changed: $v');},onSaved:(v){specialtyText=v??'';debugPrint('EXAM_FORM specialty saved: $specialtyText');},validator:(v){debugPrint('EXAM_FORM specialty validate: $v');return v==null||v.trim().isEmpty?'Informe a especialidade':null;}),
        ListTile(contentPadding:EdgeInsets.zero,title:const Text('Data e hora de realização'),subtitle:Text(_dateTime(performedAt)),trailing:const Icon(Icons.edit_calendar),onTap:() async {final d=await showDatePicker(context:ctx,initialDate:performedAt,firstDate:DateTime(1950),lastDate:DateTime(2100));if(d==null)return;final t=await showTimePicker(context:ctx,initialTime:TimeOfDay.fromDateTime(performedAt));if(t!=null)setD(()=>performedAt=DateTime(d.year,d.month,d.day,t.hour,t.minute));}),
        const Divider(),
        Align(alignment:Alignment.centerLeft,child:Text('Laudo em PDF',style:Theme.of(ctx).textTheme.titleSmall)),
        OutlinedButton.icon(onPressed:importing?null:() async {
          setD(()=>importing=true);
          try {
            final imported=await pdfService.pickAndImport();
            if(imported!=null){
              setD((){pdfPath=imported.path;pdfFileName=imported.fileName;extractedText=imported.extractedText;analytes=ExamResultParser.parse(extractedText);});
              if(extractedText.trim().isEmpty && mounted){
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('PDF anexado. Não foi possível extrair texto; confira se o documento está digitalizado e cadastre os resultados manualmente.')));
              } else if(imported.usedOcr && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Texto reconhecido por OCR. Confira os marcadores e valores com o laudo original antes de salvar.')));
              }
            }
          } catch(e) {if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Falha ao importar PDF: $e')));}
          finally {setD(()=>importing=false);}
        },icon:importing?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.picture_as_pdf),label:Text(importing?'Lendo PDF...':pdfFileName.isEmpty?'Selecionar arquivo PDF':'Trocar PDF')),
        if(pdfFileName.isNotEmpty) Align(alignment:Alignment.centerLeft,child:Text('Anexado: $pdfFileName',style:const TextStyle(fontSize:12,color:Colors.teal))),
        const SizedBox(height:8),
        Row(children:[Expanded(child:Text('Resultados identificados / cadastrados (${analytes.length}) — confira cada item',style:Theme.of(ctx).textTheme.titleSmall)),IconButton(onPressed:()=>addAnalyte(setD),icon:const Icon(Icons.add_circle_outline),tooltip:'Adicionar marcador')]),
        if(analytes.isEmpty) const Align(alignment:Alignment.centerLeft,child:Text('Nenhum marcador identificado. Você pode inserir os resultados manualmente.',style:TextStyle(fontSize:12,color:Colors.blueGrey))),
        ...analytes.map((a)=>ListTile(dense:true,contentPadding:EdgeInsets.zero,title:Text(a.name),subtitle:Text('${a.value} ${a.unit}${a.referenceRange.isEmpty?'':' • Referência: ${a.referenceRange}'}'),trailing:PopupMenuButton<String>(onSelected:(v){if(v=='edit')addAnalyte(setD,a);if(v=='delete')setD(()=>analytes.removeWhere((e)=>e.id==a.id));},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Editar')),PopupMenuItem(value:'delete',child:Text('Remover'))]))),
        if(pdfFileName.isNotEmpty && extractedText.isNotEmpty) Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:()=>_showExtractedText(pdfFileName,extractedText),icon:const Icon(Icons.article_outlined),label:const Text('Ler texto extraído do PDF'))),
        const SizedBox(height:8),
        const Text('Revise todos os nomes, valores e unidades antes de salvar. Você pode editar, remover ou adicionar marcadores manualmente. A extração automática pode confundir exames com nomes semelhantes. Confira todos os valores com o laudo original. PDFs digitalizados como imagem podem exigir OCR externo ou digitação manual.',style:TextStyle(fontSize:11,color:Colors.blueGrey)),
      ])))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:(){debugPrint('EXAM_FORM submit local complaint=$complaintText specialty=$specialtyText');final valid=formKey.currentState!.validate();debugPrint('EXAM_FORM validation=$valid');if(valid){formKey.currentState!.save();debugPrint('EXAM_FORM submit saved complaint=$complaintText specialty=$specialtyText');Navigator.pop(ctx,true);}},child:const Text('Salvar registro'))],
    )));
    final item = saved == true
        ? ExamResultRecord(
            id: old?.id ?? 'exam_${DateTime.now().microsecondsSinceEpoch}',
            examType: exam,
            performedAt: performedAt,
            specialty: specialtyText.trim(),
            complaint: complaintText.trim(),
            pdfPath: pdfPath,
            pdfFileName: pdfFileName,
            extractedText: extractedText,
            results: analytes,
          )
        : null;


    if (item != null) {
      debugPrint('EXAM_FORM persist complaint=${item.complaint} specialty=${item.specialty}');
      if (old == null) {
        records.add(item);
      } else {
        final i = records.indexWhere((r) => r.id == old.id);
        if (i >= 0) records[i] = item;
        if (old.pdfPath.isNotEmpty && old.pdfPath != pdfPath) {
          await pdfService.delete(old.pdfPath);
        }
      }
      await _save();
    } else if (pdfPath.isNotEmpty && pdfPath != old?.pdfPath) {
      await pdfService.delete(pdfPath);
    }
  }

  Future<void> _showExtractedText(String fileName,String text) async {
    await showDialog<void>(context:context,builder:(ctx)=>AlertDialog(
      title:Text('Conteúdo extraído — $fileName'),
      content:SizedBox(width:600,height:500,child:SingleChildScrollView(child:SelectableText(text.isEmpty?'Nenhum texto extraível encontrado.':text))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Fechar'))],
    ));
  }
  Future<void> _openPdf(ExamResultRecord r) async {
    try {if(r.pdfPath.isEmpty||!await File(r.pdfPath).exists())throw const FileSystemException('Arquivo PDF não encontrado neste aparelho.');await OpenFilex.open(r.pdfPath);}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Não foi possível abrir o PDF: $e')));}
  }
  Future<void> _sharePdf(ExamResultRecord r) async {
    try {
      if (r.pdfPath.isEmpty || !await File(r.pdfPath).exists()) {
        throw const FileSystemException('Arquivo PDF não encontrado neste aparelho.');
      }
      await SharePlus.instance.share(ShareParams(
        files: [XFile(r.pdfPath, name: r.pdfFileName.isEmpty ? 'laudo_exame.pdf' : r.pdfFileName)],
        subject: 'Laudo de ${r.examType} - ${_date(r.performedAt)}',
        text: 'Laudo do exame: ${r.examType}\nData: ${_date(r.performedAt)}',
      ));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível compartilhar o PDF: $e')),
        );
      }
    }
  }

  Future<void> _delete(ExamResultRecord r) async {
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Excluir exame?'),content:Text('Excluir o registro de ${r.examType} de ${_date(r.performedAt)}?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Excluir'))]));
    if(yes==true){records.removeWhere((e)=>e.id==r.id);await pdfService.delete(r.pdfPath);await _save();}
  }
  Future<void> _chooseDateRange() async {
    final range=await showDateRangePicker(context:context,firstDate:DateTime(1950),lastDate:DateTime(2100),initialDateRange:dateRange);
    if(range!=null)setState(()=>dateRange=range);
  }

  @override Widget build(BuildContext context){
    final query=search.text.trim().toLowerCase();
    final spec=specialtyFilter.text.trim().toLowerCase();
    final filtered=records.where((r){
      final matchesYear=dateRange!=null || r.performedAt.year==selectedYear;
      final matchesType=examFilter=='Todos'||r.examType==examFilter;
      final matchesRange=dateRange==null || (!r.performedAt.isBefore(DateTime(dateRange!.start.year,dateRange!.start.month,dateRange!.start.day)) && !r.performedAt.isAfter(DateTime(dateRange!.end.year,dateRange!.end.month,dateRange!.end.day,23,59,59)));
      final matchesText=query.isEmpty||'${r.examType} ${r.complaint} ${r.specialty} ${r.pdfFileName}'.toLowerCase().contains(query);
      final matchesSpecialty=spec.isEmpty||r.specialty.toLowerCase().contains(spec);
      return matchesYear&&matchesType&&matchesRange&&matchesText&&matchesSpecialty;
    }).toList()..sort((a,b)=>b.performedAt.compareTo(a.performedAt));
    debugPrint('EXAM_HISTORY build year=$selectedYear records=${records.length} filtered=${filtered.map((r)=>'${r.complaint}:${r.performedAt.year}').join('|')}');
    final chartTypes=records.map((r)=>r.examType).toSet().toList()..sort();
    final selectedChartType=chartExam=='Todos'?(examFilter!='Todos'?examFilter:(chartTypes.isEmpty?'':chartTypes.first)):chartExam;
    final chartRecords=records.where((r)=>r.examType==selectedChartType).toList()..sort((a,b)=>a.performedAt.compareTo(b.performedAt));
    final analyteNames=chartRecords.expand((r)=>r.results.map((a)=>a.name)).toSet().toList()..sort();
    final effectiveAnalyte=analyteNames.contains(chartAnalyte)?chartAnalyte:(analyteNames.isEmpty?'':analyteNames.first);
    final points=<_ChartPoint>[];
    for(final r in chartRecords){for(final a in r.results){if(a.name==effectiveAnalyte&&a.numericValue!=null){points.add(_ChartPoint(_date(r.performedAt),a.numericValue!,a.unit));}}}
    final mixedUnits=points.map((p)=>p.unit).toSet().length>1;
    return Scaffold(
      appBar:AppBar(title:const Text('Resultados de exames'),actions:[IconButton(onPressed:_chooseDateRange,icon:const Icon(Icons.date_range),tooltip:'Filtrar por período')]),
      body:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(16),children:[
        const Text('Histórico de exames e resultados ao longo dos anos. Anexe o laudo em PDF para guardar o documento e tentar identificar os resultados automaticamente.',style:TextStyle(color:Colors.blueGrey)),
        const SizedBox(height:12),
        Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('Evolução dos resultados',style:Theme.of(context).textTheme.titleMedium),
          const SizedBox(height:6),
          Wrap(spacing:12,runSpacing:4,children:[_ChartLegend(color:Colors.blue,label:'Menores'),_ChartLegend(color:Colors.amber,label:'Intermediários'),_ChartLegend(color:Colors.deepOrange,label:'Maiores')]),
          const Text('As cores comparam apenas os valores deste marcador no histórico; não indicam, por si só, normalidade ou risco clínico.',style:TextStyle(fontSize:10,color:Colors.blueGrey)),
          const SizedBox(height:4),
          const Text('Eixo X: data da coleta (dia/mês/ano) • Eixo Y: resultado numérico do marcador selecionado.',style:TextStyle(fontSize:11,color:Colors.blueGrey)),
          const SizedBox(height:8),
          DropdownButtonFormField<String>(value:chartTypes.contains(selectedChartType)?selectedChartType:null,isExpanded:true,decoration:const InputDecoration(labelText:'Tipo de exame para o gráfico'),items:chartTypes.map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setState((){chartExam=v??'Todos';chartAnalyte='';})),
          if(analyteNames.isNotEmpty)DropdownButtonFormField<String>(value:effectiveAnalyte,isExpanded:true,decoration:const InputDecoration(labelText:'Marcador / resultado'),items:analyteNames.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>chartAnalyte=v??'')),
          if(points.isNotEmpty && mixedUnits)
            const Padding(padding:EdgeInsets.all(12),child:Text('Os resultados deste marcador usam unidades diferentes. Padronize as unidades nos registros antes de comparar no gráfico.')),
          if(points.isNotEmpty && !mixedUnits) ...[
            const SizedBox(height:12),
            SizedBox(height:210,child:CustomPaint(painter:_ExamBarPainter(points,Theme.of(context).colorScheme),child:const SizedBox.expand())),
            const SizedBox(height:8),
            Text(points.length<2?'Primeiro registro deste marcador: sem comparação histórica.':_trendText(points),style:TextStyle(fontWeight:FontWeight.w600,color:Theme.of(context).colorScheme.primary)),
            const Text('Aumento ou redução numérica não significa, isoladamente, melhora ou piora clínica. Compare também método e referência do laboratório.',style:TextStyle(fontSize:11,color:Colors.blueGrey)),
          ] else if(points.isEmpty) const Padding(padding:EdgeInsets.all(12),child:Text('Cadastre ou importe resultados numéricos para montar o gráfico. Marcadores novos aparecem sem comparação até existir outro resultado do mesmo marcador.')),
        ]))),
        const SizedBox(height:8),
        Row(children:[
          IconButton(onPressed:()=>setState(()=>selectedYear--),icon:const Icon(Icons.chevron_left)),
          Expanded(child:Center(child:Text(dateRange==null?'Histórico de $selectedYear':'Período: ${_date(dateRange!.start)} a ${_date(dateRange!.end)}',style:Theme.of(context).textTheme.titleMedium))),
          IconButton(onPressed:()=>setState(()=>selectedYear++),icon:const Icon(Icons.chevron_right)),
          TextButton(onPressed:()=>setState((){selectedYear=DateTime.now().year;dateRange=null;}),child:const Text('Hoje')),
        ]),
        if(dateRange!=null)Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:()=>setState(()=>dateRange=null),icon:const Icon(Icons.clear),label:const Text('Limpar período'))),
        TextField(controller:search,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'Pesquisar tipo, queixa, PDF ou especialidade')),
        const SizedBox(height:8),
        DropdownButtonFormField<String>(value:examFilter,isExpanded:true,decoration:const InputDecoration(labelText:'Filtrar por tipo de exame'),items:['Todos',...ExamCatalog.all].map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setState(()=>examFilter=v??'Todos')),
        const SizedBox(height:8),
        TextField(controller:specialtyFilter,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.medical_services_outlined),labelText:'Filtrar por especialidade solicitante')),
        const SizedBox(height:12),
        if(filtered.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('Nenhum exame encontrado para os filtros selecionados.')),
        ...filtered.map((r)=>Card(margin:const EdgeInsets.only(bottom:10),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Expanded(child:Text(r.examType,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))),PopupMenuButton<String>(onSelected:(v){if(v=='edit')_edit(r);if(v=='delete')_delete(r);},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Editar dados')),PopupMenuItem(value:'delete',child:Text('Excluir registro'))])]),
          Text(_dateTime(r.performedAt),style:const TextStyle(color:Colors.teal)),
          Text('Especialidade: ${r.specialty}'),
          Text('Queixa: ${r.complaint}'),
          if(r.results.isNotEmpty) ...[
            const SizedBox(height:6),
            ...r.results.map((a)=>Text('• ${a.name}: ${a.value} ${a.unit}${a.referenceRange.isEmpty?'':' (ref. ${a.referenceRange})'}')),
          ],
          if(r.pdfFileName.isNotEmpty)Align(alignment:Alignment.centerLeft,child:Wrap(spacing:8,children:[
            TextButton.icon(onPressed:()=>_openPdf(r),icon:const Icon(Icons.picture_as_pdf),label:const Text('Abrir laudo PDF')),
            FilledButton.tonalIcon(onPressed:()=>_sharePdf(r),icon:const Icon(Icons.share),label:const Text('Compartilhar PDF')),
            if(r.extractedText.isNotEmpty)TextButton.icon(onPressed:()=>_showExtractedText(r.pdfFileName,r.extractedText),icon:const Icon(Icons.article),label:const Text('Ler texto completo')),
          ])),
        ])))),
      ]),
      floatingActionButton:FloatingActionButton.extended(onPressed:()=>_edit(),icon:const Icon(Icons.add),label:const Text('Cadastrar exame')),
    );
  }

  String _trendText(List<_ChartPoint> points) {
    final previous=points[points.length-2],last=points.last;
    final delta=last.value-previous.value;
    final sign=delta>0?'+':'';
    return 'Último resultado: ${last.value} ${last.unit} • variação: $sign${delta.toStringAsFixed(2)} em relação ao anterior';
  }
}

class _ChartLegend extends StatelessWidget {
  final Color color;
  final String label;
  const _ChartLegend({required this.color,required this.label});
  @override Widget build(BuildContext context)=>Row(mainAxisSize:MainAxisSize.min,children:[Container(width:10,height:10,decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(2))),const SizedBox(width:4),Text(label,style:const TextStyle(fontSize:11))]);
}

class _ChartPoint {
  final String label;
  final double value;
  final String unit;
  const _ChartPoint(this.label,this.value,this.unit);
}
class _ExamBarPainter extends CustomPainter {
  Color _barColor(double value) {
    final sorted=points.map((p)=>p.value).toList()..sort();
    if(sorted.length<2 || sorted.first==sorted.last) return Colors.amber;
    final rank=sorted.indexOf(value);
    final percentile=rank/(sorted.length-1);
    if(percentile<=0.33) return Colors.blue;
    if(percentile>=0.67) return Colors.deepOrange;
    return Colors.amber;
  }
  final List<_ChartPoint> points;
  final ColorScheme scheme;
  _ExamBarPainter(this.points,this.scheme);
  @override void paint(Canvas canvas,Size size) {
    if(points.isEmpty)return;
    const left=42.0,bottom=42.0,top=18.0,right=8.0;
    final chart=Rect.fromLTRB(left,top,size.width-right,size.height-bottom);
    final maxValue=points.map((p)=>p.value.abs()).fold<double>(0,(a,b)=>a>b?a:b);
    final scale=maxValue==0?1:maxValue;
    final axis=Paint()..color=scheme.outlineVariant..strokeWidth=1;
    canvas.drawLine(Offset(chart.left,chart.bottom),Offset(chart.right,chart.bottom),axis);
    canvas.drawLine(Offset(chart.left,chart.top),Offset(chart.left,chart.bottom),axis);
    final axisLabel=TextPainter(text:TextSpan(text:'Resultado',style:TextStyle(color:scheme.onSurface,fontSize:9,fontWeight:FontWeight.w600)),textDirection:TextDirection.ltr)..layout();
    canvas.save();
    canvas.translate(5, chart.top + chart.height / 2 + axisLabel.width / 2);
    canvas.rotate(-1.5708);
    axisLabel.paint(canvas,Offset.zero);
    canvas.restore();
    final slot=chart.width/points.length;
    final barWidth=(slot*0.55).clamp(8.0,36.0);
    final textStyle=TextStyle(color:scheme.onSurface,fontSize:9);
    for(var i=0;i<points.length;i++){
      final p=points[i];
      final height=(p.value.abs()/scale)*(chart.height-18);
      final x=chart.left+slot*i+(slot-barWidth)/2;
      final rect=Rect.fromLTWH(x,chart.bottom-height,barWidth,height);
      canvas.drawRRect(RRect.fromRectAndRadius(rect,const Radius.circular(4)),Paint()..color=_barColor(p.value));
      final valuePainter=TextPainter(text:TextSpan(text:p.value.toStringAsFixed(1),style:textStyle),textDirection:TextDirection.ltr,maxLines:1)..layout(maxWidth:slot+12);
      valuePainter.paint(canvas,Offset(x+(barWidth-valuePainter.width)/2,(chart.bottom-height-16).clamp(0.0,chart.bottom)));
      final label=p.label;
      final labelStyle=TextStyle(color:scheme.onSurface,fontSize:9,fontWeight:FontWeight.w600,backgroundColor:scheme.surface);
      final labelPainter=TextPainter(text:TextSpan(text:label,style:labelStyle),textDirection:TextDirection.ltr,maxLines:1)..layout(maxWidth:slot+4);
      canvas.save();
      canvas.translate(chart.left+slot*i+(slot-labelPainter.width)/2,chart.bottom+7);
      canvas.rotate(-0.55);
      final labelRect=Rect.fromLTWH(-2,-1,labelPainter.width+4,labelPainter.height+2);
      canvas.drawRRect(RRect.fromRectAndRadius(labelRect,const Radius.circular(3)),Paint()..color=scheme.surface.withOpacity(0.94));
      labelPainter.paint(canvas,Offset.zero);
      canvas.restore();
    }
  }
  @override bool shouldRepaint(covariant _ExamBarPainter old)=>old.points!=points||old.scheme!=scheme;
}
