import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppointmentState { planned, completed, missed }
class _Entry {
  final String id; String name,type,place,doctor; DateTime date; AppointmentState state;
  _Entry({required this.id,required this.name,required this.type,required this.place,required this.doctor,required this.date,required this.state});
  Map<String,dynamic> toJson()=>{'id':id,'name':name,'type':type,'place':place,'doctor':doctor,'date':date.toIso8601String(),'state':state.name};
  factory _Entry.fromJson(Map<String,dynamic> j)=>_Entry(id:j['id'],name:j['name'],type:j['type'],place:j['place']??'',doctor:j['doctor']??'',date:DateTime.parse(j['date']),state:AppointmentState.values.firstWhere((s)=>s.name==j['state'],orElse:()=>AppointmentState.planned));
}
class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});
  @override State<AgendaPage> createState()=>_AgendaPageState();
}
class _AgendaPageState extends State<AgendaPage> {
  static const _key='appointments_v1';
  final entries=< _Entry >[];
  bool loading=true;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {
    final prefs=await SharedPreferences.getInstance();final raw=prefs.getString(_key);
    if(raw!=null){try{entries.addAll((jsonDecode(raw) as List).map((e)=>_Entry.fromJson(Map<String,dynamic>.from(e))));}catch(_){}}
    if(mounted)setState(()=>loading=false);
  }
  Future<void> _save() async {final prefs=await SharedPreferences.getInstance();await prefs.setString(_key,jsonEncode(entries.map((e)=>e.toJson()).toList()));if(mounted)setState((){});}
  Future<void> _edit({_Entry? entry}) async {
    final name=TextEditingController(text:entry?.name??''),place=TextEditingController(text:entry?.place??''),doctor=TextEditingController(text:entry?.doctor??'');
    var type=entry?.type??'Consulta';var date=entry?.date??DateTime.now().add(const Duration(days:1));
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(
      title:Text(entry==null?'Novo compromisso':'Editar compromisso'),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:name,decoration:const InputDecoration(labelText:'Consulta, exame ou vacina')),
        TextField(controller:doctor,decoration:const InputDecoration(labelText:'Médico / profissional')),
        TextField(controller:place,decoration:const InputDecoration(labelText:'Local / laboratório')),
        DropdownButtonFormField<String>(initialValue:type,items:['Consulta','Exame','Vacina'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setD(()=>type=v??type)),
        TextButton.icon(onPressed:() async {final d=await showDatePicker(context:ctx,initialDate:date,firstDate:DateTime(1900),lastDate:DateTime(2100));if(d!=null)setD(()=>date=d);},icon:const Icon(Icons.calendar_today),label:Text('${date.day}/${date.month}/${date.year}')),
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Salvar'))],
    )));
    if(ok==true&&name.text.trim().isNotEmpty){
      if(entry==null){entries.add(_Entry(id:DateTime.now().microsecondsSinceEpoch.toString(),name:name.text.trim(),type:type,place:place.text.trim(),doctor:doctor.text.trim(),date:date,state:AppointmentState.planned));}
      else{entry.name=name.text.trim();entry.type=type;entry.place=place.text.trim();entry.doctor=doctor.text.trim();entry.date=date;}
      await _save();
    }
  }
  Future<void> _delete(_Entry e) async {
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Excluir compromisso?'),content:Text('Deseja excluir "${e.name}"?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Excluir'))]));
    if(yes==true){entries.removeWhere((x)=>x.id==e.id);await _save();}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    body:loading?const Center(child:CircularProgressIndicator()):entries.isEmpty?const Center(child:Text('Nenhum compromisso cadastrado.')):ListView(padding:const EdgeInsets.all(16),children:entries.map((e){
      final color=e.state==AppointmentState.completed?Colors.green:e.state==AppointmentState.missed?Colors.red:Colors.orange;
      final label=e.state==AppointmentState.completed?'Realizada':e.state==AppointmentState.missed?'Não realizada':'Agendada';
      return Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:Text(e.name,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))),PopupMenuButton<String>(onSelected:(v){if(v=='edit')_edit(entry:e);if(v=='delete')_delete(e);},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Editar')),PopupMenuItem(value:'delete',child:Text('Excluir'))])]),
        Text('${e.type} • ${e.doctor}',style:const TextStyle(color:Colors.blueGrey)),Text(e.place,style:const TextStyle(color:Colors.blueGrey)),
        const SizedBox(height:8),Row(children:[Icon(Icons.event,color:color,size:18),const SizedBox(width:6),Text('${e.date.day.toString().padLeft(2,'0')}/${e.date.month.toString().padLeft(2,'0')}/${e.date.year}'),const Spacer(),Text(label,style:TextStyle(color:color,fontWeight:FontWeight.bold))]),
        Align(alignment:Alignment.centerRight,child:Wrap(spacing:0,children:[
          TextButton(onPressed:()=>setState(()=>e.state=AppointmentState.planned).then((_)=>_save()),child:const Text('Pendente')),
          TextButton(onPressed:()=>setState(()=>e.state=AppointmentState.completed).then((_)=>_save()),child:const Text('Realizada')),
          TextButton(onPressed:()=>setState(()=>e.state=AppointmentState.missed).then((_)=>_save()),child:const Text('Não realizada')),
        ]))
      ]));
    }).toList()),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>_edit(),icon:const Icon(Icons.add),label:const Text('Adicionar')),
  );
}
