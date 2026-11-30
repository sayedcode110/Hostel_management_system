import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';

class OwnersScreen extends StatefulWidget {
  const OwnersScreen({super.key});
  @override State<OwnersScreen> createState() => _OwnersScreenState();
}

class _OwnersScreenState extends State<OwnersScreen> {
  final searchController = TextEditingController();
  String filter = 'All';
  final List<Map<String, String>> records = [];
    final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController hostelsController = TextEditingController();

  List<Map<String,String>> get visible => records.where((item) {
    final q=searchController.text.trim().toLowerCase();
    final found = item['name'].toString().toLowerCase().contains(q) || item['email'].toString().toLowerCase().contains(q) || item['phone'].toString().toLowerCase().contains(q) || item['location'].toString().toLowerCase().contains(q) || item['hostels'].toString().toLowerCase().contains(q);
    return found && (filter=='All' || item['status']==filter);
  }).toList();
  int count(String status)=>records.where((e)=>e['status']==status).length;
  @override void dispose() { searchController.dispose(); nameController.dispose(); emailController.dispose(); phoneController.dispose(); locationController.dispose(); hostelsController.dispose();  super.dispose(); }
  void openForm([Map<String,String>? item]) {
    final controllers = <String,TextEditingController>{
      'name': TextEditingController(text: item?['name'] ?? ''),
      'email': TextEditingController(text: item?['email'] ?? ''),
      'phone': TextEditingController(text: item?['phone'] ?? ''),
      'location': TextEditingController(text: item?['location'] ?? ''),
      'hostels': TextEditingController(text: item?['hostels'] ?? ''),
    };
    String status=item?['status'] ?? 'Pending';
    showDialog(context:context,builder:(dc)=>StatefulBuilder(builder:(dc,setD)=>AlertDialog(
      backgroundColor:const Color(0xFFFCFDFF), shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)),
      title:Text(item==null?'Add Owner':'Edit Owner',style:const TextStyle(fontWeight:FontWeight.bold)),
      content:SizedBox(width:440, child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
              _field('Name', controllers['name'], keyboard: TextInputType.text),
              _field('Email', controllers['email'], keyboard: TextInputType.emailAddress),
              _field('Phone', controllers['phone'], keyboard: TextInputType.phone),
              _field('Location', controllers['location'], keyboard: TextInputType.text),
              _field('Hostels count', controllers['hostels'], keyboard: TextInputType.number),
        DropdownButtonFormField<String>(value:status,decoration:const InputDecoration(labelText:'Status',border:OutlineInputBorder()),items:['Active','Pending','Suspended'].map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),onChanged:(v)=>setD(()=>status=v??status)),
      ]))),
      actions:[TextButton(onPressed:()=>Navigator.pop(dc),child:const Text('Cancel')),FilledButton(onPressed:()=>{
        if(controllers.values.any((c)=>c.text.trim().isEmpty)){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Please complete all fields')));return;}
        final data=<String,String>{'name':controllers['name']!.text.trim(), 'email':controllers['email']!.text.trim(), 'phone':controllers['phone']!.text.trim(), 'location':controllers['location']!.text.trim(), 'hostels':controllers['hostels']!.text.trim(),'status':status};
        setState(()=>item==null?records.add(data):records[records.indexOf(item)]=data);Navigator.pop(dc);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(item==null?'Owner added':'Owner updated')));
      },child:Text(item==null?'Add':'Save'))]
    ))).then((_)=>controllers.values.forEach((c)=>c.dispose()));
  }
  void remove(Map<String,String> item){showDialog(context:context,builder:(dc)=>AlertDialog(title:const Text('Delete record?'),content:const Text('This record will be removed from this screen.'),actions:[TextButton(onPressed:()=>Navigator.pop(dc),child:const Text('Cancel')),FilledButton(style:FilledButton.styleFrom(backgroundColor:Colors.red),onPressed:()=>{setState(()=>records.remove(item));Navigator.pop(dc);},child:const Text('Delete'))]));}
  void details(Map<String,String> item){showDialog(context:context,builder:(dc)=>AlertDialog(title:Text(item['name']??'Owner Details'),content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:item.entries.map((e)=>Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Text('${e.key}: ${e.value}'))).toList()),actions:[TextButton(onPressed:()=>Navigator.pop(dc),child:const Text('Close'))]));}
  Widget _field(String label,TextEditingController c,{TextInputType keyboard=TextInputType.text})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:c,keyboardType:keyboard,decoration:InputDecoration(labelText:label,filled:true,fillColor:const Color(0xFFF5F8FF),border:OutlineInputBorder(borderRadius:BorderRadius.circular(12)))));
  Color statusColor(String s)=>s=='Active'?const Color(0xFF15803D):s=='Pending'?const Color(0xFFD97706):const Color(0xFFDC2626);
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:const Color(0xFFF1F5FB),body:Column(children:[const AppHeader(title:'Owners Management',subtitle:'Manage platform owner accounts',userName:'Super Admin'),Expanded(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(' Owner Directory',style:const TextStyle(fontSize:24,fontWeight:FontWeight.w800,color:Color(0xFF13264A))),const SizedBox(height:5),Text('Manage, review and update owner records',style:TextStyle(color:Colors.blueGrey.shade600))])),const SizedBox(width:12),FilledButton.icon(onPressed:()=>openForm(),icon:const Icon(Icons.add),label:Text('Add Owner'),style:FilledButton.styleFrom(backgroundColor:const Color(0xFF1D4ED8),padding:const EdgeInsets.symmetric(horizontal:18,vertical:16))) ]),
    const SizedBox(height:20),Wrap(spacing:12,runSpacing:12,children:[_stat('Total',records.length,Icons.groups,const Color(0xFF1D4ED8)),_stat('Active',count('Active'),Icons.check_circle,const Color(0xFF15803D)),_stat('Pending',count('Pending'),Icons.schedule,const Color(0xFFD97706)),_stat('Suspended',count('Suspended'),Icons.block,const Color(0xFFDC2626))]),
    const SizedBox(height:22),Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20),border:Border.all(const Color(0xFFDCE5F3))),child:Column(children:[TextField(controller:searchController,onChanged:(_)=>setState(()=>{}),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'Search records...',filled:true,fillColor:const Color(0xFFF4F7FC),border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none))),const SizedBox(height:14),Align(alignment:Alignment.centerLeft,child:Wrap(spacing:8,children:['All','Active','Pending','Suspended'].map((s)=>ChoiceChip(label:Text(s),selected:filter==s,onSelected:(_)=>setState(()=>filter=s),selectedColor:const Color(0xFFDCE8FF))).toList())),const SizedBox(height:18),
    if(visible.isEmpty)Container(width:double.infinity,padding:const EdgeInsets.symmetric(vertical:44),decoration:BoxDecoration(color:const Color(0xFFF7FAFF),borderRadius:BorderRadius.circular(16)),child:Column(children:[Icon(records.isEmpty?Icons.person_add_alt_1:Icons.search_off,size:44,color:const Color(0xFF6681A8)),const SizedBox(height:12),Text(records.isEmpty?'No owner records yet':'No matching records',style:const TextStyle(fontSize:16,fontWeight:FontWeight.w700,color:Color(0xFF19345C))),const SizedBox(height:6),Text(records.isEmpty?'Use Add Owner to create your first record.':'Try another search or filter.',style:const TextStyle(color:Colors.blueGrey)),])),
    ...visible.map((item)=>_tile(item)),
    ]))])))]));
  Widget _stat(String label,int value,IconData icon,Color color)=>Container(width:220,padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:LinearGradient(colors:[color.withValues(alpha:.12),Colors.white]),borderRadius:BorderRadius.circular(18),border:Border.all(color:color.withValues(alpha:.2))),child:Row(children:[Container(width:44,height:44,decoration:BoxDecoration(color:color.withValues(alpha:.13),borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:color)),const SizedBox(width:12),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('$value',style:TextStyle(fontSize:22,fontWeight:FontWeight.w800,color:color)),Text(label,style:const TextStyle(fontSize:12,color:Colors.blueGrey))])]));
  Widget _tile(Map<String,String> item)=>Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFFFAFCFF),borderRadius:BorderRadius.circular(16),border:Border.all(const Color(0xFFE0E8F5)),boxShadow:[BoxShadow(color:const Color(0xFF12345A).withValues(alpha:.04),blurRadius:8)]),child:LayoutBuilder(builder:(context,c)=>Row(children:[CircleAvatar(backgroundColor:const Color(0xFFDBEAFE),child:Icon(Icons.person,color:const Color(0xFF1D4ED8))),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(item['name']??'',style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF172B4D))),const SizedBox(height:5),Text(item.entries.where((e)=>e.key!='status').map((e)=>e.value).join(' • '),maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:12,color:Colors.blueGrey))])),Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:statusColor(item['status']!).withValues(alpha:.12),borderRadius:BorderRadius.circular(20)),child:Text(item['status']!,style:TextStyle(color:statusColor(item['status']!),fontWeight:FontWeight.w700,fontSize:12))),PopupMenuButton<String>(onSelected:(v)=>v=='view'?details(item):v=='edit'?openForm(item):remove(item),itemBuilder:(_)=>const [PopupMenuItem(value:'view',child:Text('View details')),PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))])])));
}
