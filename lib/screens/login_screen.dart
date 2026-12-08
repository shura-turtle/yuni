import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

import '../state/yuni_store.dart';
import '../theme/yuni_theme.dart';
import '../widgets/yuni_logo.dart';

/// Cozy animated pixel-courtyard Login screen with tap-to-pet GIF companion
/// and frosted glassmorphic student sign-in / 3-step create-account card.
class LoginScreen extends StatefulWidget {
  final YuniStore store;

  const LoginScreen({super.key, required this.store});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum _AuthStep { signIn, adminOtp, email, otp, password }

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  late final AnimationController _loopCtrl;
  late final AnimationController _burstCtrl;

  _AuthStep _step = _AuthStep.signIn;
  bool _busy = false;
  bool _obscurePassword = true;
  String? _errorMsg;

  Timer? _userCheckTimer;
  bool _checkingUsername = false;
  bool? _usernameAvailable;

  Timer? _resendTimer;
  int _resendSeconds = 0;

  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  String _campus = 'MIIT';
  static const _campuses = ['MIIT', 'UTYCC', 'UCSY', 'YTU', 'Other Uni'];

  @override
  void initState() {
    super.initState();
    _loopCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _burstCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _loopCtrl.dispose();
    _burstCtrl.dispose();
    _userCheckTimer?.cancel();
    _resendTimer?.cancel();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _otpCtrl.dispose();
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _triggerPet() {
    _burstCtrl.forward(from: 0);
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 45);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        t.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _onUsernameChanged(String val) {
    _userCheckTimer?.cancel();
    final clean = val
        .trim()
        .toLowerCase()
        .replaceFirst(RegExp(r'^@'), '')
        .replaceAll(RegExp(r'[^a-z0-9_.]'), '');
    if (clean.length < 3) {
      setState(() {
        _checkingUsername = false;
        _usernameAvailable = null;
      });
      return;
    }
    setState(() => _checkingUsername = true);
    _userCheckTimer = Timer(const Duration(milliseconds: 380), () async {
      final ok = await widget.store.isUsernameAvailable(clean);
      if (!mounted) return;
      setState(() {
        _checkingUsername = false;
        _usernameAvailable = ok;
      });
    });
  }

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    final err = await widget.store.signInWithEmailPassword(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (err == 'ADMIN_2FA_REQUIRED') {
        _otpCtrl.clear();
        _step = _AuthStep.adminOtp;
        _errorMsg = null;
        _startResendCooldown();
      } else {
        _errorMsg = err;
      }
    });
  }

  Future<void> _verifyAdminOtp() async {
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    final err = await widget.store.verifyAdmin2faOtp(
      email: _emailCtrl.text,
      token: _otpCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _errorMsg = err;
    });
  }

  Future<void> _resendAdminOtp() async {
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    final err = await widget.store.resendAdmin2faOtp(_emailCtrl.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (err != null) {
        _errorMsg = err;
      } else {
        _startResendCooldown();
      }
    });
  }

  Future<void> _sendOtp() async {
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    final err = await widget.store.sendSignupOtp(_emailCtrl.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (err != null) {
        _errorMsg = err;
      } else {
        _step = _AuthStep.otp;
        _startResendCooldown();
      }
    });
  }

  Future<void> _verifyOtp() async {
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    final err = await widget.store.verifySignupOtp(
      _emailCtrl.text,
      _otpCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (err != null) {
        _errorMsg = err;
      } else {
        _step = _AuthStep.password;
      }
    });
  }

  Future<void> _finishSetup() async {
    if (_passwordCtrl.text != _confirmCtrl.text) {
      setState(() => _errorMsg = 'Passwords do not match.');
      return;
    }
    setState(() {
      _busy = true;
      _errorMsg = null;
    });
    final err = await widget.store.completeAccountSetup(
      username: _usernameCtrl.text,
      displayName: _nameCtrl.text,
      campus: _campus,
      password: _passwordCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _errorMsg = err;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCreateFlow = _step != _AuthStep.signIn;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEFFAF4), Colors.white, Color(0xFFF3F9F6)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Brand Lockup (clean transparent kinetic logo + yuni)
                Row(
                  children: [
                    const YuniLogo(size: 30),
                    const SizedBox(width: 8),
                    Text(
                      'yuni',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.1,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // EXACT Original Courtyard Stage with live GIF + _PetOverlayPainter
                GestureDetector(
                  onTap: _triggerPet,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.white, Color(0xFFF0FAF4)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFD7EBDF)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF155E43).withValues(alpha: 0.14),
                          blurRadius: 28,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'assets/images/login-courtyard.gif',
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.none,
                              ),
                              AnimatedBuilder(
                                animation:
                                    Listenable.merge([_loopCtrl, _burstCtrl]),
                                builder: (_, _) => CustomPaint(
                                  painter: _PetOverlayPainter(
                                    t: _loopCtrl.value,
                                    burst: _burstCtrl.isAnimating
                                        ? _burstCtrl.value
                                        : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6F6EC),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: const Color(0xFFC7EAD5)),
                          ),
                          child: const Text(
                            'Tap pet to say hi ♥',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2B6E54),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Frosted Glassmorphic Sign-In Card
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFD7EBDF)),
                        boxShadow: [
                          BoxShadow(
                            color:
                                YuniColors.emeraldDark.withValues(alpha: 0.10),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Student sign-in',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontSize: 21),
                          ),
                          const SizedBox(height: 10),

                          // Sign in / Create account pills
                          Row(
                            children: [
                              _pill(
                                label: 'Sign in',
                                selected: !isCreateFlow,
                                onTap: () => setState(() {
                                  _step = _AuthStep.signIn;
                                  _errorMsg = null;
                                }),
                              ),
                              const SizedBox(width: 8),
                              _pill(
                                label: 'Create account',
                                selected: isCreateFlow,
                                onTap: () => setState(() {
                                  if (_step == _AuthStep.signIn) {
                                    _step = _AuthStep.email;
                                  }
                                  _errorMsg = null;
                                }),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          if (_step == _AuthStep.signIn) ...[
                            _field(
                              controller: _emailCtrl,
                              label: 'Email',
                              hint: 'name@miit.edu.mm',
                              icon: Icons.alternate_email_rounded,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 10),
                            _field(
                              controller: _passwordCtrl,
                              label: 'Password',
                              hint: '••••••••',
                              icon: Icons.lock_outline_rounded,
                              obscureText: _obscurePassword,
                              suffix: IconButton(
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 19,
                                ),
                              ),
                            ),
                            _errorBanner(),
                            const SizedBox(height: 14),
                            _ctaButton(
                              label: 'Sign in →',
                              onTap: _signIn,
                            ),
                          ] else if (_step == _AuthStep.email) ...[
                            _stepBar(1, 'Step 1 of 3 · Enter your email'),
                            const SizedBox(height: 10),
                            _field(
                              controller: _emailCtrl,
                              label: 'Email',
                              hint: 'name@miit.edu.mm',
                              icon: Icons.alternate_email_rounded,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            _errorBanner(),
                            const SizedBox(height: 14),
                            _ctaButton(
                              label: 'Send OTP →',
                              onTap: _sendOtp,
                            ),
                          ] else if (_step == _AuthStep.adminOtp) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF2FF),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFC7D2FE),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.admin_panel_settings_rounded,
                                    size: 16,
                                    color: Color(0xFF4338CA),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Admin 2FA · Verify OTP',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF4338CA),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Security code sent to ${_emailCtrl.text.trim()}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: YuniColors.mutedInk,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _otpCtrl,
                              maxLength: 6,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 10,
                              ),
                              decoration: InputDecoration(
                                counterText: '',
                                hintText: '000000',
                                filled: true,
                                fillColor: YuniColors.paper,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide:
                                      const BorderSide(color: YuniColors.line),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  onPressed: () => setState(() {
                                    _step = _AuthStep.signIn;
                                    _errorMsg = null;
                                  }),
                                  child: const Text('← Back to Sign in'),
                                ),
                                TextButton(
                                  onPressed: _resendSeconds > 0 || _busy
                                      ? null
                                      : _resendAdminOtp,
                                  child: Text(
                                    _resendSeconds > 0
                                        ? 'Resend in ${_resendSeconds}s'
                                        : 'Resend OTP',
                                  ),
                                ),
                              ],
                            ),
                            _errorBanner(),
                            const SizedBox(height: 8),
                            _ctaButton(
                              label: 'Verify & Open Dashboard →',
                              onTap: _verifyAdminOtp,
                            ),
                          ] else if (_step == _AuthStep.otp) ...[
                            _stepBar(2, 'Step 2 of 3 · Verify OTP'),
                            const SizedBox(height: 8),
                            Text(
                              'We sent a 6-digit code to ${_emailCtrl.text.trim()}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: YuniColors.mutedInk,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _otpCtrl,
                              maxLength: 6,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 10,
                              ),
                              decoration: InputDecoration(
                                counterText: '',
                                hintText: '000000',
                                filled: true,
                                fillColor: YuniColors.paper,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide:
                                      const BorderSide(color: YuniColors.line),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                  onPressed: () => setState(() {
                                    _step = _AuthStep.email;
                                    _errorMsg = null;
                                  }),
                                  child: const Text('← Change email'),
                                ),
                                TextButton(
                                  onPressed:
                                      _resendSeconds > 0 || _busy ? null : _sendOtp,
                                  child: Text(
                                    _resendSeconds > 0
                                        ? 'Resend in ${_resendSeconds}s'
                                        : 'Resend OTP',
                                  ),
                                ),
                              ],
                            ),
                            _errorBanner(),
                            const SizedBox(height: 8),
                            _ctaButton(
                              label: 'Verify OTP →',
                              onTap: _verifyOtp,
                            ),
                          ] else ...[
                            _stepBar(3, 'Step 3 of 3 · Set password'),
                            const SizedBox(height: 10),
                            _field(
                              controller: _nameCtrl,
                              label: 'Display Name',
                              hint: 'e.g. Kyaw Zin',
                              icon: Icons.person_outline_rounded,
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _usernameCtrl,
                              onChanged: _onUsernameChanged,
                              decoration: InputDecoration(
                                labelText: 'Username (@handle)',
                                hintText: 'e.g. kyawzin',
                                prefixIcon: const Icon(
                                  Icons.tag_rounded,
                                  size: 19,
                                  color: YuniColors.forest,
                                ),
                                suffixIcon: _checkingUsername
                                    ? const Padding(
                                        padding: EdgeInsets.all(12),
                                        child: SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    : _usernameAvailable == null
                                        ? null
                                        : Icon(
                                            _usernameAvailable!
                                                ? Icons.check_circle_rounded
                                                : Icons.cancel_rounded,
                                            color: _usernameAvailable!
                                                ? YuniColors.emerald
                                                : const Color(0xFFDC2626),
                                          ),
                                filled: true,
                                fillColor: YuniColors.paper,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide:
                                      const BorderSide(color: YuniColors.line),
                                ),
                              ),
                            ),
                            if (_usernameAvailable != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                _usernameAvailable!
                                    ? '✓ Username is available'
                                    : '✗ Username already taken — please choose another',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: _usernameAvailable!
                                      ? YuniColors.forest
                                      : const Color(0xFFDC2626),
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String>(
                              initialValue: _campus,
                              decoration: InputDecoration(
                                labelText: 'Campus',
                                filled: true,
                                fillColor: YuniColors.paper,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide:
                                      const BorderSide(color: YuniColors.line),
                                ),
                              ),
                              items: _campuses
                                  .map((c) => DropdownMenuItem(
                                      value: c, child: Text(c)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _campus = v);
                              },
                            ),
                            const SizedBox(height: 10),
                            _field(
                              controller: _passwordCtrl,
                              label: 'Password',
                              hint: 'Min 6 characters',
                              icon: Icons.lock_outline_rounded,
                              obscureText: true,
                            ),
                            const SizedBox(height: 10),
                            _field(
                              controller: _confirmCtrl,
                              label: 'Confirm Password',
                              hint: 'Re-enter password',
                              icon: Icons.lock_outline_rounded,
                              obscureText: true,
                            ),
                            _errorBanner(),
                            const SizedBox(height: 14),
                            _ctaButton(
                              label: 'Finish & Go to Dashboard →',
                              onTap: _finishSetup,
                            ),
                          ],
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
    );
  }

  Widget _stepBar(int activeStep, String label) {
    return Row(
      children: [
        for (var i = 1; i <= 3; i++)
          Container(
            width: 22,
            height: 6,
            margin: const EdgeInsets.only(right: 5),
            decoration: BoxDecoration(
              color: i <= activeStep
                  ? YuniColors.emerald
                  : const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: YuniColors.forest,
          ),
        ),
      ],
    );
  }

  Widget _errorBanner() {
    if (_errorMsg == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFCA5A5)),
        ),
        child: Text(
          _errorMsg!,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFFDC2626),
          ),
        ),
      ),
    );
  }

  Widget _ctaButton({required String label, required VoidCallback onTap}) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          colors: [Color(0xFF00C27C), Color(0xFF009B72)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00B87C).withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: _busy ? null : onTap,
          child: Center(
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _pill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF153B2B) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 19, color: YuniColors.forest),
        suffixIcon: suffix,
        filled: true,
        fillColor: YuniColors.paper,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: YuniColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: YuniColors.line),
        ),
      ),
    );
  }
}

