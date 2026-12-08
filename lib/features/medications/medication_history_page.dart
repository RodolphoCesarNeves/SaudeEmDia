import 'package:flutter/material.dart';
import '../../domain/medication_record.dart';
import '../../services/medication_repository.dart';

class MedicationHistoryPage extends StatefulWidget {
  const MedicationHistoryPage({super.key});
  @override State<MedicationHistoryPage> createState()=>_MedicationHistoryPageState();
}
class _MedicationHistoryPageState extends State<MedicationHistoryPage> {
  final repo=MedicationRepository();
  final search=TextEditingController();
  List<MedicationRecord> records=[];
  bool loading=true;
  String typeFilter='Todos';
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {final value=await repo.load();if(!mounted)return;setState((){records=value;loading=false;});}
  Future<void> _save() async {records.sort((a,b)=>b.prescribedAt.compareTo(a.prescribedAt));await repo.save(records);if(mounted)setState((){});}
  @override void dispose(){search.dispose();super.dispose();}

  Future<void> _edit([MedicationRecord? old]) async {
    final complaint=TextEditingController(text:old?.complaint??'');
    final name=TextEditingController(text:old?.medicationName??'');
    final concentration=TextEditingController(text:old?.concentration??'');
    final physician=TextEditingController(text:old?.physician??'');
    final specialty=TextEditingController(text:old?.specialty??'');
    final amount=TextEditingController(text:old?.doseAmount??'');
    final duration=TextEditingController(text:old?.durationDays.toString()??'');
    final quantity=TextEditingController(text:old?.quantity??'');
    final instructions=TextEditingController(text:old?.instructions??'');
    var presentation=old?.presentation??'Comprimido';
    var productType=old?.productType??'Genérico';
    var doseUnit=old?.doseUnit??'comprimido(s)';
    var quantityUnit=old?.quantityUnit??'unidade(s)';
    var times=old?.timesPerDay??1;
    var date=old?.prescribedAt??DateTime.now();
    final formKey=GlobalKey<FormState>();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(
      title:Text(old==null?'Novo registro de medicamento':'Editar medicamento'),
      content:SizedBox(width:440,child:Form(key:formKey,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextFormField(controller:complaint,decoration:const InputDecoration(labelText:'Doença, diagnóstico ou queixa'),validator:(v)=>v==null||v.trim().isEmpty?'Informe a queixa ou condição':null),
        TextFormField(controller:name,decoration:const InputDecoration(labelText:'Nome do medicamento'),validator:(v)=>v==null||v.trim().isEmpty?'Informe o medicamento':null),
        DropdownButtonFormField<String>(value:presentation,decoration:const InputDecoration(labelText:'Apresentação'),items:['Comprimido','Cápsula','Gotas','Solução oral','Xarope','Injetável','Pomada / creme','Inalatório','Outro'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setD(()=>presentation=v??presentation)),
        TextFormField(controller:concentration,decoration:const InputDecoration(labelText:'Concentração (ex.: 500 mg, 20 mg/mL)')),
        DropdownButtonFormField<String>(value:productType,decoration:const InputDecoration(labelText:'Tipo de produto'),items:['Original','Genérico','Similar','Não informado'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setD(()=>productType=v??productType)),
        TextFormField(controller:physician,decoration:const InputDecoration(labelText:'Médico que prescreveu (opcional)')),
        TextFormField(controller:specialty,decoration:const InputDecoration(labelText:'Especialidade médica')),
        ListTile(contentPadding:EdgeInsets.zero,title:const Text('Data e hora da prescrição'),subtitle:Text('${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}/${date.year} ${date.hour.toString().padLeft(2,'0')}:${date.minute.toString().padLeft(2,'0')}'),trailing:const Icon(Icons.edit_calendar),onTap:() async {final d=await showDatePicker(context:ctx,initialDate:date,firstDate:DateTime(2000),lastDate:DateTime(2100));if(d==null)return;final t=await showTimePicker(context:ctx,initialTime:TimeOfDay.fromDateTime(date));if(t!=null)setD(()=>date=DateTime(d.year,d.month,d.day,t.hour,t.minute));}),
        Row(children:[Expanded(child:TextFormField(controller:amount,decoration:const InputDecoration(labelText:'Quantidade por dose'),keyboardType:TextInputType.number)),const SizedBox(width:8),Expanded(child:DropdownButtonFormField<String>(value:doseUnit,decoration:const InputDecoration(labelText:'Unidade'),items:['comprimido(s)','cápsula(s)','gota(s)','mL','jato(s)','aplicação(ões)'].map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setD(()=>doseUnit=v??doseUnit)))]),
        DropdownButtonFormField<int>(value:times,decoration:const InputDecoration(labelText:'Vezes ao dia'),items:List.generate(12,(i)=>i+1).map((v)=>DropdownMenuItem(value:v,child:Text('${v} vez(es) ao dia'))).toList(),onChanged:(v)=>setD(()=>times=v??times)),
        TextFormField(controller:duration,decoration:const InputDecoration(labelText:'Duração (dias; 0 se contínuo/não informado)'),keyboardType:TextInputType.number),
        Row(children:[Expanded(child:TextFormField(controller:quantity,decoration:const InputDecoration(labelText:'Quantidade dispensada'))),const SizedBox(width:8),Expanded(child:DropdownButtonFormField<String>(value:quantityUnit,decoration:const InputDecoration(labelText:'Unidade'),items:['caixa(s)','comprimido(s)','cápsula(s)','mL','frasco(s)','Outro'].map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setD(()=>quantityUnit=v??quantityUnit)))]),
        TextFormField(controller:instructions,decoration:const InputDecoration(labelText:'Orientações adicionais (conforme receita)'),maxLines:2),
        const SizedBox(height:8),
        const Text('Este registro é apenas um histórico da prescrição. Não substitui a receita, não calcula dose e não orienta iniciar, interromper ou alterar medicamentos.',style:TextStyle(fontSize:11,color:Colors.blueGrey)),
      ])))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:(){if(formKey.currentState!.validate())Navigator.pop(ctx,true);},child:const Text('Salvar'))],
    )));
    if(ok==true){
      final item=MedicationRecord(id:old?.id??'med_${DateTime.now().microsecondsSinceEpoch}',complaint:complaint.text.trim(),medicationName:name.text.trim(),presentation:presentation,concentration:concentration.text.trim(),productType:productType,physician:physician.text.trim(),specialty:specialty.text.trim(),prescribedAt:date,doseAmount:amount.text.trim(),doseUnit:doseUnit,timesPerDay:times,durationDays:int.tryParse(duration.text)??0,quantity:quantity.text.trim(),quantityUnit:quantityUnit,instructions:instructions.text.trim());
      if(old==null){records.add(item);}else{final i=records.indexWhere((r)=>r.id==old.id);if(i>=0)records[i]=item;}
      await _save();
    }
    for(final c in [complaint,name,concentration,physician,specialty,amount,duration,quantity,instructions]){c.dispose();}
  }
  Future<void> _delete(MedicationRecord r) async {
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Excluir histórico?'),content:Text('Excluir o registro de ${r.medicationName}?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Excluir'))]));
    if(yes==true){records.removeWhere((e)=>e.id==r.id);await _save();}
  }
  @override Widget build(BuildContext context){
    final q=search.text.trim().toLowerCase();
    final visible=records.where((r){
      final text='${r.medicationName} ${r.complaint} ${r.specialty} ${r.physician} ${r.concentration}'.toLowerCase();
      return (q.isEmpty||text.contains(q))&&(typeFilter=='Todos'||r.productType==typeFilter);
    }).toList();
    return Scaffold(
      appBar:AppBar(title:const Text('Histórico de medicamentos')),
      body:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(16),children:[
        const Text('Guarde o que foi prescrito em consultas anteriores. O registro não substitui a receita médica.',style:TextStyle(color:Colors.blueGrey)),
        const SizedBox(height:12),
        TextField(controller:search,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'Pesquisar medicamento, queixa, médico ou especialidade')),
        const SizedBox(height:8),
        DropdownButtonFormField<String>(value:typeFilter,decoration:const InputDecoration(labelText:'Filtrar por tipo'),items:['Todos','Original','Genérico','Similar','Não informado'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>typeFilter=v??'Todos')),
        const SizedBox(height:12),
        if(visible.isEmpty)const Padding(padding:EdgeInsets.all(24),child:Text('Nenhum registro encontrado. Toque em “Adicionar” para guardar uma prescrição.')),
        ...visible.map((r)=>Card(margin:const EdgeInsets.only(bottom:10),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Expanded(child:Text(r.medicationName,style:const TextStyle(fontSize:16,fontWeight:FontWeight.bold))),PopupMenuButton<String>(onSelected:(v){if(v=='edit')_edit(r);if(v=='delete')_delete(r);},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Editar')),PopupMenuItem(value:'delete',child:Text('Excluir'))])]),
          Text('${r.presentation}${r.concentration.isEmpty?'':' • ${r.concentration}'} • ${r.productType}',style:const TextStyle(color:Colors.teal)),
          const SizedBox(height:5),
          Text('Queixa/condição: ${r.complaint}'),
          Text('Dose registrada: ${r.doseAmount.isEmpty?'Não informada':r.doseAmount} ${r.doseUnit} • ${r.timesPerDay}x ao dia'),
          Text('Duração: ${r.durationDays>0?'${r.durationDays} dias':'Não informada/contínuo'} • Quantidade: ${r.quantity.isEmpty?'Não informada':r.quantity} ${r.quantityUnit}'),
          Text('Prescrito em: ${r.prescribedAt.day.toString().padLeft(2,'0')}/${r.prescribedAt.month.toString().padLeft(2,'0')}/${r.prescribedAt.year} às ${r.prescribedAt.hour.toString().padLeft(2,'0')}:${r.prescribedAt.minute.toString().padLeft(2,'0')}'),
          if(r.specialty.isNotEmpty||r.physician.isNotEmpty)Text('Profissional: ${[r.physician,r.specialty].where((e)=>e.isNotEmpty).join(' • ')}'),
          if(r.instructions.isNotEmpty)Text('Orientações anotadas: ${r.instructions}'),
        ])))),
      ]),
      floatingActionButton:FloatingActionButton.extended(onPressed:()=>_edit(),icon:const Icon(Icons.add),label:const Text('Adicionar')),
    );
  }
}
