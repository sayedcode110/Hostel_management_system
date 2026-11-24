import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SectionTitle extends StatelessWidget {
  final String title, subtitle; final Widget? trailing;
  const SectionTitle({super.key,required this.title,this.subtitle='',this.trailing});
  @override Widget build(BuildContext context)=>Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w800,color:AppTheme.navy)),if(subtitle.isNotEmpty)Padding(padding:const EdgeInsets.only(top:5),child:Text(subtitle,style:const TextStyle(color:AppTheme.muted,fontSize:13)))])),if(trailing!=null)trailing!]);
}
class StatCard extends StatelessWidget {
  final String label,value,change; final IconData icon; final Color color;
  const StatCard({super.key,required this.label,required this.value,required this.icon,this.change='',this.color=AppTheme.blue});
  @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(17),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:color.withOpacity(.10),borderRadius:BorderRadius.circular(11)),child:Icon(icon,color:color,size:20)),const Spacer(),if(change.isNotEmpty)Text(change,style:const TextStyle(color:Color(0xFF16A36A),fontSize:11,fontWeight:FontWeight.w700))]),const SizedBox(height:16),Text(value,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w800,color:AppTheme.navy)),const SizedBox(height:4),Text(label,style:const TextStyle(fontSize:12,color:AppTheme.muted))])));
}
class PrimaryButton extends StatelessWidget {
 final String label; final VoidCallback onPressed; final IconData? icon;
 const PrimaryButton({super.key,required this.label,required this.onPressed,this.icon});
 @override Widget build(BuildContext context)=>FilledButton.icon(onPressed:onPressed,icon:Icon(icon??Icons.add,size:18),label:Text(label),style:FilledButton.styleFrom(backgroundColor:AppTheme.blue,foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(horizontal:17,vertical:15),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))));
}
class StatusPill extends StatelessWidget {
 final String text; const StatusPill(this.text,{super.key});
 @override Widget build(BuildContext context){final c=switch(text.toLowerCase()){ 'approved'||'active'||'paid'=>const Color(0xFF159B68),'rejected'||'inactive'||'overdue'=>const Color(0xFFD94B55),'under review'||'review'=>const Color(0xFF9B6AE0),_=>const Color(0xFFE39A24)};return Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),decoration:BoxDecoration(color:c.withOpacity(.11),borderRadius:BorderRadius.circular(30)),child:Text(text,style:TextStyle(color:c,fontSize:11,fontWeight:FontWeight.w700)));}
}
