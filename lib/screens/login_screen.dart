// LOGIN — the front door.
//
// Three ways in, in order of how much commitment they need:
//  1. "Try the demo — no password needed": the full app with sample data,
//     read-only. Nothing the visitor does is saved. This is the button the
//     portfolio demo link lands on.
//  2. Sign in with a local account (email + password).
//  3. Create a local account (email + password, at least 10 characters).
//
// The lockout lives here in the UI as a message ("try again in X min"),
// but it is ENFORCED in AuthService — the screen cannot bypass it.

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/glass.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.state});

  final AppState state;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = _isSignUp
        ? await widget.state.signUp(
            _emailController.text,
            _passwordController.text,
          )
        : await widget.state.signIn(
            _emailController.text,
            _passwordController.text,
          );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = result.ok ? null : result.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            // ── Hero card: hero gradient, same premium look as the app ───
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [p.heroA, p.heroB],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: p.accentLine),
                borderRadius: BorderRadius.circular(22),
                boxShadow: p.cardShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'S',
                      style: TextStyle(
                        color: p.accent,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Hero text follows the theme: the light hero is pale
                  // mint, so it needs dark ink; the dark hero is deep
                  // green, so it takes the light accent. White on the
                  // pale hero was unreadable.
                  Text(
                    'Self-Improvement',
                    style: TextStyle(
                      color: p.accentText,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Turn a good habit into a hobby. '
                    'Your progress, your XP, your streak — all in one place.',
                    style: TextStyle(color: p.ink, fontSize: 15),
                  ),
                  const SizedBox(height: 16),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _HeroChip('Habit timer'),
                      _HeroChip('XP and ranks'),
                      _HeroChip('AI weekly plan'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // ── Demo first: no password, no account, no commitment ───────
            GlassButton(
              label: 'Try the demo — no password needed',
              icon: Icons.play_circle_outline,
              expanded: true,
              onPressed: widget.state.enterDemo,
            ),
            const SizedBox(height: 8),
            Text(
              'Demo mode opens the full app with sample data. '
              'It is read-only — nothing you do there is saved, '
              'and no real user data is ever shown.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: p.ink2),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(child: Divider(color: p.line)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or use your account',
                    style: TextStyle(color: p.ink3),
                  ),
                ),
                Expanded(child: Divider(color: p.line)),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'you@example.com',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: _isSignUp
                    ? 'At least 10 characters'
                    : 'Your password',
              ),
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.dangerBg,
                  border: Border.all(color: p.dangerLine),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: p.dangerText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            GlassButton(
              label: _busy
                  ? 'Please wait…'
                  : _isSignUp
                      ? 'Create account'
                      : 'Sign in',
              expanded: true,
              enabled: !_busy,
              onPressed: _busy ? null : _submit,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => setState(() {
                _isSignUp = !_isSignUp;
                _error = null;
              }),
              child: Text(
                _isSignUp
                    ? 'Already have an account? Sign in'
                    : 'New here? Create an account',
              ),
            ),
            const SizedBox(height: 24),
            const AppCard(
              child: Text(
                'Your account lives on this phone in v1 — passwords are '
                'salted and hashed, never stored in plain text, and your '
                'session token lives in secure storage. After 5 wrong '
                'passwords the account locks for 15 minutes. '
                'When Firebase is connected, sign-in moves to Firebase Auth.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small chip inside the hero card. Theme-aware ink: dark translucent
/// chip with dark text on the pale light hero, white translucent chip
/// with white text on the dark hero — readable in both themes.
class _HeroChip extends StatelessWidget {
  const _HeroChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppTheme.paletteOf(context);
    final chipInk = p.isDark ? Colors.white : p.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: chipInk.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: chipInk.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: chipInk,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
