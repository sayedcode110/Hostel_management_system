import 'package:flutter/material.dart';
import '../shared/role_workspace.dart';
class OwnerDashboard extends StatelessWidget { const OwnerDashboard({super.key}); @override Widget build(BuildContext context)=>const RoleWorkspace(role:'Hostel Owner',title:'Welcome back',subtitle:'Your hostel operations at a glance.',variant:1,menu:['Dashboard','My hostel','Rooms & beds','Admins & staff','Applications','Residents','Payments & fees','Complaints','Flags & conduct','Reports','Hostel settings']); }
