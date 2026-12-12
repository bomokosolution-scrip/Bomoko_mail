import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

  List<String> _emails = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _channel.invokeMethod<List<dynamic>>('getEmailAccounts');
      setState(() {
        _emails = (result ?? []).cast<String>();
        _loading = false;
      });
    } on PlatformException catch (e) {
      setState(() {
        _error = e.code == 'PERMISSION_DENIED'
            ? "Permission refusée : impossible de lire les comptes synchronisés."
            : "Erreur : ${e.message}";
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bomoko Mail'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadAccounts,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? _ErrorView(message: _error!, onRetry: _loadAccounts)
                : _emails.isEmpty
                    ? const _EmptyView()
                    : _AccountsList(emails: _emails),
      ),
    );
  }
}

class _AccountsList extends StatelessWidget {
  final List<String> emails;
  const _AccountsList({required this.emails});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Comptes email synchronisés sur l\'appareil',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Jusqu\'à 5 comptes, tels que renvoyés par le système.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        for (final email in emails)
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
            ),
          ),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.mark_email_unread_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              'Aucun compte email trouvé sur cet appareil.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}
