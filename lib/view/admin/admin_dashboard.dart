import 'package:flutter/material.dart';
import '../shared/role_workspace.dart';
class AdminDashboard extends StatelessWidget { const AdminDashboard({super.key}); @override Widget build(BuildContext context)=>const RoleWorkspace(role:'Hostel Admin',title:'Welcome back',subtitle:'Manage admissions and daily hostel operations.',variant:2,menu:['Dashboard','Applications','Rooms & beds','Residents','Attendance','Payments','Complaints','Flag lookup','Reports','My profile']); }
