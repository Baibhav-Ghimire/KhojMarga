import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'app_theme.dart';
import 'trek_home_screen.dart';
import 'user_role.dart';

const _secureStorage = FlutterSecureStorage();
const _sessionKey = 'marga_frontend_session';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Map<String, dynamic>? _session;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final saved = await _secureStorage.read(key: _sessionKey);
    if (!mounted) return;
    setState(() {
      _session = saved == null
          ? null
          : jsonDecode(saved) as Map<String, dynamic>;
      _loading = false;
    });
  }

  Future<void> _signUp(String name, String email, UserRole role) async {
    final session = {'name': name, 'email': email, 'role': role.name};
    await _secureStorage.write(key: _sessionKey, value: jsonEncode(session));
    if (mounted) setState(() => _session = session);
  }

  Future<void> _signOut() async {
    await _secureStorage.delete(key: _sessionKey);
    if (mounted) setState(() => _session = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_session == null) return SignupScreen(onSignUp: _signUp);
    final role =
        UserRole.fromString(_session!['role'] as String?) ?? UserRole.trekker;
    return TrekHomeScreen(
      name: _session!['name'] as String? ?? 'Explorer',
      role: role,
      onSignOut: _signOut,
    );
  }
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, required this.onSignUp});
  final Future<void> Function(String name, String email, UserRole role)
  onSignUp;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  UserRole _role = UserRole.trekker;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty || !_email.text.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter your name and a valid email address.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    await widget.onSignUp(_name.text.trim(), _email.text.trim(), _role);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 24),
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    color: AppColors.forest,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.terrain,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Find your way out there.',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Create your Marga profile and choose how you want to use the app.',
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email address',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'I am joining as a',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                _SignupRoleTile(
                  role: UserRole.trekker,
                  selected: _role == UserRole.trekker,
                  onTap: () => setState(() => _role = UserRole.trekker),
                ),
                const SizedBox(height: 10),
                _SignupRoleTile(
                  role: UserRole.guide,
                  selected: _role == UserRole.guide,
                  onTap: () => setState(() => _role = UserRole.guide),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(
                    _saving
                        ? 'Creating profile…'
                        : 'Create ${_role.label} profile',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your profile and role stay on this device. This frontend demo does not connect to an authentication server.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignupRoleTile extends StatelessWidget {
  const _SignupRoleTile({
    required this.role,
    required this.selected,
    required this.onTap,
  });
  final UserRole role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final guide = role == UserRole.guide;
    return Card(
      color: selected ? AppColors.forestSoft : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? AppColors.forest : AppColors.outline,
          width: selected ? 2 : 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          guide ? Icons.hiking : Icons.backpack_outlined,
          color: guide ? AppColors.orangeText : AppColors.forest,
        ),
        title: Text(
          role.label,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          guide
              ? 'Share your local knowledge and manage trips.'
              : 'Plan routes, build itineraries and track your pace.',
        ),
        trailing: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: AppColors.forest,
        ),
      ),
    );
  }
}
