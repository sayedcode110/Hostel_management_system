import 'package:flutter/material.dart';
import '../shared/role_workspace.dart';
class SuperAdminDashboard extends StatelessWidget { const SuperAdminDashboard({super.key}); @override Widget build(BuildContext context)=>const RoleWorkspace(role:'Global Super Admin',title:'Good afternoon',subtitle:'Here is what is happening across your hostel network.',variant:0,menu:['Dashboard','Hostels','Owners','Admins','All users','Flag reviews','Subscriptions','Reports','System settings']); }
