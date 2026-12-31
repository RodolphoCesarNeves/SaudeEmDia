import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/preventive_profile.dart';
import '../../domain/preventive_record.dart';
import '../../services/preventive_repository.dart';
import '../../services/preventive_rules.dart';
import '../../services/places_suggestion_service.dart';
import '../../services/health_plan_directory.dart';

class PreventivePage extends StatefulWidget {
  const PreventivePage({super.key});
  @override State<PreventivePage> createState()=>_PreventivePageState();
}
class _PreventivePageState extends State<PreventivePage> {
  final repo=PreventiveRepository();
  PreventiveProfile? profile;
  List<PreventiveRecord> records=[];
  final deletedIds=<String>{};
  bool loading=true;
  int selectedYear=DateTime.now().year;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {
    final p=await repo.loadProfile(); final saved=await repo.loadRecords(); final deleted=await repo.loadDeletedIds();
    deletedIds.addAll(deleted);
    if(!mounted)return;
    setState(()=>profile=p);
    if(p!=null){_reconcile(p,saved); await repo.saveRecords(records);} else {records=saved;}
    if(mounted)setState(()=>loading=false);
  }
  void _reconcile(PreventiveProfile p,List<PreventiveRecord> current){
    final generated=PreventiveRules.generate(p).where((r)=>!deletedIds.contains(r.id));
    final generatedById={for(final r in generated)r.id:r};
    final kept=current.where((r)=>!r.generated || generatedById.containsKey(r.id)).toList();
    final keptIds=kept.map((r)=>r.id).toSet();
    for(final r in generated){if(!keptIds.contains(r.id))kept.add(r);}
    records=kept..sort((a,b)=>a.dueDate.compareTo(b.dueDate));
  }
  Future<void> _save() async {await repo.saveRecords(records);if(mounted)setState((){});}
  Future<void> _editProfile() async {
    final current=profile;
    var birth=current?.birthDate??DateTime(1990,1,1);
    var sex=current?.sex??'Feminino';
    var cervix=current?.hasCervix??true, prostate=current?.hasProstate??false;
    var colorectal=current?.firstDegreeColorectalHistory??false, prostateFamily=current?.firstDegreeProstateHistory??false;
    var breastFamily=current?.firstDegreeBreastOvarianHistory??false, skin=current?.highRiskSkin??false;
    var renal=current?.hasRenalEctasia??false, personalCancer=current?.personalCancerHistory??false;
    var familyCancer=current?.firstDegreeCancerHistory??false, familyKidney=current?.firstDegreeKidneyDiseaseHistory??false;
    var personalCancerType=current?.personalCancerType??'', familyCancerType=current?.familyCancerType??'';
    var hasKeratoconus=current?.hasKeratoconus??false;
    var keratoconusProgression=current?.keratoconusProgression??false;
    var ocularAllergy=current?.ocularAllergy??false, eyeRubbing=current?.eyeRubbing??false;
    var keratoconusEye=current?.keratoconusEye??'Não informado';
    var keratoconusLastReview=current?.keratoconusLastReview;
    var cancerSite=current?.personalCancerSite??'', cancerStage=current?.personalCancerStage??'';
    var cancerDiagnosisYear=current?.personalCancerDiagnosisYear;
    var cancerLastFollowup=current?.personalCancerLastFollowup;
    var cancerFollowupMonths=current?.personalCancerFollowupMonths;
    var cancerTreatment=current?.undergoingCancerTreatment??false;
    var cancerStatus=current?.personalCancerStatus??(cancerTreatment?'Em tratamento':'Já tratado / em acompanhamento');
    var immunosuppressed=current?.immunosuppressed??false;
    var lastCovidVaccine=current?.lastCovidVaccine, lastInfluenzaVaccine=current?.lastInfluenzaVaccine;
    var mentalConditions=(current?.mentalHealthConditions??const <String>[]).toSet();
    var mentalLastReview=current?.mentalHealthLastReview;
    var mentalFollowupMonths=current?.mentalHealthFollowupMonths;
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(
      title:const Text('Perfil preventivo'),
      content:SizedBox(width:420,child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        ListTile(contentPadding:EdgeInsets.zero,title:const Text('Data de nascimento (idade calculada automaticamente)'),subtitle:Text('${birth.day.toString().padLeft(2,'0')}/${birth.month.toString().padLeft(2,'0')}/${birth.year}'),trailing:const Icon(Icons.calendar_month),onTap:() async {final d=await showDatePicker(context:ctx,initialDate:birth,firstDate:DateTime(1900),lastDate:DateTime.now());if(d!=null)setD(()=>birth=d);}),
        DropdownButtonFormField<String>(initialValue:sex,decoration:const InputDecoration(labelText:'Sexo'),items:['Feminino','Masculino','Intersexo','Prefiro não informar'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setD((){sex=v??sex;if(sex=='Masculino'){prostate=true;cervix=false;}else if(sex=='Feminino'){cervix=true;prostate=false;}})),
        const SizedBox(height:8),const Align(alignment:Alignment.centerLeft,child:Text('Características relevantes para protocolos',style:TextStyle(fontWeight:FontWeight.bold))),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Possuo colo do útero'),value:cervix,onChanged:(v)=>setD(() { cervix=v; if(v) prostate=false; })),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Possuo próstata'),value:prostate,onChanged:(v)=>setD(() { prostate=v; if(v) cervix=false; })),
        const Divider(),const Align(alignment:Alignment.centerLeft,child:Text('Histórico e fatores de risco (opcional)',style:TextStyle(fontWeight:FontWeight.bold))),
        CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Câncer colorretal em familiar de 1º grau'),value:colorectal,onChanged:(v)=>setD(()=>colorectal=v??false)),
        CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Câncer de próstata em pai ou irmão'),value:prostateFamily,onChanged:(v)=>setD(()=>prostateFamily=v??false)),
        CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Câncer de mama/ovário em familiar de 1º grau'),value:breastFamily,onChanged:(v)=>setD(()=>breastFamily=v??false)),
        CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Ectasia renal ou outra alteração estrutural dos rins'),value:renal,onChanged:(v)=>setD(()=>renal=v??false)),
        CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Já tive câncer'),value:personalCancer,onChanged:(v)=>setD(()=>personalCancer=v??false)),
        if(personalCancer) ...[
          TextFormField(initialValue:personalCancerType,decoration:const InputDecoration(labelText:'Tipo de câncer (opcional)'),onChanged:(v)=>personalCancerType=v),
          DropdownButtonFormField<String>(initialValue:cancerSite.isEmpty?null:cancerSite,decoration:const InputDecoration(labelText:'Localização do câncer'),hint:const Text('Selecione o local'),items:['Mama','Próstata','Colorretal','Pele','Pulmão','Colo do útero','Rim','Bexiga','Tireoide','Estômago','Outro'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setD(()=>cancerSite=v??'')),
          TextFormField(initialValue:cancerStage,decoration:const InputDecoration(labelText:'Estágio, se conhecido'),onChanged:(v)=>cancerStage=v),
          TextFormField(initialValue:cancerDiagnosisYear?.toString()??'',keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Ano do diagnóstico'),onChanged:(v)=>cancerDiagnosisYear=int.tryParse(v)),
          DropdownButtonFormField<String>(value:cancerStatus, isExpanded:true, decoration:const InputDecoration(labelText:'Situação atual do câncer'), items:['Em tratamento','Já tratado / em acompanhamento'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(), onChanged:(v)=>setD((){cancerStatus=v??cancerStatus;cancerTreatment=cancerStatus=='Em tratamento';})),
          CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Tenho imunossupressão'),value:immunosuppressed,onChanged:(v)=>setD(()=>immunosuppressed=v??false)),
          ListTile(contentPadding:EdgeInsets.zero,title:const Text('Última dose de COVID-19'),subtitle:Text(lastCovidVaccine==null?'Não informada':'${lastCovidVaccine!.day}/${lastCovidVaccine!.month}/${lastCovidVaccine!.year}'),trailing:const Icon(Icons.event),onTap:() async {final d=await showDatePicker(context:ctx,initialDate:lastCovidVaccine??DateTime.now(),firstDate:DateTime(2020),lastDate:DateTime.now());if(d!=null)setD(()=>lastCovidVaccine=d);}),
          ListTile(contentPadding:EdgeInsets.zero,title:const Text('Última dose de influenza'),subtitle:Text(lastInfluenzaVaccine==null?'Não informada':'${lastInfluenzaVaccine!.day}/${lastInfluenzaVaccine!.month}/${lastInfluenzaVaccine!.year}'),trailing:const Icon(Icons.event),onTap:() async {final d=await showDatePicker(context:ctx,initialDate:lastInfluenzaVaccine??DateTime.now(),firstDate:DateTime(2000),lastDate:DateTime.now());if(d!=null)setD(()=>lastInfluenzaVaccine=d);}),
          ListTile(contentPadding:EdgeInsets.zero,title:const Text('Data da última consulta oncológica'),subtitle:Text(cancerLastFollowup==null?'Não informada':'${cancerLastFollowup!.day}/${cancerLastFollowup!.month}/${cancerLastFollowup!.year}'),trailing:const Icon(Icons.event),onTap:() async {final d=await showDatePicker(context:ctx,initialDate:cancerLastFollowup??DateTime.now(),firstDate:DateTime(1980),lastDate:DateTime.now());if(d!=null)setD(()=>cancerLastFollowup=d);}),
          DropdownButtonFormField<int>(initialValue:cancerFollowupMonths,decoration:const InputDecoration(labelText:'Intervalo definido pelo oncologista'),hint:const Text('Não informado'),items:[3,6,12,24].map((v)=>DropdownMenuItem(value:v,child:Text('$v meses'))).toList(),onChanged:(v)=>setD(()=>cancerFollowupMonths=v)),
          const Text('O aplicativo só agenda esse intervalo se ele tiver sido definido pela equipe assistente. Não escolhe exames oncológicos automaticamente.',style:TextStyle(fontSize:11,color:Colors.blueGrey)),
        ],
        CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Câncer em familiar de primeiro grau'),value:familyCancer,onChanged:(v)=>setD(()=>familyCancer=v??false)),
        if(familyCancer) TextField(decoration:const InputDecoration(labelText:'Tipo de câncer e parentesco (opcional)'),controller:TextEditingController(text:familyCancerType)..selection=TextSelection.collapsed(offset:familyCancerType.length),onChanged:(v)=>familyCancerType=v),
        CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Doença renal crônica em familiar de primeiro grau'),value:familyKidney,onChanged:(v)=>setD(()=>familyKidney=v??false)),
        CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Tenho ceratocone diagnosticado'),value:hasKeratoconus,onChanged:(v)=>setD(()=>hasKeratoconus=v??false)),
        if(hasKeratoconus) ...[
          DropdownButtonFormField<String>(initialValue:keratoconusEye,decoration:const InputDecoration(labelText:'Olho afetado'),items:['Direito','Esquerdo','Ambos','Não informado'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setD(()=>keratoconusEye=v??keratoconusEye)),
          CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Progressão documentada pelo oftalmologista'),value:keratoconusProgression,onChanged:(v)=>setD(()=>keratoconusProgression=v??false)),
          CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Alergia ocular'),value:ocularAllergy,onChanged:(v)=>setD(()=>ocularAllergy=v??false)),
          CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Hábito de coçar os olhos'),value:eyeRubbing,onChanged:(v)=>setD(()=>eyeRubbing=v??false)),
          ListTile(contentPadding:EdgeInsets.zero,title:const Text('Data da última avaliação oftalmológica'),subtitle:Text(keratoconusLastReview==null?'Não informada':'${keratoconusLastReview!.day}/${keratoconusLastReview!.month}/${keratoconusLastReview!.year}'),trailing:const Icon(Icons.event),onTap:() async {final d=await showDatePicker(context:ctx,initialDate:keratoconusLastReview??DateTime.now(),firstDate:DateTime(1980),lastDate:DateTime.now());if(d!=null)setD(()=>keratoconusLastReview=d);}),
        ],
        const Divider(),
        const Align(alignment:Alignment.centerLeft,child:Text('Saúde mental (opcional)',style:TextStyle(fontWeight:FontWeight.bold))),
        const Text('Registre condições já diagnosticadas ou informadas por profissional. O aplicativo não faz diagnóstico.',style:TextStyle(fontSize:11,color:Colors.blueGrey)),
        ...['Ansiedade','Depressão','TDAH','Transtorno bipolar','Outro transtorno de saúde mental'].map((condition)=>CheckboxListTile(contentPadding:EdgeInsets.zero,title:Text(condition),value:mentalConditions.contains(condition),onChanged:(v)=>setD(()=>v==true?mentalConditions.add(condition):mentalConditions.remove(condition)))),
        if(mentalConditions.isNotEmpty) ...[
          ListTile(contentPadding:EdgeInsets.zero,title:const Text('Última consulta de acompanhamento'),subtitle:Text(mentalLastReview==null?'Não informada':'${mentalLastReview!.day}/${mentalLastReview!.month}/${mentalLastReview!.year}'),trailing:const Icon(Icons.event),onTap:() async {final d=await showDatePicker(context:ctx,initialDate:mentalLastReview??DateTime.now(),firstDate:DateTime(1980),lastDate:DateTime.now());if(d!=null)setD(()=>mentalLastReview=d);}),
          DropdownButtonFormField<int>(value:mentalFollowupMonths,decoration:const InputDecoration(labelText:'Intervalo de acompanhamento definido pelo profissional'),hint:const Text('Não informado — sem pré-agendamento'),items:[1,2,3,4,6,12].map((v)=>DropdownMenuItem(value:v,child:Text('${v} mês(es)'))).toList(),onChanged:(v)=>setD(()=>mentalFollowupMonths=v)),
          const Text('O pré-agendamento só será criado quando você informar o intervalo definido pelo profissional que acompanha o paciente.',style:TextStyle(fontSize:11,color:Colors.blueGrey)),
        ],

        CheckboxListTile(contentPadding:EdgeInsets.zero,title:const Text('Risco aumentado de câncer de pele'),value:skin,onChanged:(v)=>setD(()=>skin=v??false)),
      ]))),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Salvar perfil'))],
    )));
    if(ok!=true)return;
    final p=PreventiveProfile(birthDate:birth,sex:sex,hasCervix:cervix,hasProstate:prostate,
      firstDegreeColorectalHistory:colorectal,firstDegreeProstateHistory:prostateFamily,
      firstDegreeBreastOvarianHistory:breastFamily,highRiskSkin:skin,hasRenalEctasia:renal,personalCancerHistory:personalCancer,firstDegreeCancerHistory:familyCancer,firstDegreeKidneyDiseaseHistory:familyKidney,personalCancerType:personalCancerType,familyCancerType:familyCancerType,hasKeratoconus:hasKeratoconus,keratoconusProgression:keratoconusProgression,ocularAllergy:ocularAllergy,eyeRubbing:eyeRubbing,keratoconusEye:keratoconusEye,keratoconusLastReview:keratoconusLastReview,personalCancerSite:cancerSite,personalCancerStage:cancerStage,personalCancerDiagnosisYear:cancerDiagnosisYear,personalCancerLastFollowup:cancerLastFollowup,personalCancerFollowupMonths:cancerFollowupMonths,undergoingCancerTreatment:cancerTreatment,personalCancerStatus:cancerStatus,immunosuppressed:immunosuppressed,lastCovidVaccine:lastCovidVaccine,lastInfluenzaVaccine:lastInfluenzaVaccine,mentalHealthConditions:mentalConditions.toList(),mentalHealthLastReview:mentalLastReview,mentalHealthFollowupMonths:mentalFollowupMonths);
    await repo.saveProfile(p);
    // Preserve status, date and user edits for records already generated.
    _reconcile(p,records);
    profile=p;await _save();
  }
  DateTime _nextRecurrence(DateTime date, int interval, String unit) {
    if (unit == 'dias') return date.add(Duration(days: interval));
    if (unit == 'anos') {
      final year = date.year + interval;
      final day = date.day.clamp(1, DateTime(year, date.month + 1, 0).day).toInt();
      return DateTime(year, date.month, day, date.hour, date.minute);
    }
    final monthIndex = date.year * 12 + date.month - 1 + interval;
    final year = monthIndex ~/ 12;
    final month = monthIndex % 12 + 1;
    final day = date.day.clamp(1, DateTime(year, month + 1, 0).day).toInt();
    return DateTime(year, month, day, date.hour, date.minute);
  }

  Future<void> _changeStatus(PreventiveRecord r,PreventiveStatus s) async {
    final i=records.indexWhere((x)=>x.id==r.id);if(i<0)return;
    records[i]=r.copyWith(status:s);
    if(s==PreventiveStatus.completed && r.repeatInterval>0) {
      final nextDate=_nextRecurrence(r.dueDate,r.repeatInterval,r.repeatUnit);
      final nextId='${r.id}_next_${nextDate.year}_${nextDate.month}_${nextDate.day}';
      final exists=records.any((item)=>item.id==nextId);
      if(!exists) {
        records.add(PreventiveRecord(
          id:nextId,
          title:r.title, category:r.category, guidance:r.guidance,
          source:r.source, year:nextDate.year, dueDate:nextDate,
          location:r.location, professional:r.professional,
          specialty:r.specialty, acceptedHealthPlans:r.acceptedHealthPlans,
          generated:false, repeatInterval:r.repeatInterval, repeatUnit:r.repeatUnit,
        ));
      }
    }
    await _save();
  }
  Future<void> _delete(PreventiveRecord r) async {
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Excluir registro?'),content:Text('Deseja excluir "${r.title}"?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Excluir'))]));
    if(yes==true){records.removeWhere((x)=>x.id==r.id);if(r.generated){deletedIds.add(r.id);await repo.saveDeletedIds(deletedIds);}await _save();}
  }
  Future<void> _edit(PreventiveRecord r) async {
    final title=TextEditingController(text:r.title), guidance=TextEditingController(text:r.guidance), place=TextEditingController(text:r.location??''), professional=TextEditingController(text:r.professional??'');
    var date=DateTime(r.dueDate.year,r.dueDate.month,r.dueDate.day);
    var time=TimeOfDay.fromDateTime(r.dueDate);
    var repeatInterval=r.repeatInterval;
    var repeatUnit=r.repeatUnit;
    final acceptedPlans=r.acceptedHealthPlans.toSet();
    var placeSuggestions=<PlaceSuggestion>[];
    var placeSearchGeneration=0;
    Future<void> searchPlaces(String value, void Function(void Function()) setD) async {
      final generation=++placeSearchGeneration;
      if(value.trim().length<3){setD(()=>placeSuggestions=[]);return;}
      try { final found=await PlacesSuggestionService().suggest(value); if(generation==placeSearchGeneration)setD(()=>placeSuggestions=found); } catch (_) { if(generation==placeSearchGeneration)setD(()=>placeSuggestions=[]); }
    }
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(title:const Text('Editar registro'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:title,decoration:const InputDecoration(labelText:'Exame ou consulta')),
      TextField(controller:guidance,decoration:const InputDecoration(labelText:'Orientação'),maxLines:3),
      TextField(controller:professional,decoration:const InputDecoration(labelText:'Profissional / médico')),
      TextField(controller:place,decoration:const InputDecoration(labelText:'Local',prefixIcon:Icon(Icons.place_outlined)),onChanged:(value)=>searchPlaces(value,setD)),
       if(placeSuggestions.isNotEmpty) SizedBox(height:150,child:ListView.builder(shrinkWrap:true,itemCount:placeSuggestions.length,itemBuilder:(context,index){final item=placeSuggestions[index];return ListTile(dense:true,leading:const Icon(Icons.location_on_outlined),title:Text(item.name.isEmpty?item.displayName.split(',').first:item.name,maxLines:1,overflow:TextOverflow.ellipsis),subtitle:Text(item.displayName,maxLines:2,overflow:TextOverflow.ellipsis),onTap:(){place.text=item.displayName;setD(()=>placeSuggestions=[]);});})),
       const Align(alignment:Alignment.centerLeft,child:Text('Planos de saúde aceitos (opcional)',style:TextStyle(fontWeight:FontWeight.w600))),
       ...['Unimed','Bradesco Saúde','SulAmérica','Amil','Hapvida','NotreDame Intermédica','CASSI','GEAP','Particular / sem convênio'].map((plan)=>CheckboxListTile(contentPadding:EdgeInsets.zero,dense:true,title:Text(plan),value:acceptedPlans.contains(plan),onChanged:(value)=>setD(()=>value==true?acceptedPlans.add(plan):acceptedPlans.remove(plan)))),

      const Divider(),
      StatefulBuilder(builder:(context,setRepeat)=>Column(children:[
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Repetir este registro'),subtitle:const Text('Criar a próxima ocorrência ao marcar como realizado.'),value:repeatInterval>0,onChanged:(v)=>setRepeat(()=>repeatInterval=v?(repeatInterval>0?repeatInterval:1):0)),
        if(repeatInterval>0) Row(children:[
          SizedBox(width:85,child:TextFormField(initialValue:'$repeatInterval',keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'A cada'),onChanged:(v)=>repeatInterval=(int.tryParse(v)??1).clamp(1,999).toInt())),
          const SizedBox(width:12),Expanded(child:DropdownButtonFormField<String>(initialValue:repeatUnit,decoration:const InputDecoration(labelText:'Intervalo'),items:const [DropdownMenuItem(value:'dias',child:Text('Dias')),DropdownMenuItem(value:'meses',child:Text('Meses')),DropdownMenuItem(value:'anos',child:Text('Anos'))],onChanged:(v)=>setRepeat(()=>repeatUnit=v??repeatUnit))),
        ]),
      ])),
      TextButton.icon(onPressed:() async {final d=await showDatePicker(context:ctx,initialDate:date,firstDate:DateTime(2000),lastDate:DateTime(2100));if(d!=null)setD(()=>date=DateTime(d.year,d.month,d.day));},icon:const Icon(Icons.event),label:Text('${date.day}/${date.month}/${date.year}')),
       TextButton.icon(onPressed:() async {final picked=await showTimePicker(context:ctx,initialTime:time);if(picked!=null)setD(()=>time=picked);},icon:const Icon(Icons.schedule),label:Text('Horário: ${time.format(ctx)}')),
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Salvar'))])));
    if(ok==true){final i=records.indexWhere((x)=>x.id==r.id);records[i]=r.copyWith(title:title.text,guidance:guidance.text,dueDate:DateTime(date.year,date.month,date.day,time.hour,time.minute),location:place.text,professional:professional.text,acceptedHealthPlans:acceptedPlans.toList(),repeatInterval:repeatInterval,repeatUnit:repeatUnit);await HealthPlanDirectory().saveEntry(name:title.text,location:place.text,acceptedHealthPlans:acceptedPlans.toList(),professional:professional.text,specialty:r.specialty);await _save();}
  }
  Future<void> _addManual() async {
    final title=TextEditingController();
    final guidance=TextEditingController();
    final place=TextEditingController();
    final professional=TextEditingController();
    var date=DateTime(selectedYear,DateTime.now().month,DateTime.now().day);
    var time=const TimeOfDay(hour:9,minute:0);
    var category='Exame';
    var repeatInterval=0;
    var repeatUnit='meses';
    final acceptedPlans=<String>{};
    var placeSuggestions=<PlaceSuggestion>[];
    var placeSearchGeneration=0;

    Future<void> searchPlaces(String value, void Function(void Function()) setD) async {
      final generation=++placeSearchGeneration;
      if(value.trim().length<3){setD(()=>placeSuggestions=[]);return;}
      try {
        final found=await PlacesSuggestionService().suggest(value);
        if(generation==placeSearchGeneration)setD(()=>placeSuggestions=found);
      } catch (_) {
        if(generation==placeSearchGeneration)setD(()=>placeSuggestions=[]);
      }
    }

    final ok=await showDialog<bool>(
      context:context,
      builder:(ctx)=>StatefulBuilder(
        builder:(ctx,setD)=>AlertDialog(
          title:const Text('Novo exame ou consulta'),
          content:SingleChildScrollView(
            child:Column(mainAxisSize:MainAxisSize.min,children:[
              TextField(controller:title,decoration:InputDecoration(labelText:category=='Vacina'?'Nome da vacina':'Nome')),
              DropdownButtonFormField<String>(
                initialValue:category,
                items:['Exame','Consulta','Vacina'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
                onChanged:(v)=>setD(()=>category=v??category),
              ),
              TextField(controller:guidance,decoration:const InputDecoration(labelText:'Observações'),maxLines:2),
              TextField(controller:professional,decoration:const InputDecoration(labelText:'Médico / profissional')),
              TextField(
                controller:place,
                decoration:const InputDecoration(labelText:'Local / estabelecimento',prefixIcon:Icon(Icons.place_outlined)),
                onChanged:(value)=>searchPlaces(value,setD),
              ),
              if(placeSuggestions.isNotEmpty)
                SizedBox(
                  height:150,
                  child:ListView.builder(
                    shrinkWrap:true,
                    itemCount:placeSuggestions.length,
                    itemBuilder:(context,index){
                      final item=placeSuggestions[index];
                      return ListTile(
                        dense:true,
                        leading:const Icon(Icons.location_on_outlined),
                        title:Text(item.name.isEmpty?item.displayName.split(',').first:item.name,maxLines:1,overflow:TextOverflow.ellipsis),
                        subtitle:Text(item.displayName,maxLines:2,overflow:TextOverflow.ellipsis),
                        onTap:(){place.text=item.displayName;setD(()=>placeSuggestions=[]);},
                      );
                    },
                  ),
                ),
              const Align(alignment:Alignment.centerLeft,child:Text('Planos de saúde aceitos (opcional)',style:TextStyle(fontWeight:FontWeight.w600))),
              ...['Unimed','Bradesco Saúde','SulAmérica','Amil','Hapvida','NotreDame Intermédica','CASSI','GEAP','Particular / sem convênio'].map(
                (plan)=>CheckboxListTile(
                  contentPadding:EdgeInsets.zero,
                  dense:true,
                  title:Text(plan),
                  value:acceptedPlans.contains(plan),
                  onChanged:(value)=>setD(()=>value==true?acceptedPlans.add(plan):acceptedPlans.remove(plan)),
                ),
              ),
              const Divider(),
              SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Repetir este registro'),subtitle:const Text('Criar a próxima ocorrência ao marcar como realizado.'),value:repeatInterval>0,onChanged:(v)=>setD(()=>repeatInterval=v?(repeatInterval>0?repeatInterval:1):0)),
              if(repeatInterval>0) Row(children:[
                SizedBox(width:85,child:TextFormField(initialValue:'1',keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'A cada'),onChanged:(v)=>repeatInterval=(int.tryParse(v)??1).clamp(1,999).toInt())),
                const SizedBox(width:12),Expanded(child:DropdownButtonFormField<String>(initialValue:repeatUnit,decoration:const InputDecoration(labelText:'Intervalo'),items:const [DropdownMenuItem(value:'dias',child:Text('Dias')),DropdownMenuItem(value:'meses',child:Text('Meses')),DropdownMenuItem(value:'anos',child:Text('Anos'))],onChanged:(v)=>setD(()=>repeatUnit=v??repeatUnit))),
              ]),
              TextButton.icon(
                onPressed:() async {
                  final d=await showDatePicker(context:ctx,initialDate:date,firstDate:DateTime(2000),lastDate:DateTime(2100));
                  if(d!=null)setD(()=>date=DateTime(d.year,d.month,d.day));
                },
                icon:const Icon(Icons.event),
                label:Text('${date.day}/${date.month}/${date.year}'),
              ),
              TextButton.icon(
                onPressed:() async {
                  final picked=await showTimePicker(context:ctx,initialTime:time);
                  if(picked!=null)setD(()=>time=picked);
                },
                icon:const Icon(Icons.schedule),
                label:Text('Horário: ${time.format(ctx)}'),
              ),
            ]),
          ),
          actions:[
            TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),
            FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Adicionar')),
          ],
        ),
      ),
    );

    if(ok==true && title.text.trim().isNotEmpty){
      records.add(PreventiveRecord(
        id:'manual_${DateTime.now().microsecondsSinceEpoch}',
        title:title.text.trim(),
        category:category,
        guidance:guidance.text,
        source:'Registro pessoal',
        year:date.year,
        dueDate:DateTime(date.year,date.month,date.day,time.hour,time.minute),
        location:place.text,
        professional:professional.text,
        acceptedHealthPlans:acceptedPlans.toList(),
        generated:false,
        repeatInterval:repeatInterval,
        repeatUnit:repeatUnit,
      ));
      await HealthPlanDirectory().saveEntry(
        name:title.text,
        location:place.text,
        acceptedHealthPlans:acceptedPlans.toList(),
        professional:professional.text,
      );
      await _save();
    }
  }
  @override Widget build(BuildContext context){
    if(loading)return const Center(child:CircularProgressIndicator());
    final yearRecords=records.where((r)=>r.year==selectedYear).toList()..sort((a,b)=>a.dueDate.compareTo(b.dueDate));
    return Scaffold(body:ListView(padding:const EdgeInsets.fromLTRB(18,18,18,28),children:[
      Row(children:[Expanded(child:Text('Prevenção e exames',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.bold))),IconButton(onPressed:_editProfile,icon:const Icon(Icons.tune_rounded),tooltip:'Editar perfil')]),
      const Text('Planejamento anual baseado no seu perfil. Confirme cada recomendação com um profissional de saúde.',style:TextStyle(color:Colors.blueGrey)),
      const SizedBox(height:14),
      Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18)),child:profile==null?Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Configure seu perfil para gerar o calendário preventivo.'),const SizedBox(height:10),FilledButton.icon(onPressed:_editProfile,icon:const Icon(Icons.person_add_alt_1),label:const Text('Informar idade e sexo'))]):Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[const CircleAvatar(child:Icon(Icons.person)),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${profile!.age} anos • ${profile!.sex}',style:const TextStyle(fontWeight:FontWeight.bold)),Text('Nascimento: ${profile!.birthDate.day}/${profile!.birthDate.month}/${profile!.birthDate.year}',style:const TextStyle(color:Colors.blueGrey,fontSize:12)),
          if(profile!.mentalHealthConditions.isNotEmpty) Text('Saúde mental: ${profile!.mentalHealthConditions.join(', ')}',style:const TextStyle(color:Colors.blueGrey,fontSize:12))])),TextButton(onPressed:_editProfile,child:const Text('Alterar'))]),
        const SizedBox(height:8),const Text('O perfil fica salvo neste aparelho e só muda quando você o editar.',style:TextStyle(fontSize:12,color:Colors.blueGrey))
      ])),
      const SizedBox(height:18),
      Row(children:[
        Expanded(child:Text('Registros por ano',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold))),
        IconButton(onPressed:_addManual,icon:const Icon(Icons.add_circle_outline),tooltip:'Adicionar registro'),
      ]),
      Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Row(children:[
        IconButton(onPressed:()=>setState(()=>selectedYear--),icon:const Icon(Icons.chevron_left),tooltip:'Ano anterior'),
        Expanded(child:Column(children:[
          Text('$selectedYear',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold)),
          if(profile!=null) Text('Idade que completará no ano: ${selectedYear-profile!.birthDate.year} anos',style:const TextStyle(fontSize:12,color:Colors.blueGrey)),
        ])),
        IconButton(onPressed:()=>setState(()=>selectedYear++),icon:const Icon(Icons.chevron_right),tooltip:'Próximo ano'),
        TextButton(onPressed:()=>setState(()=>selectedYear=DateTime.now().year),child:const Text('Hoje')),
      ])),
      const SizedBox(height:12),
      if(yearRecords.isEmpty)Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18)),child:const Text('Nenhum registro para este ano. Configure seu perfil ou adicione um exame/consulta.')),
      ...yearRecords.map(_recordCard),
      const SizedBox(height:16),
      const Text('Importante: estes itens são lembretes informativos, não prescrições. A idade/sexo não bastam para definir todos os exames. Sintomas, histórico, órgãos presentes, resultados anteriores e fatores de risco mudam a indicação. As regras precisam ser revistas quando as diretrizes oficiais forem atualizadas.',style:TextStyle(fontSize:12,color:Colors.blueGrey)),
    ]),floatingActionButton:FloatingActionButton.extended(onPressed:_addManual,icon:const Icon(Icons.add),label:const Text('Adicionar')));
  }
  Future<void> _schedulePreventiveRecord(PreventiveRecord r) async {
    final now=DateTime.now();
    final initial= r.dueDate.isBefore(DateTime(now.year,now.month,now.day))
        ? DateTime(now.year,now.month,now.day) : r.dueDate;
    final date=await showDatePicker(context:context,initialDate:initial,firstDate:DateTime(now.year,now.month,now.day),lastDate:DateTime(2100),helpText:'Agendar prevenção');
    if(date==null || !mounted)return;
    final time=await showTimePicker(context:context,initialTime:TimeOfDay.fromDateTime(r.dueDate));
    if(time==null || !mounted)return;
    final scheduled=DateTime(date.year,date.month,date.day,time.hour,time.minute);
    final prefs=await SharedPreferences.getInstance();
    final raw=prefs.getString('appointments_v1');
    final appointments=<Map<String,dynamic>>[];
    if(raw!=null){try{final decoded=jsonDecode(raw);if(decoded is List){appointments.addAll(decoded.whereType<Map>().map((e)=>Map<String,dynamic>.from(e)));}}catch(_){}}
    final existing=appointments.indexWhere((a)=>a['preventiveRecordId']==r.id);
    final item=<String,dynamic>{
      'id':existing>=0?appointments[existing]['id']:'preventive_${r.id}',
      'preventiveRecordId':r.id,
      'name':'${r.category}: ${r.title}',
      'type':r.category=='Consulta'?'Consulta':'Exame',
      'place':r.location??'',
      'doctor':r.professional??'',
      'date':scheduled.toIso8601String(),
      'state':'planned',
    };
    if(existing>=0){appointments[existing]=item;}else{appointments.add(item);}
    await prefs.setString('appointments_v1',jsonEncode(appointments));
    if(!mounted)return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(existing>=0?'Agendamento atualizado na Agenda.':'Agendamento incluído na Agenda.')));
  }

  Widget _recordCard(PreventiveRecord r){
    final color=r.status==PreventiveStatus.completed?Colors.green:r.status==PreventiveStatus.notDone?Colors.red:Colors.orange;
    final label=r.status==PreventiveStatus.completed?'Realizado':r.status==PreventiveStatus.notDone?'Não realizado':'Pendente';
    return Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Text(r.title,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:15))),PopupMenuButton<String>(onSelected:(v){if(v=='edit')_edit(r);if(v=='delete')_delete(r);},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:ListTile(leading:Icon(Icons.edit),title:Text('Editar'))),PopupMenuItem(value:'delete',child:ListTile(leading:Icon(Icons.delete_outline),title:Text('Excluir')))])]),
      Text(r.category,style:const TextStyle(color:Colors.blueGrey)),
      Padding(padding:const EdgeInsets.only(top:3),child:Text('Especialidade indicada: ${r.specialty.isNotEmpty ? r.specialty : _specialtyFor(r)}',style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600,color:Color(0xFF087F8C)))),
      const SizedBox(height:5),
      Row(children:[Icon(Icons.event,color:color,size:17),const SizedBox(width:6),Text('${r.dueDate.day.toString().padLeft(2,'0')}/${r.dueDate.month.toString().padLeft(2,'0')}/${r.dueDate.year} • ${r.dueDate.hour.toString().padLeft(2,'0')}:${r.dueDate.minute.toString().padLeft(2,'0')}'),const Spacer(),Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:4),decoration:BoxDecoration(color:color.withValues(alpha:.12),borderRadius:BorderRadius.circular(20)),child:Text(label,style:TextStyle(color:color,fontWeight:FontWeight.bold,fontSize:12)))]),
      if(r.repeatInterval>0)Padding(padding:const EdgeInsets.only(top:5),child:Text('Recorrência: a cada ${r.repeatInterval} ${r.repeatUnit}',style:const TextStyle(fontSize:12,color:Colors.teal))),
      if(r.guidance.isNotEmpty)Padding(padding:const EdgeInsets.only(top:7),child:Text(r.guidance,style:const TextStyle(fontSize:12,color:Colors.blueGrey))),
      if(r.acceptedHealthPlans.isNotEmpty)Padding(padding:const EdgeInsets.only(top:5),child:Text('Planos informados: ${r.acceptedHealthPlans.join(', ')}',style:const TextStyle(fontSize:12,color:Colors.teal))),
       if((r.professional??'').isNotEmpty|| (r.location??'').isNotEmpty)Padding(padding:const EdgeInsets.only(top:6),child:Text([r.professional,r.location].where((v)=>v!=null&&v.isNotEmpty).join(' • '),style:const TextStyle(fontSize:12))),
      Padding(padding:const EdgeInsets.only(top:5),child:Text('Fonte: ${r.source}',style:const TextStyle(fontSize:10,color:Colors.blueGrey))),
      Align(alignment:Alignment.centerRight,child:Wrap(spacing:0,children:[
        TextButton.icon(onPressed:()=>_schedulePreventiveRecord(r),icon:const Icon(Icons.calendar_month,size:16),label:const Text('Agendar')),
        TextButton.icon(onPressed:()=>_changeStatus(r,PreventiveStatus.pending),icon:const Icon(Icons.schedule,size:16),label:const Text('Pendente')),
        TextButton.icon(onPressed:()=>_changeStatus(r,PreventiveStatus.completed),icon:const Icon(Icons.check_circle_outline,size:16),label:const Text('Realizado')),
        TextButton.icon(onPressed:()=>_changeStatus(r,PreventiveStatus.notDone),icon:const Icon(Icons.cancel_outlined,size:16),label:const Text('Não realizado')),
      ]))
    ]));
  }
}

String _specialtyFor(PreventiveRecord r) {
  final text = '${r.title} ${r.category}'.toLowerCase();
  if (text.contains('próstata') || text.contains('prostata')) return 'Urologia';
  if (text.contains('mam') || text.contains('mama')) return 'Mastologia';
  if (text.contains('colo do útero') || text.contains('hpv')) return 'Ginecologia';
  if (text.contains('colorretal') || text.contains('colon')) return 'Coloproctologia / Gastroenterologia';
  if (text.contains('renal') || text.contains('rim')) return 'Nefrologia';
  if (text.contains('ceratocone') || text.contains('oftalm')) return 'Oftalmologia';
  if (text.contains('dermat')) return 'Dermatologia';
  if (text.contains('oncol')) return 'Oncologia';
  if (text.contains('vacina') || text.contains('vacinação')) return 'Enfermagem / Sala de vacinação';
  if (r.category.toLowerCase() == 'exame') return 'Clínica Médica (solicitação/avaliação)';
  return 'Clínica Médica / Medicina de Família e Comunidade';
}
