import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const BomokoMailApp());
}

class BomokoMailApp extends StatelessWidget {
  const BomokoMailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bomoko Mail',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF2363CC),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
      ),
      home: const AccountsPage(),
    );
  }
}

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  static const _channel = MethodChannel('com.bomoko.mail/accounts');
  static const _prefsKey = 'recent_emails';

  List<String> _emails = [];
  bool _loading = true;
  bool _picking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _emails = prefs.getStringList(_prefsKey) ?? [];
      _loading = false;
    });
  }

  Future<void> _saveEmails() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, _emails);
  }

  Future<void> _pickAccount() async {
    setState(() {
      _picking = true;
      _error = null;
    });
    try {
      final name = await _channel.invokeMethod<String>('chooseAccount');
      if (name != null && name.isNotEmpty) {
        setState(() {
          _emails.remove(name); // évite les doublons
          _emails.insert(0, name); // le plus récent en tête
          if (_emails.length > 5) {
            _emails = _emails.sublist(0, 5);
          }
        });
        await _saveEmails();
      }
    } on PlatformException catch (e) {
      setState(() {
        _error = e.message ?? "Impossible d'ouvrir le sélecteur de comptes.";
      });
    } finally {
      setState(() => _picking = false);
    }
  }

  Future<void> _clearAll() async {
    setState(() => _emails = []);
    await _saveEmails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bomoko Mail'),
        centerTitle: true,
        actions: [
          if (_emails.isNotEmpty)
            IconButton(
              onPressed: _clearAll,
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'Tout effacer',
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _picking ? null : _pickAccount,
        icon: _picking
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Choisir un compte'),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Comptes récemment sélectionnés',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jusqu\'à 5, mémorisés sur cet appareil au fil de vos choix.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                    ),
                  if (_emails.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: Column(
                        children: [
                          const Icon(Icons.mark_email_unread_outlined, size: 48, color: Colors.grey),
                          const SizedBox(height: 12),
                          Text(
                            'Appuyez sur « Choisir un compte » pour sélectionner une adresse dans la liste des comptes du téléphone.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  else
                    for (final email in _emails)
                      Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFE0E7F0),
                            child: Icon(Icons.email_rounded, color: Color(0xFF2363CC)),
                          ),
                          title: Text(email),
                          trailing: IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () async {
                              setState(() => _emails.remove(email));
                              await _saveEmails();
                            },
                          ),
                        ),
                      ),
                  const SizedBox(height: 80),
                ],
              ),
      ),
    );
  }
}
