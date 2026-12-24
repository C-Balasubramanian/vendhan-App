import 'package:flutter/material.dart';
import '../models/billing_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/classic_widgets.dart';

class EmployeesScreen extends StatefulWidget {
  final AppState appState;

  const EmployeesScreen({super.key, required this.appState});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  String _search = '';

  void _openEmployeeDialog({Employee? existing}) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final roleCtrl =
        TextEditingController(text: existing?.role ?? 'Billing Cashier');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    String shift = existing?.shift ?? 'Morning';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Employee' : 'Edit Employee'),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Employee Name'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: roleCtrl,
                      decoration: const InputDecoration(labelText: 'Role'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration:
                          const InputDecoration(labelText: 'Phone Number'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: shift,
                      decoration: const InputDecoration(labelText: 'Shift'),
                      items: const ['Morning', 'Evening', 'Full Day']
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => shift = v);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                if (existing == null) {
                  widget.appState.addEmployee(
                    name: nameCtrl.text,
                    role: roleCtrl.text,
                    phone: phoneCtrl.text,
                    shift: shift,
                  );
                } else {
                  widget.appState.updateEmployee(
                    existing.copyWith(
                      name: nameCtrl.text.trim(),
                      role: roleCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      shift: shift,
                    ),
                  );
                }
                Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'SAVE' : 'UPDATE'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final filtered = widget.appState.employees.where((e) {
          final q = _search.trim().toLowerCase();
          return q.isEmpty ||
              e.name.toLowerCase().contains(q) ||
              e.role.toLowerCase().contains(q) ||
              e.phone.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Employees')),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppTheme.primaryNavy,
            foregroundColor: Colors.white,
            onPressed: () => _openEmployeeDialog(),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add Employee'),
          ),
          bottomNavigationBar: VendhanBottomNavBar(
            appState: widget.appState,
            activeIndex: 3,
          ),
          body: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(14),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText: 'Search employee name, role, or phone...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: filtered.isEmpty
                    ? const ClassicEmptyState(
                        icon: Icons.badge_outlined,
                        message: 'No employees found.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final emp = filtered[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppTheme.primaryNavy.withValues(alpha: 0.1),
                                child: Text(
                                  emp.name.isNotEmpty
                                      ? emp.name[0].toUpperCase()
                                      : 'E',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryNavy,
                                  ),
                                ),
                              ),
                              title: Text(
                                emp.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              subtitle: Text(
                                '${emp.role} • ${emp.shift} Shift\n${emp.phone}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                  height: 1.35,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    _openEmployeeDialog(existing: emp),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