/// Crisp 8-bit pixel overlay drawing the wagging tail and floating love hearts
/// over the courtyard pet (no extra hand overlay).
class _PetOverlayPainter extends CustomPainter {
  final double t;
  final double? burst;

  _PetOverlayPainter({required this.t, this.burst});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 160.0;
    final sy = size.height / 90.0;
    canvas.save();
    canvas.scale(sx, sy);

    // Wagging pixel tail
    final tailUp = ((t * 4).floor() % 2) == 0;
    canvas.save();
    canvas.translate(0, tailUp ? -1.5 : 0.5);
    _px(canvas, 123, 55, 3, 2, const Color(0xFF4AA88C));
    _px(canvas, 125, 53, 3, 3, const Color(0xFF63C7A7));
    _px(canvas, 126, 52, 2, 2, const Color(0xFF233044));
    canvas.restore();

    // Floating pixel love hearts
    final p1 = burst ?? t;
    final p2 = burst != null ? (burst! * 1.15).clamp(0.0, 1.0) : ((t + 0.5) % 1.0);
    _drawHeart(canvas, 107, 30 - p1 * 14, _heartAlpha(p1), const Color(0xFFEF4444));
    _drawHeart(canvas, 116, 25 - p2 * 14, _heartAlpha(p2), const Color(0xFFFB7185));

    canvas.restore();
  }

  double _heartAlpha(double p) {
    if (p < 0.2) return p / 0.2;
    if (p > 0.75) return (1.0 - p) / 0.25;
    return 1.0;
  }

  void _drawHeart(
    Canvas canvas,
    double ox,
    double oy,
    double alpha,
    Color c,
  ) {
    if (alpha <= 0.02) return;
    final color = c.withValues(alpha: alpha.clamp(0.0, 1.0));
    _px(canvas, ox + 1, oy + 0, 2, 1, color);
    _px(canvas, ox + 4, oy + 0, 2, 1, color);
    _px(canvas, ox + 0, oy + 1, 7, 2, color);
    _px(canvas, ox + 1, oy + 3, 5, 1, color);
    _px(canvas, ox + 2, oy + 4, 3, 1, color);
    _px(canvas, ox + 3, oy + 5, 1, 1, color);
  }

  void _px(Canvas canvas, double x, double y, double w, double h, Color color) {
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PetOverlayPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.burst != burst;
}
