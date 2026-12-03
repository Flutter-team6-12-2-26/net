import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bookmark_provider.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  final bool isGate;
  final bool initialRegisterMode;

  const LoginScreen({
    super.key,
    this.isGate = false,
    this.initialRegisterMode = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late bool _isRegisterMode;
  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    _isRegisterMode = widget.initialRegisterMode;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _completeAuth(AuthProvider auth, BookmarkProvider bookmarkProvider) {
    bookmarkProvider.bindUser(auth.user?.uid);
    if (widget.isGate) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final bookmarkProvider = context.read<BookmarkProvider>();

    final success = _isRegisterMode
        ? await auth.register(
            email: _emailController.text,
            password: _passwordController.text,
            displayName: _nameController.text,
          )
        : await auth.signIn(
            _emailController.text,
            _passwordController.text,
          );

    if (!mounted) return;
    if (success) {
      TextInput.finishAutofillContext();
      _completeAuth(auth, bookmarkProvider);
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage!)),
      );
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('សូមបញ្ចូលអ៊ីមែលជាមុនសិន ដើម្បីកំណត់ពាក្យសម្ងាត់ឡើងវិញ'),
        ),
      );
      return;
    }

    final newPassController = TextEditingController();
    final newPassword = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('កំណត់លេខសម្ងាត់ថ្មី'),
        content: TextField(
          controller: newPassController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'លេខសម្ងាត់ថ្មី (យ៉ាងតិច ៦ តួអក្សរ)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('បោះបង់'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(ctx).pop(newPassController.text.trim()),
            child: const Text('រក្សាទុក'),
          ),
        ],
      ),
    );
    newPassController.dispose();
    if (newPassword == null || !mounted) return;

    try {
      await context
          .read<AuthProvider>()
          .resetPassword(email, newPassword: newPassword);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('បានផ្លាស់ប្តូរលេខសម្ងាត់ថ្មីរួចរាល់! សូមចូលគណនី'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();

    final bgColor = isDark ? const Color(0xFF0B0F17) : const Color(0xFFF1F5FA);
    final cardColor = isDark ? const Color(0xFF151C28) : Colors.white;
    final inputFill =
        isDark ? const Color(0xFF1E2636) : const Color(0xFFEAF0F7);
    final trackColor =
        isDark ? const Color(0xFF0F141E) : const Color(0xFFE9EFF6);
    final royalBlue = isDark ? const Color(0xFF2563EB) : const Color(0xFF0B3B96);
    final accentText =
        isDark ? const Color(0xFF60A5FA) : const Color(0xFF0B3B96);
    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.45)
        : const Color(0xFF1E3A8A).withValues(alpha: 0.08);
    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.09)
        : Colors.white.withValues(alpha: 0.95);

    BoxDecoration softBox({double radius = 22, Color? color}) => BoxDecoration(
          color: color ?? cardColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: cardBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        );

    InputDecoration softInput({
      required String hint,
      required IconData icon,
      Widget? suffix,
    }) =>
        InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            fontSize: 13.5,
          ),
          prefixIcon: Icon(icon, size: 19, color: accentText),
          suffixIcon: suffix,
          filled: true,
          fillColor: inputFill,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.transparent,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: accentText.withValues(alpha: 0.65),
              width: 1.4,
            ),
          ),
        );

    return Scaffold(
      backgroundColor: bgColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.65),
            radius: 1.15,
            colors: isDark
                ? [
                    const Color(0xFF162442).withValues(alpha: 0.55),
                    bgColor,
                  ]
                : [
                    const Color(0xFFDCE8FA).withValues(alpha: 0.7),
                    bgColor,
                  ],
          ),
        ),
        child: SafeArea(
          child: Stack(
          children: [
            if (!widget.isGate)
              Positioned(
                top: 8,
                left: 12,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: softBox(radius: 20),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 18),
                    ),
                  ),
                ),
              ),
            GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              behavior: HitTestBehavior.translucent,
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 44).clamp(0.0, 9999),
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                    children: [
                      // Clean Minimal Header
                      Text(
                        AppStrings.appName,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.appSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12.5,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 20),

                      // 4. Main Auth Card
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: softBox(radius: 24),
                        child: AutofillGroup(
                          child: Form(
                            key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Segmented Toggle Pill
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: trackColor,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _ModeTab(
                                        label: AppStrings.login,
                                        icon: Icons.login_rounded,
                                        selected: !_isRegisterMode,
                                        selectedBg: isDark
                                            ? royalBlue
                                            : cardColor,
                                        activeColor: isDark
                                            ? Colors.white
                                            : royalBlue,
                                        onTap: () => setState(
                                            () => _isRegisterMode = false),
                                      ),
                                    ),
                                    Expanded(
                                      child: _ModeTab(
                                        label: 'ចុះឈ្មោះ (Register)',
                                        icon: Icons.person_add_alt_1_rounded,
                                        selected: _isRegisterMode,
                                        selectedBg: isDark
                                            ? royalBlue
                                            : cardColor,
                                        activeColor: isDark
                                            ? Colors.white
                                            : royalBlue,
                                        onTap: () => setState(
                                            () => _isRegisterMode = true),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 16),

                              // Section Header with Vertical Accent Bar
                              Row(
                                children: [
                                  Container(
                                    width: 3,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: royalBlue,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _isRegisterMode
                                        ? 'បង្កើតគណនីថ្មី (Register)'
                                        : 'ចូលគណនី (Sign In)',
                                    style:
                                        theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              if (_isRegisterMode) ...[
                                Text(
                                  'ឈ្មោះគណនី',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _nameController,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.name],
                                  style: const TextStyle(fontSize: 16),
                                  decoration: softInput(
                                    hint: 'បញ្ចូលឈ្មោះរបស់អ្នក',
                                    icon: Icons.person_outline_rounded,
                                  ),
                                  validator: (value) {
                                    if (_isRegisterMode &&
                                        (value == null ||
                                            value.trim().length < 2)) {
                                      return 'សូមបញ្ចូលឈ្មោះយ៉ាងតិច ២ តួអក្សរ';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                              ],

                              Text(
                                'អ៊ីមែល ឬ ឈ្មោះគណនី',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                enableSuggestions: false,
                                autofillHints: const [AutofillHints.email],
                                style: const TextStyle(fontSize: 16),
                                decoration: softInput(
                                  hint: 'example@gmail.com',
                                  icon: Icons.email_outlined,
                                ),
                                validator: (value) {
                                  if (value == null || !value.contains('@')) {
                                    return 'សូមបញ្ចូលអ៊ីមែលឱ្យបានត្រឹមត្រូវ';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 12),

                              Text(
                                'លេខសម្ងាត់ (Password)',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                autocorrect: false,
                                enableSuggestions: false,
                                autofillHints: _isRegisterMode
                                    ? const [AutofillHints.newPassword]
                                    : const [AutofillHints.password],
                                onFieldSubmitted: (_) => _submit(),
                                style: const TextStyle(fontSize: 16),
                                decoration: softInput(
                                  hint: '••••••',
                                  icon: Icons.lock_outline_rounded,
                                  suffix: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 19,
                                    ),
                                    onPressed: () {
                                      setState(() =>
                                          _obscurePassword = !_obscurePassword);
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.length < 6) {
                                    return 'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៦ តួអក្សរ';
                                  }
                                  return null;
                                },
                              ),

                              if (!_isRegisterMode) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Checkbox(
                                        value: _rememberMe,
                                        activeColor: royalBlue,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        onChanged: (v) => setState(
                                            () => _rememberMe = v ?? true),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'ចងចាំខ្ញុំ',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    const Spacer(),
                                    GestureDetector(
                                      onTap: _handleForgotPassword,
                                      child: Text(
                                        'ភ្លេចលេខសម្ងាត់?',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: accentText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],

                              const SizedBox(height: 18),

                              Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isDark
                                        ? const [
                                            Color(0xFF2563EB),
                                            Color(0xFF1D4ED8),
                                          ]
                                        : const [
                                            Color(0xFF1D4ED8),
                                            Color(0xFF0B3B96),
                                          ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: royalBlue.withValues(alpha: 0.35),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: auth.isLoading ? null : _submit,
                                  icon: auth.isLoading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Icon(
                                          _isRegisterMode
                                              ? Icons.person_add_alt_1_rounded
                                              : Icons.login_rounded,
                                          size: 18,
                                        ),
                                  label: Text(
                                    _isRegisterMode
                                        ? 'បង្កើតគណនី'
                                        : 'ចូលប្រើប្រាស់',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 16),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _isRegisterMode
                                        ? AppStrings.hasAccount
                                        : AppStrings.noAccount,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: () => setState(() =>
                                        _isRegisterMode = !_isRegisterMode),
                                    child: Text(
                                      _isRegisterMode
                                          ? AppStrings.login
                                          : 'ចុះឈ្មោះ (Register)',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: accentText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ),
              ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color selectedBg;
  final Color activeColor;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedBg,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? selectedBg : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? activeColor : muted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? activeColor : muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
