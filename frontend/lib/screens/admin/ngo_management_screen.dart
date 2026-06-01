import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../utils/error_utils.dart';
import '../../widgets/gradient_scaffold.dart'; // provides GradientScaffold

// Define FadeInWidget locally (or move to a shared file)
class FadeInWidget extends StatelessWidget {
  final Widget child;
  const FadeInWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      builder: (_, value, __) => Opacity(opacity: value, child: child),
    );
  }
}

class NGOManagementScreen extends StatefulWidget {
  const NGOManagementScreen({super.key});

  @override
  State<NGOManagementScreen> createState() => _NGOManagementScreenState();
}

class _NGOManagementScreenState extends State<NGOManagementScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _ngos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNGOs();
  }

  Future<void> _loadNGOs() async {
    setState(() => _loading = true);
    try {
      final data = await _api.getAllNGOsAdmin();
      if (mounted) setState(() => _ngos = data);
    } catch (e) {
      if (mounted) showErrorDialog(context, e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addOrEditNGO({Map<String, dynamic>? ngo}) async {
    final isEditing = ngo != null;
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: ngo?['name'] ?? '');
    final descCtrl = TextEditingController(text: ngo?['description'] ?? '');
    final categoryCtrl = TextEditingController(text: ngo?['category'] ?? '');
    final locationCtrl = TextEditingController(text: ngo?['location'] ?? '');
    final goalCtrl = TextEditingController(text: ngo?['goal_amount']?.toString() ?? '');
    final impactCtrl = TextEditingController(text: ngo?['impact_description'] ?? '');
    final emojiCtrl = TextEditingController(text: ngo?['image_emoji'] ?? '❤️');
    final imageUrlCtrl = TextEditingController(text: ngo?['image_url'] ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit NGO' : 'Add New NGO'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name'), validator: (v) => v!.isEmpty ? 'Required' : null),
                TextFormField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description'), maxLines: 2),
                TextFormField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Category (education, health, etc.)')),
                TextFormField(controller: locationCtrl, decoration: const InputDecoration(labelText: 'Location')),
                TextFormField(controller: goalCtrl, decoration: const InputDecoration(labelText: 'Goal Amount (PKR)'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Required' : null),
                TextFormField(controller: impactCtrl, decoration: const InputDecoration(labelText: 'Impact Description'), maxLines: 2),
                TextFormField(controller: emojiCtrl, decoration: const InputDecoration(labelText: 'Emoji (e.g., ❤️)')),
                TextFormField(controller: imageUrlCtrl, decoration: const InputDecoration(labelText: 'Image URL (optional)')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final data = {
                  'name': nameCtrl.text,
                  'description': descCtrl.text,
                  'category': categoryCtrl.text,
                  'location': locationCtrl.text,
                  'goal_amount': double.tryParse(goalCtrl.text) ?? 0,
                  'impact_description': impactCtrl.text,
                  'image_emoji': emojiCtrl.text,
                  'image_url': imageUrlCtrl.text,
                };
                bool success;
                if (isEditing) {
                  // Remove unnecessary '!', use a null‑aware approach
                  success = await _api.updateNGO(ngo?['charity_id'], data);
                } else {
                  success = await _api.createNGO(data);
                }
                if (success && mounted) {
                  Navigator.pop(context, true);
                } else if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Operation failed')));
                }
              }
            },
            child: Text(isEditing ? 'Update' : 'Create'),
          ),
        ],
      ),
    );
    if (result == true) await _loadNGOs();
  }

  Future<void> _deleteNGO(int id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete NGO'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      try {
        final success = await _api.deleteNGO(id);
        if (success && mounted) await _loadNGOs();
      } catch (e) {
        if (mounted) showErrorDialog(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Manage NGOs'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: FadeInWidget(
        child: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadNGOs,
              child: ListView.builder(
                itemCount: _ngos.length,
                itemBuilder: (context, index) {
                  final ngo = _ngos[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: Text(ngo['image_emoji'] ?? '🏢', style: const TextStyle(fontSize: 32)),
                      title: Text(ngo['name']),
                      subtitle: Text('${ngo['category']} • ${ngo['location']}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _addOrEditNGO(ngo: ngo)),
                          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteNGO(ngo['charity_id'], ngo['name'])),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditNGO(),
        backgroundColor: AppTheme.primaryGreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}