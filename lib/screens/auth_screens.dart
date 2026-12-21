import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/session_controller.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../services/cloudinary_service.dart';
import 'home_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      final session = Get.find<SessionController>();
      Get.offAll(
        () => session.isLoggedIn ? const HomeShell() : const WelcomeScreen(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: FlowWaves(opacity: 0.2)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.7, end: 1),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: const CFlowIcon(size: 112),
                ),
                const SizedBox(height: 22),
                const Text(
                  'ChatFlow',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Chat. Call. Flow.',
                  style: TextStyle(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 30),
                SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    color: FlowColors.emerald,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final hero = Stack(
      children: [
        const Positioned.fill(child: FlowWaves(opacity: 0.22)),
        Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: wide
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              const CFlowIcon(size: 92),
              const SizedBox(height: 24),
              const Text(
                'Welcome to ChatFlow',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Fast, pretty messaging with groups, status\nand crystal-clear audio & video calls.',
                textAlign: wide ? TextAlign.start : TextAlign.center,
                style: TextStyle(
                  height: 1.45,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final actions = Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Get.to(() => const SignupScreen()),
              child: const Text('Create account'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: Size(0, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
                side: BorderSide(color: FlowColors.emerald, width: 1.4),
                foregroundColor: FlowColors.emeraldDeep,
              ),
              onPressed: () => Get.to(() => const LoginScreen()),
              child: const Text(
                'I already have an account',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'By continuing you agree to ChatFlow Terms & Privacy Policy.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: wide
            ? Row(
                children: [
                  Expanded(child: hero),
                  SizedBox(width: 440, child: Center(child: actions)),
                ],
              )
            : Column(
                children: [
                  Expanded(child: hero),
                  actions,
                ],
              ),
      ),
    );
  }
}

Widget _authShell({
  required String title,
  required String subtitle,
  required Widget form,
}) {
  return Scaffold(
    appBar: AppBar(backgroundColor: Colors.transparent),
    body: Stack(
      children: [
        const Positioned.fill(child: FlowWaves(opacity: 0.1)),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(color: FlowColors.muted),
                    ),
                    const SizedBox(height: 26),
                    form,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool obscure = true;
  bool busy = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      flowSnack(
        'Missing details',
        'Enter your email and password.',
        error: true,
      );
      return;
    }
    setState(() => busy = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );
      await Get.find<SessionController>().setPresence(true);
      Get.offAll(() => const HomeShell());
    } on FirebaseAuthException catch (e) {
      flowSnack('Login failed', e.message ?? e.code, error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _reset() async {
    if (email.text.trim().isEmpty) {
      flowSnack(
        'Email needed',
        'Type your email first, then tap Forgot password.',
        error: true,
      );
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email.text.trim(),
      );
      flowSnack(
        'Email sent',
        'Password reset link sent to ${email.text.trim()}',
      );
    } on FirebaseAuthException catch (e) {
      flowSnack('Could not send', e.message ?? e.code, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _authShell(
      title: 'Welcome back',
      subtitle: 'Log in to continue your conversations.',
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: password,
            obscureText: obscure,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _login(),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => obscure = !obscure),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _reset,
              child: const Text('Forgot password?'),
            ),
          ),
          const SizedBox(height: 6),
          FilledButton(
            onPressed: busy ? null : _login,
            child: busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : const Text('Log in'),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('New to ChatFlow? '),
              GestureDetector(
                onTap: () => Get.off(() => SignupScreen()),
                child: Text(
                  'Create account',
                  style: TextStyle(
                    color: FlowColors.emeraldDeep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final about = TextEditingController(text: 'Hey there! I am using ChatFlow.');
  final password = TextEditingController();
  final confirm = TextEditingController();
  Uint8List? photoBytes;
  String photoName = 'profile.jpg';
  bool obscure = true;
  bool busy = false;

  @override
  void dispose() {
    for (final c in [name, email, about, password, confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
    );
    if (picked == null) return;
    photoBytes = await picked.readAsBytes();
    photoName = picked.name;
    setState(() {});
  }

  Future<void> _signup() async {
    if (name.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        password.text.length < 6) {
      flowSnack(
        'Check details',
        'Name, email and a password of 6+ characters are required.',
        error: true,
      );
      return;
    }
    if (password.text != confirm.text) {
      flowSnack(
        'Passwords differ',
        'Password and confirm password must match.',
        error: true,
      );
      return;
    }
    setState(() => busy = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text,
      );
      var photoUrl = '';
      if (photoBytes != null) {
        try {
          photoUrl = await CloudinaryService.upload(
            bytes: photoBytes!,
            fileName: photoName,
            type: 'image',
          );
        } catch (e) {
          flowSnack('Photo skipped', '$e');
        }
      }
      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set({
            'name': name.text.trim(),
            'email': email.text.trim(),
            'profileImage': photoUrl,
            'about': about.text.trim(),
            'isOnline': true,
            'lastSeen': FieldValue.serverTimestamp(),
            'privacy': {
              'lastSeen': true,
              'photo': true,
              'about': true,
              'readReceipts': true,
            },
            'notifications': true,
            'time': FieldValue.serverTimestamp(),
          });
      Get.offAll(() => const HomeShell());
    } on FirebaseAuthException catch (e) {
      flowSnack('Sign up failed', e.message ?? e.code, error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _authShell(
      title: 'Create your account',
      subtitle: 'Add a photo so friends recognise you.',
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: FlowColors.mintSoft,
                  backgroundImage: photoBytes != null
                      ? MemoryImage(photoBytes!)
                      : null,
                  child: photoBytes == null
                      ? Icon(
                          Icons.person_rounded,
                          size: 44,
                          color: FlowColors.emeraldDeep,
                        )
                      : null,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: FlowColors.emerald,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _pickPhoto,
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: about,
            decoration: const InputDecoration(
              labelText: 'About',
              prefixIcon: Icon(Icons.info_outline_rounded),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: password,
            obscureText: obscure,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => obscure = !obscure),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: confirm,
            obscureText: obscure,
            onSubmitted: (_) => _signup(),
            decoration: const InputDecoration(
              labelText: 'Confirm password',
              prefixIcon: Icon(Icons.lock_outline_rounded),
            ),
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: busy ? null : _signup,
            child: busy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : const Text('Create account'),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Already have an account? '),
              GestureDetector(
                onTap: () => Get.off(() => LoginScreen()),
                child: Text(
                  'Log in',
                  style: TextStyle(
                    color: FlowColors.emeraldDeep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
