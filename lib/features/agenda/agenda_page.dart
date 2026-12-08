import 'package:flutter/material.dart';

enum AppointmentState { planned, completed, missed }
class _Entry { final String name, type, place, doctor; final DateTime date; AppointmentState state;
  _Entry(this.name,this.type,this.place,this.doctor,this.date,this.state);
}
class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});
  @override State<AgendaPage> createState() => _AgendaPageState();
}
class _AgendaPageState extends State<AgendaPage> {
  final entries = <_Entry>[];
  Future<void> add() async {
    final name = TextEditingController(), place = TextEditingController(), doctor = TextEditingController();
    var type = 'Consulta'; var date = DateTime.now().add(const Duration(days: 1));
    final saved = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx,setDialog)=>AlertDialog(
      title: const Text('Novo compromisso'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller:name, decoration:const InputDecoration(labelText:'Consulta, exame ou vacina')),
        TextField(controller:doctor, decoration:const InputDecoration(labelText:'Médico / profissional')),
        TextField(controller:place, decoration:const InputDecoration(labelText:'Local / laboratório')),
        DropdownButtonFormField(value:type, items:['Consulta','Exame','Vacina'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(), onChanged:(v)=>setDialog(()=>type=v ?? 'Consulta')),
        TextButton.icon(onPressed:() async { final d=await showDatePicker(context:ctx,initialDate:date,firstDate:DateTime.now().subtract(const Duration(days:365)),lastDate:DateTime.now().add(const Duration(days:3650))); if(d!=null)setDialog(()=>date=d); }, icon:const Icon(Icons.calendar_today), label:Text('${date.day}/${date.month}/${date.year}')),
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Salvar'))],
    )));
    if(saved==true && name.text.trim().isNotEmpty) setState(()=>entries.add(_Entry(name.text.trim(),type,place.text.trim(),doctor.text.trim(),date,AppointmentState.planned)));
  }
  @override Widget build(BuildContext context) => Scaffold(
    body: entries.isEmpty ? const Center(child:Text('Nenhum compromisso cadastrado.')) : ListView(padding:const EdgeInsets.all(16),children:entries.map((e) {
      final color=e.state==AppointmentState.completed?Colors.green:e.state==AppointmentState.missed?Colors.red:Colors.amber;
      return Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18)),child: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:Text(e.name,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))),PopupMenuButton<AppointmentState>(onSelected:(v)=>setState(()=>e.state=v),itemBuilder:(_)=>const [PopupMenuItem(value:AppointmentState.planned,child:Text('Pendente / agendada')),PopupMenuItem(value:AppointmentState.completed,child:Text('Realizada')),PopupMenuItem(value:AppointmentState.missed,child:Text('Não realizada'))])]),
        Text('${e.type} • ${e.doctor}',style:const TextStyle(color:Colors.blueGrey)),Text(e.place,style:const TextStyle(color:Colors.blueGrey)),
        const SizedBox(height:8),Row(children:[Icon(Icons.event,color:color,size:18),const SizedBox(width:6),Text('${e.date.day.toString().padLeft(2,'0')}/${e.date.month.toString().padLeft(2,'0')}/${e.date.year}'),const Spacer(),Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),decoration:BoxDecoration(color:color.withOpacity(.12),borderRadius:BorderRadius.circular(20)),child:Text(e.state.name=='completed'?'Realizada':e.state.name=='missed'?'Não realizada':'Agendada',style:TextStyle(color:color,fontWeight:FontWeight.bold)))])
      ]));
    }).toList()),
    floatingActionButton:FloatingActionButton.extended(onPressed:add,icon:const Icon(Icons.add),label:const Text('Adicionar')),
  );
}
