import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _gold = Color(0xFFB78632);
const _ink = Color(0xFF171923);
const _paper = Color(0xFFFFF8EE);
const _muted = Color(0xFF66645F);
const _line = Color(0xFFE8DDCB);

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final _db = Supabase.instance.client;
  bool _loading = true;
  bool _working = false;
  String _section = 'Overview';
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _skills = [];
  List<Map<String, dynamic>> _messages = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _db.from('profiles').select().limit(1),
        _db.from('skills').select().order('display_order'),
        _db.from('messages').select().order('created_at', ascending: false),
      ]);
      if (!mounted) return;
      final profiles = results[0] as List;
      setState(() {
        _profile = profiles.isEmpty ? null : Map<String, dynamic>.from(profiles.first);
        _skills = (results[1] as List).map((e) => Map<String, dynamic>.from(e)).toList();
        _messages = (results[2] as List).map((e) => Map<String, dynamic>.from(e)).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load admin data. Check your connection and admin permissions.';
        _loading = false;
      });
    }
  }

  Future<void> _signOut() async {
    await _db.auth.signOut();
    if (mounted) Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  void _notice(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? Colors.red.shade800 : _ink,
    ));
  }

  Future<void> _editProfile() async {
    final p = _profile ?? {};
    final name = TextEditingController(text: p['full_name']?.toString() ?? '');
    final title = TextEditingController(text: p['professional_title']?.toString() ?? '');
    final bio = TextEditingController(text: p['biography']?.toString() ?? '');
    final location = TextEditingController(text: p['location']?.toString() ?? '');
    final email = TextEditingController(text: p['email']?.toString() ?? '');
    final linkedin = TextEditingController(text: p['linkedin_url']?.toString() ?? '');
    final github = TextEditingController(text: p['github_url']?.toString() ?? '');
    final formKey = GlobalKey<FormState>();

    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit profile'),
        content: SizedBox(
          width: 520,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _input(name, 'Full name'),
                _input(title, 'Professional title'),
                _input(bio, 'Biography', maxLines: 5),
                _input(location, 'Location'),
                _input(email, 'Public contact email'),
                _input(linkedin, 'LinkedIn URL'),
                _input(github, 'GitHub URL'),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            if (formKey.currentState!.validate()) Navigator.pop(dialogContext, true);
          }, child: const Text('Save changes')),
        ],
      ),
    );

    if (save == true) {
      setState(() => _working = true);
      try {
        final values = {
          'full_name': name.text.trim(),
          'professional_title': title.text.trim(),
          'biography': bio.text.trim(),
          'location': location.text.trim(),
          'email': email.text.trim(),
          'linkedin_url': linkedin.text.trim(),
          'github_url': github.text.trim(),
          'is_published': true,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        };
        if (_profile == null) {
          await _db.from('profiles').insert(values);
        } else {
          await _db.from('profiles').update(values).eq('id', _profile!['id']);
        }
        await _load();
        _notice('Profile updated.');
      } catch (_) {
        _notice('Could not save profile. Please try again.', error: true);
      } finally {
        if (mounted) setState(() => _working = false);
      }
    }
    name.dispose(); title.dispose(); bio.dispose(); location.dispose();
    email.dispose(); linkedin.dispose(); github.dispose();
  }

  Future<void> _uploadProfilePhoto() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 88);
      if (image == null) return;
      final bytes = await image.readAsBytes();
      final extension = image.name.split('.').last.toLowerCase();
      const allowed = ['jpg', 'jpeg', 'png', 'webp', 'avif'];
      if (!allowed.contains(extension)) {
        _notice('Choose a JPG, PNG, WEBP or AVIF image.', error: true);
        return;
      }
      final mime = extension == 'png' ? 'image/png' : extension == 'webp'
          ? 'image/webp' : extension == 'avif' ? 'image/avif' : 'image/jpeg';
      setState(() => _working = true);
      final path = 'profile/${DateTime.now().millisecondsSinceEpoch}.$extension';
      await _db.storage.from('portfolio-media').uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(contentType: mime, upsert: false),
      );
      final url = _db.storage.from('portfolio-media').getPublicUrl(path);
      if (_profile == null) {
        await _db.from('profiles').insert({
          'full_name': 'Taher Islam Jahid',
          'profile_image': url,
          'is_published': true,
        });
      } else {
        await _db.from('profiles').update({'profile_image': url}).eq('id', _profile!['id']);
      }
      await _load();
      _notice('Profile photo updated.');
    } catch (_) {
      _notice('Photo upload failed. Check the image size and try again.', error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _addSkill() async {
    final name = TextEditingController();
    final category = TextEditingController(text: 'General');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add a skill'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          _input(name, 'Skill name'),
          _input(category, 'Category'),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, name.text.trim().isNotEmpty), child: const Text('Add')),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _db.from('skills').insert({
          'name': name.text.trim(),
          'category': category.text.trim().isEmpty ? 'General' : category.text.trim(),
          'display_order': _skills.length,
          'published': true,
        });
        await _load();
        _notice('Skill added.');
      } catch (_) {
        _notice('Could not add this skill.', error: true);
      }
    }
    name.dispose(); category.dispose();
  }

  Future<void> _toggleSkill(Map<String, dynamic> skill, bool value) async {
    try {
      await _db.from('skills').update({'published': value}).eq('id', skill['id']);
      await _load();
    } catch (_) {
      _notice('Could not update skill visibility.', error: true);
    }
  }

  Future<void> _editSkill(Map<String, dynamic> skill) async {
    final name = TextEditingController(text: skill['name']?.toString() ?? '');
    final category = TextEditingController(text: skill['category']?.toString() ?? 'General');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit skill'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          _input(name, 'Skill name'),
          _input(category, 'Category'),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, name.text.trim().isNotEmpty), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true) {
      try {
        await _db.from('skills').update({
          'name': name.text.trim(),
          'category': category.text.trim().isEmpty ? 'General' : category.text.trim(),
        }).eq('id', skill['id']);
        await _load();
        _notice('Skill updated.');
      } catch (_) {
        _notice('Could not update this skill.', error: true);
      }
    }
    name.dispose();
    category.dispose();
  }

  Future<void> _deleteSkill(Map<String, dynamic> skill) async {
    final yes = await _confirm('Delete "${skill['name']}"?');
    if (!yes) return;
    try {
      await _db.from('skills').delete().eq('id', skill['id']);
      await _load();
      _notice('Skill deleted.');
    } catch (_) {
      _notice('Could not delete this skill.', error: true);
    }
  }

  Future<void> _setMessageStatus(Map<String, dynamic> message, String status) async {
    try {
      await _db.from('messages').update({'status': status}).eq('id', message['id']);
      await _load();
      _notice('Message marked $status.');
    } catch (_) {
      _notice('Could not update message status.', error: true);
    }
  }

  Future<bool> _confirm(String message) async {
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirm')),
        ],
      ),
    ) ?? false;
  }

  Widget _input(TextEditingController controller, String label, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
                decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }

  Widget _metric(String label, String value, IconData icon) {
    return Container(
      constraints: const BoxConstraints(minWidth: 145),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: _line), borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(icon, color: _gold),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: _ink)),
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 9, letterSpacing: 1.2, color: _muted)),
        ]),
      ]),
    );
  }

  Widget _panel({required String title, required Widget child, Widget? action}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: _line), borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(title, style: const TextStyle(color: _ink, fontSize: 17, fontWeight: FontWeight.w600))),
          if (action != null) action,
        ]),
        const SizedBox(height: 16),
        child,
      ]),
    );
  }

  Widget _overview() {
    final unread = _messages.where((m) => m['status'] == 'unread').length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 12, runSpacing: 12, children: [
        _metric('Total messages', '${_messages.length}', Icons.mail_outline),
        _metric('Unread messages', '$unread', Icons.mark_email_unread_outlined),
        _metric('Skills listed', '${_skills.length}', Icons.auto_awesome_outlined),
      ]),
      const SizedBox(height: 20),
      _panel(
        title: 'Quick actions',
        child: Wrap(spacing: 10, runSpacing: 10, children: [
          OutlinedButton.icon(onPressed: () => setState(() => _section = 'Messages'), icon: const Icon(Icons.inbox_outlined), label: const Text('Open messages')),
          OutlinedButton.icon(onPressed: _editProfile, icon: const Icon(Icons.person_outline), label: const Text('Edit profile')),
          OutlinedButton.icon(onPressed: _uploadProfilePhoto, icon: const Icon(Icons.photo_outlined), label: const Text('Change photo')),
          OutlinedButton.icon(onPressed: () => setState(() => _section = 'Skills'), icon: const Icon(Icons.auto_awesome_outlined), label: const Text('Manage skills')),
        ]),
      ),
      const SizedBox(height: 20),
      _panel(
        title: 'Recent messages',
        action: TextButton(onPressed: () => setState(() => _section = 'Messages'), child: const Text('View all')),
        child: _messages.isEmpty
            ? const Text('No messages yet.', style: TextStyle(color: _muted))
            : Column(children: _messages.take(4).map(_messageCard).toList()),
      ),
    ]);
  }

  Widget _messageCard(Map<String, dynamic> message) {
    final status = message['status']?.toString() ?? 'unread';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _paper, borderRadius: BorderRadius.circular(12), border: Border.all(color: _line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(message['sender_name']?.toString() ?? 'Visitor', style: const TextStyle(color: _ink, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            SelectableText(message['sender_email']?.toString() ?? '', style: const TextStyle(color: _muted, fontSize: 12)),
          ])),
          PopupMenuButton<String>(
            tooltip: 'Change status',
            onSelected: (value) => _setMessageStatus(message, value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'unread', child: Text('Unread')),
              PopupMenuItem(value: 'read', child: Text('Read')),
              PopupMenuItem(value: 'replied', child: Text('Replied')),
              PopupMenuItem(value: 'archived', child: Text('Archived')),
            ],
            child: Chip(label: Text(status.toUpperCase(), style: const TextStyle(fontSize: 9, letterSpacing: .7))),
          ),
        ]),
        const SizedBox(height: 8),
        Text(message['subject']?.toString() ?? '', style: const TextStyle(color: _ink, fontWeight: FontWeight.w600)),
        const SizedBox(height: 5),
        SelectableText(message['message']?.toString() ?? '', style: const TextStyle(color: _muted, height: 1.45)),
        const SizedBox(height: 6),
        Text(message['created_at']?.toString() ?? '', style: const TextStyle(color: _muted, fontSize: 10)),
      ]),
    );
  }

  Widget _profileSection() {
    final image = _profile?['profile_image']?.toString();
    return _panel(
      title: 'Public profile',
      action: TextButton.icon(onPressed: _editProfile, icon: const Icon(Icons.edit_outlined), label: const Text('Edit')),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: _paper,
            backgroundImage: image == null || image.isEmpty ? null : NetworkImage(image),
            child: image == null || image.isEmpty ? const Icon(Icons.person, color: _gold, size: 34) : null,
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_profile?['full_name']?.toString() ?? 'Profile not created', style: const TextStyle(fontSize: 17, color: _ink, fontWeight: FontWeight.w600)),
            Text(_profile?['professional_title']?.toString() ?? '', style: const TextStyle(color: _muted, height: 1.4)),
          ])),
        ]),
        const SizedBox(height: 14),
        OutlinedButton.icon(onPressed: _working ? null : _uploadProfilePhoto, icon: const Icon(Icons.upload_outlined), label: const Text('Upload profile photo')),
        const SizedBox(height: 12),
        Text(_profile?['biography']?.toString() ?? 'Add a short biography to your public profile.', style: const TextStyle(color: _muted, height: 1.5)),
        const SizedBox(height: 10),
        Text('Location: ${_profile?['location'] ?? 'Not set'}', style: const TextStyle(color: _muted)),
        Text('Email: ${_profile?['email'] ?? 'Not set'}', style: const TextStyle(color: _muted)),
      ]),
    );
  }

  Widget _skillsSection() {
    return _panel(
      title: 'Skills',
      action: FilledButton.icon(onPressed: _addSkill, icon: const Icon(Icons.add, size: 18), label: const Text('Add skill')),
      child: _skills.isEmpty
          ? const Text('No skills have been added yet.', style: TextStyle(color: _muted))
          : Column(children: _skills.map((skill) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(skill['name']?.toString() ?? '', style: const TextStyle(color: _ink, fontWeight: FontWeight.w600)),
              subtitle: Text(skill['category']?.toString() ?? 'General'),
              leading: const Icon(Icons.auto_awesome_outlined, color: _gold),
              trailing: Wrap(mainAxisSize: MainAxisSize.min, crossAxisAlignment: WrapCrossAlignment.center, children: [
                const Text('PUBLISHED', style: TextStyle(fontSize: 8, color: _muted, letterSpacing: .5)),
                Switch(value: skill['published'] == true, activeColor: _gold, onChanged: (v) => _toggleSkill(skill, v)),
                IconButton(tooltip: 'Edit skill', onPressed: () => _editSkill(skill), icon: const Icon(Icons.edit_outlined, color: _gold)),
                IconButton(tooltip: 'Delete skill', onPressed: () => _deleteSkill(skill), icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
              ]),
            )).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _paper,
        foregroundColor: _ink,
        title: const Text('TJ  /  ADMIN', style: TextStyle(letterSpacing: 1.5, fontSize: 13, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(tooltip: 'Refresh', onPressed: _load, icon: const Icon(Icons.refresh)),
          TextButton.icon(onPressed: _signOut, icon: const Icon(Icons.logout, size: 17), label: const Text('Sign out')),
          const SizedBox(width: 10),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _gold))
          : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_error!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _load, child: const Text('Try again')),
                ]))
              : SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          const Text('CONTROL ROOM', style: TextStyle(color: _gold, fontSize: 10, letterSpacing: 2.2)),
                          const SizedBox(height: 7),
                          const Text('Welcome back, Taher.', style: TextStyle(color: _ink, fontSize: 28, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 18),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(children: ['Overview', 'Messages', 'Profile', 'Skills'].map((s) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(label: Text(s), selected: _section == s, selectedColor: const Color(0xFFEBD9B9), onSelected: (_) => setState(() => _section = s)),
                            )).toList()),
                          ),
                          const SizedBox(height: 20),
                          if (_section == 'Overview') _overview(),
                          if (_section == 'Messages') _panel(title: 'Visitor messages', child: _messages.isEmpty ? const Text('No messages yet.') : Column(children: _messages.map(_messageCard).toList())),
                          if (_section == 'Profile') _profileSection(),
                          if (_section == 'Skills') _skillsSection(),
                          const SizedBox(height: 28),
                          const Text('Protected by Supabase authentication and database row-level security.', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}
