import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _gold = Color(0xFFB78632);
const _ink = Color(0xFF171923);
const _paper = Color(0xFFFFF8EE);

class AdminAccessPage extends StatefulWidget {
  const AdminAccessPage({super.key});

  @override
  State<AdminAccessPage> createState() => _AdminAccessPageState();
}

class _AdminAccessPageState extends State<AdminAccessPage> {
  final _email = TextEditingController();
  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _sendLink() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
      _sent = false;
    });

    try {
      await Supabase.instance.client.auth.signInWithOtp(
        email: email,
        shouldCreateUser: false,
        emailRedirectTo: '${Uri.base.origin}/admin',
      );
      if (mounted) setState(() => _sent = true);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not send the sign-in link. Please try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE8DDCB)),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('TJ', style: TextStyle(color: _gold, fontSize: 36, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 18),
                  const Text('PRIVATE ADMIN ACCESS', style: TextStyle(color: _gold, fontSize: 10, letterSpacing: 2)),
                  const SizedBox(height: 10),
                  const Text('A secure link, not a password.', style: TextStyle(color: _ink, fontSize: 25, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  const Text('Enter the email address already assigned the admin role. We will send a one-time sign-in link. New accounts cannot be created here.', style: TextStyle(color: Color(0xFF66645F), height: 1.5)),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'ADMIN EMAIL',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _sending ? null : _sendLink(),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _sending ? null : _sendLink,
                      style: FilledButton.styleFrom(backgroundColor: _ink, foregroundColor: _paper, padding: const EdgeInsets.symmetric(vertical: 17)),
                      child: _sending
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: _paper))
                          : const Text('SEND MAGIC LINK', style: TextStyle(letterSpacing: 1.2, fontSize: 11)),
                    ),
                  ),
                  if (_sent) ...[
                    const SizedBox(height: 16),
                    const Text('If this email belongs to an existing account, a sign-in link has been sent. Check your inbox.', style: TextStyle(color: Color(0xFF47734D), height: 1.45)),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                  ],
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false),
                    child: const Text('← BACK TO PORTFOLIO', style: TextStyle(color: _gold, letterSpacing: 1)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
