import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/supabase_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  final SupabaseService service = SupabaseService();

  final _nameController     = TextEditingController();
  final _emailController    = TextEditingController();
  final _phoneController    = TextEditingController();
  final _bioController      = TextEditingController();
  final _locationController = TextEditingController();
  final _websiteController  = TextEditingController();

  int? _userId;
  bool _isLoading = true;
  bool _isSaving  = false;
  bool _hasChanges = false;
  int _imageCount = 0;
  int _albumCount = 0;

  late final AnimationController _fadeCtrl;
  late final AnimationController _slideCtrl;
  late final Animation<double>   _fadeAnim;
  late final Animation<Offset>   _slideAnim;

  // ── Tokens ──────────────────────────────────────────────────
  static const _bg       = Color(0xFF0A0A0B);
  static const _surface  = Color(0xFF141415);
  static const _surface2 = Color(0xFF1E1E20);
  static const _surface3 = Color(0xFF252528);
  static const _border   = Color(0xFF2A2A2E);
  static const _text     = Color(0xFFF2EFE9);
  static const _muted    = Color(0xFF7A7A75);
  static const _accent   = Color(0xFFC9A96E);
  static const _accentDim = Color(0xFF8A6A3A);
  static const _accentBg  = Color(0xFF1C1408);
  static const _danger   = Color(0xFFE05555);
  static const _dangerBg = Color(0xFF1E0A0A);

  @override
  void initState() {
    super.initState();
    _fadeCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim  = CurvedAnimation(parent: _fadeCtrl,  curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));

    for (final c in _allControllers) {
      c.addListener(() => setState(() => _hasChanges = true));
    }

    _loadAll();
  }

  List<TextEditingController> get _allControllers => [
    _nameController, _emailController, _phoneController,
    _bioController,  _locationController, _websiteController,
  ];

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _slideCtrl.dispose();
    for (final c in _allControllers) c.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      service.getUser(),
      service.getUserStats(),
    ]);

    final user  = results[0] as Map<String, dynamic>?;
    final stats = results[1] as Map<String, dynamic>;

    if (user != null) {
      _userId = user['id'] as int?;
      _nameController.text     = user['name']     ?? '';
      _emailController.text    = user['email']    ?? '';
      _phoneController.text    = user['phone']    ?? '';
      _bioController.text      = user['bio']      ?? '';
      _locationController.text = user['location'] ?? '';
      _websiteController.text  = user['website']  ?? '';
    }

    if (mounted) {
      setState(() {
        _imageCount = stats['images'] as int;
        _albumCount = stats['albums'] as int;
        _isLoading  = false;
        _hasChanges = false;
      });
      _fadeCtrl.forward();
      _slideCtrl.forward();
    }
  }

  Future<void> _save() async {
    final name  = _nameController.text.trim();
    final email = _emailController.text.trim();
    if (name.isEmpty || email.isEmpty) {
      _snack('Name and email are required', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    final data = {
      'name':     name,
      'email':    email,
      'phone':    _phoneController.text.trim(),
      'bio':      _bioController.text.trim(),
      'location': _locationController.text.trim(),
      'website':  _websiteController.text.trim(),
    };

    try {
      if (_userId != null) {
        await service.updateUser(_userId!, data);
      } else {
        _userId = await service.addUser(data);
      }
      if (mounted) {
        setState(() => _hasChanges = false);
        _snack('Profile saved');
      }
    } catch (e) {
      _snack('Failed to save: $e', isError: true);
    }

    if (mounted) setState(() => _isSaving = false);
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg,
          style: const TextStyle(fontFamily: 'DM Sans', fontSize: 13, color: _text)),
      backgroundColor: isError ? _dangerBg : _surface2,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isError ? _danger : _border, width: 0.5),
      ),
      margin: const EdgeInsets.all(16),
    ));
  }

  String get _initials {
    final name = _nameController.text.trim();
    if (name.isEmpty) return '?';
    final parts = name.split(' ').where((p) => p.isNotEmpty).toList();
    return parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : parts[0][0].toUpperCase();
  }

  // ── Build ────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: _appBar(),
        body: _isLoading ? _loader() : _body(),
      ),
    );
  }

  PreferredSizeWidget _appBar() => AppBar(
    backgroundColor: _bg,
    elevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: _muted),
      onPressed: () => Navigator.pop(context),
    ),
    title: const Text('Profile',
        style: TextStyle(
          fontFamily: 'Playfair Display',
          fontSize: 20,
          fontWeight: FontWeight.w400,
          color: _text,
          letterSpacing: -0.3,
        )),
    actions: [
      if (_hasChanges)
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextButton(
            onPressed: _isSaving ? null : _save,
            style: TextButton.styleFrom(
              backgroundColor: _accentBg,
              foregroundColor: _accent,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: _accentDim, width: 0.5)),
            ),
            child: _isSaving
                ? const SizedBox(
                width: 14, height: 14,
                child: CircularProgressIndicator(strokeWidth: 1.5, color: _accent))
                : const Text('Save',
                style: TextStyle(
                    fontFamily: 'DM Sans', fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ),
    ],
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(0.5),
      child: Container(height: 0.5, color: _border),
    ),
  );

  Widget _loader() => const Center(
    child: SizedBox(
      width: 24, height: 24,
      child: CircularProgressIndicator(strokeWidth: 1.5, color: _accent),
    ),
  );

  Widget _body() => FadeTransition(
    opacity: _fadeAnim,
    child: SlideTransition(
      position: _slideAnim,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _avatarSection(),
            const SizedBox(height: 28),
            _statsRow(),
            const SizedBox(height: 28),
            _divider(),
            const SizedBox(height: 24),
            _sectionHeader('Personal Info', Icons.person_outline_rounded),
            const SizedBox(height: 14),
            _field(_nameController,  'Full Name',     Icons.badge_outlined,          TextInputType.name),
            const SizedBox(height: 12),
            _field(_emailController, 'Email Address', Icons.mail_outline_rounded,     TextInputType.emailAddress),
            const SizedBox(height: 12),
            _field(_phoneController, 'Phone Number',  Icons.phone_outlined,           TextInputType.phone),
            const SizedBox(height: 24),
            _divider(),
            const SizedBox(height: 24),
            _sectionHeader('About', Icons.info_outline_rounded),
            const SizedBox(height: 14),
            _multilineField(_bioController, 'Write a short bio…'),
            const SizedBox(height: 24),
            _divider(),
            const SizedBox(height: 24),
            _sectionHeader('Location & Web', Icons.public_rounded),
            const SizedBox(height: 14),
            _field(_locationController, 'City, Country', Icons.location_on_outlined,  TextInputType.text),
            const SizedBox(height: 12),
            _field(_websiteController,  'Website URL',   Icons.link_rounded,           TextInputType.url),
            const SizedBox(height: 32),
            _divider(),
            const SizedBox(height: 24),
            _memberSince(),
            const SizedBox(height: 20),
            _signOutButton(),
            const SizedBox(height: 12),
            _deleteButton(),
          ],
        ),
      ),
    ),
  );

  // ── Avatar ───────────────────────────────────────────────────
  Widget _avatarSection() => Center(
    child: Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _surface2,
                border: Border.all(color: _accent.withOpacity(0.4), width: 1.5),
                boxShadow: [
                  BoxShadow(
                      color: _accent.withOpacity(0.08),
                      blurRadius: 24,
                      spreadRadius: 4),
                ],
              ),
              child: Center(
                child: Text(_initials,
                    style: const TextStyle(
                      fontFamily: 'Playfair Display',
                      fontSize: 32,
                      fontWeight: FontWeight.w400,
                      color: _accent,
                    )),
              ),
            ),
            Positioned(
              bottom: 1, right: 1,
              child: Container(
                width: 26, height: 26,
                decoration: BoxDecoration(
                  color: _accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: _bg, width: 2),
                ),
                child: const Icon(Icons.edit_rounded, size: 12, color: _accentBg),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          _nameController.text.isEmpty ? 'Your Name' : _nameController.text,
          style: const TextStyle(
            fontFamily: 'Playfair Display',
            fontSize: 18,
            color: _text,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          _emailController.text.isEmpty ? 'your@email.com' : _emailController.text,
          style: const TextStyle(fontFamily: 'DM Sans', fontSize: 13, color: _muted),
        ),
      ],
    ),
  );

  // ── Stats ────────────────────────────────────────────────────
  Widget _statsRow() => Row(
    children: [
      _statCard('$_imageCount', 'Photos',  Icons.photo_library_outlined),
      const SizedBox(width: 10),
      _statCard('$_albumCount', 'Albums',  Icons.photo_album_outlined),
      const SizedBox(width: 10),
      _statCard('0',            'Shared',  Icons.share_outlined),
    ],
  );

  Widget _statCard(String value, String label, IconData icon) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border, width: 0.5),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: _accentDim),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                fontFamily: 'Playfair Display',
                fontSize: 20,
                color: _accent,
                fontWeight: FontWeight.w400,
              )),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'DM Sans', fontSize: 10, color: _muted, letterSpacing: 0.5)),
        ],
      ),
    ),
  );

  // ── Section header ───────────────────────────────────────────
  Widget _sectionHeader(String title, IconData icon) => Row(
    children: [
      Icon(icon, size: 15, color: _accentDim),
      const SizedBox(width: 8),
      Text(title.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 10,
            color: _muted,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w600,
          )),
      const SizedBox(width: 10),
      Expanded(child: Container(height: 0.5, color: _border)),
    ],
  );

  Widget _divider() => Container(height: 0.5, color: _border);

  // ── Text field ───────────────────────────────────────────────
  Widget _field(
      TextEditingController ctrl,
      String hint,
      IconData icon,
      TextInputType type,
      ) =>
      TextField(
        controller: ctrl,
        keyboardType: type,
        style: const TextStyle(fontFamily: 'DM Sans', fontSize: 14, color: _text),
        cursorColor: _accent,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontFamily: 'DM Sans', fontSize: 14, color: _muted),
          prefixIcon: Icon(icon, size: 17, color: _muted),
          filled: true,
          fillColor: _surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: _border, width: 0.5)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: _border, width: 0.5)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: _accent, width: 1)),
        ),
      );

  Widget _multilineField(TextEditingController ctrl, String hint) => TextField(
    controller: ctrl,
    maxLines: 3,
    style: const TextStyle(fontFamily: 'DM Sans', fontSize: 14, color: _text),
    cursorColor: _accent,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontFamily: 'DM Sans', fontSize: 14, color: _muted),
      filled: true,
      fillColor: _surface,
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _border, width: 0.5)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _border, width: 0.5)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _accent, width: 1)),
    ),
  );

  // ── Member since ─────────────────────────────────────────────
  Widget _memberSince() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _border, width: 0.5),
    ),
    child: Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: _accentBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _accentDim.withOpacity(0.4), width: 0.5),
          ),
          child: const Icon(Icons.calendar_today_outlined, size: 16, color: _accentDim),
        ),
        const SizedBox(width: 14),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Member Since',
                style: TextStyle(fontFamily: 'DM Sans', fontSize: 11, color: _muted)),
            SizedBox(height: 2),
            Text('2024',
                style: TextStyle(
                    fontFamily: 'Playfair Display',
                    fontSize: 15,
                    color: _text,
                    fontWeight: FontWeight.w400)),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _accentBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _accentDim.withOpacity(0.3), width: 0.5),
          ),
          child: const Text('Active',
              style: TextStyle(
                  fontFamily: 'DM Sans',
                  fontSize: 11,
                  color: _accent,
                  fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );

  // ── Sign out ─────────────────────────────────────────────────
  Widget _signOutButton() => SizedBox(
    width: double.infinity,
    height: 50,
    child: OutlinedButton.icon(
      onPressed: () {},
      icon: const Icon(Icons.logout_rounded, size: 16),
      label: const Text('Sign Out',
          style: TextStyle(fontFamily: 'DM Sans', fontSize: 14, letterSpacing: 0.2)),
      style: OutlinedButton.styleFrom(
        foregroundColor: _muted,
        side: const BorderSide(color: _border, width: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );

  // ── Delete account ───────────────────────────────────────────
  Widget _deleteButton() => SizedBox(
    width: double.infinity,
    height: 50,
    child: OutlinedButton.icon(
      onPressed: () => _confirmDelete(),
      icon: const Icon(Icons.delete_outline_rounded, size: 16),
      label: const Text('Delete Account',
          style: TextStyle(fontFamily: 'DM Sans', fontSize: 14, letterSpacing: 0.2)),
      style: OutlinedButton.styleFrom(
        foregroundColor: _danger,
        side: BorderSide(color: _danger.withOpacity(0.3), width: 0.5),
        backgroundColor: _dangerBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface2,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: _border, width: 0.5)),
        title: const Text('Delete Account?',
            style: TextStyle(
                fontFamily: 'Playfair Display', fontSize: 18, color: _text)),
        content: const Text(
          'This will permanently delete your account and all your data. This action cannot be undone.',
          style: TextStyle(fontFamily: 'DM Sans', fontSize: 13, color: _muted, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(fontFamily: 'DM Sans', color: _muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
                backgroundColor: _dangerBg,
                foregroundColor: _danger,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('Delete',
                style: TextStyle(fontFamily: 'DM Sans', fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      // handle delete logic
    }
  }
}