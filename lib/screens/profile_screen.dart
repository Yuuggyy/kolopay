import 'package:flutter/material.dart';
import '../utils/theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                CircleAvatar(radius: 48, backgroundColor: KoloTheme.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.person, size: 48, color: KoloTheme.primary)),
                const SizedBox(height: 12),
                const Text('KoloPay', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _section([
            _tile(Icons.info_outline, 'À propos', 'Version 1.0.0'),
            _tile(Icons.help_outline, 'Aide & Support', 'Contactez-nous'),
            _tile(Icons.privacy_tip_outlined, 'Confidentialité', 'Vos données sont protégées'),
          ]),
          const SizedBox(height: 16),
          _section([
            _tile(Icons.store_outlined, 'Devenir commerçant', 'Inscrivez votre boutique'),
            _tile(Icons.phone, 'Contact', '+243 977 555 768'),
          ]),
          const SizedBox(height: 24),
          Center(
            child: Text('Inspire by YuuStore',
              style: TextStyle(fontSize: 12, color: KoloTheme.textGrey)),
          ),
        ],
      ),
    );
  }

  Widget _section(List<Widget> tiles) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(children: List.generate(tiles.length * 2 - 1, (i) => i.isOdd ? const Divider(height: 1) : tiles[i ~/ 2])),
    );
  }

  Widget _tile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: KoloTheme.primary),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: KoloTheme.textGrey)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }
}
