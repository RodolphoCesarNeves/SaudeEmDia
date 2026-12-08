import 'package:flutter/material.dart';
class PreventivePage extends StatelessWidget {
  const PreventivePage({super.key});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    Text('Prevenção e vacinas',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold)),
    const SizedBox(height:8),const Text('Acompanhe cuidados recomendados conforme idade, histórico e orientações oficiais.'),
    const SizedBox(height:16),
    const _Panel(icon:Icons.vaccines_rounded,title:'Calendário de vacinação',body:'Referência: Programa Nacional de Imunizações (PNI). A implementação completa incluirá doses, reforços, grupos especiais e versão do calendário.'),
    const SizedBox(height:10),
    const _Panel(icon:Icons.biotech_rounded,title:'Exames preventivos',body:'Protocolos versionados com faixa etária, população-alvo, fatores de risco, periodicidade e fonte clínica.'),
    const SizedBox(height:10),
    const _Panel(icon:Icons.medical_information_rounded,title:'Cuidados individualizados',body:'Não emitir diagnóstico nem indicar rastreamento de forma automática sem critérios. Recomendações precisam ser confirmadas por profissional de saúde.'),
  ]);
}
class _Panel extends StatelessWidget {
  final IconData icon;final String title,body;
  const _Panel({required this.icon,required this.title,required this.body});
  @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:const Color(0xFF087F8C),size:27),const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),const SizedBox(height:6),Text(body,style:const TextStyle(color:Colors.blueGrey))]))]));
}
