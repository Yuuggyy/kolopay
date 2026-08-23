import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../utils/theme.dart';
import 'auth_screen.dart';

class NotificationsScreen extends StatefulWidget {
  final Customer? customer;
  const NotificationsScreen({super.key, this.customer});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.customer == null) { setState(() => _loading = false); return; }
    final n = await DatabaseService.getNotifications(widget.customer!.id);
    setState(() { _notifs = n; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: widget.customer == null
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('Connectez-vous pour voir vos notifications'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen())),
                  child: const Text('Se connecter'),
                ),
              ],
            ),
          )
        : _loading
          ? const Center(child: CircularProgressIndicator())
          : _notifs.isEmpty
            ? const Center(child: Text('Aucune notification'))
            : ListView.builder(
                itemCount: _notifs.length,
                itemBuilder: (ctx, i) {
                  final n = _notifs[i];
                  return ListTile(
                    leading: Icon(
                      n.type == 'plan_complete' ? Icons.celebration : Icons.notifications,
                      color: n.type == 'plan_complete' ? Colors.orange : KoloTheme.primary,
                    ),
                    title: Text(n.titre, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(n.message),
                    trailing: Text(_formatDate(n.createdAt), style: TextStyle(fontSize: 11, color: KoloTheme.textGrey)),
                  );
                },
              ),
    );
  }

  String _formatDate(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    return 'Il y a ${diff.inDays}j';
  }
}
