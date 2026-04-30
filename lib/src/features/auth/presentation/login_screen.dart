import 'package:eventify/src/core/widgets/animated_reveal.dart';
import 'package:eventify/src/features/auth/data/app_user.dart';
import 'package:eventify/src/features/auth/data/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _collegeIdController = TextEditingController();

  var _isRegistering = false;
  var _isSubmitting = false;
  var _selectedRole = UserRole.student;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _collegeIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      if (_isRegistering) {
        await authService.register(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          role: _selectedRole,
          collegeId: _collegeIdController.text,
        );
      } else {
        await authService.signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      _showError(_firebaseMessage(error));
    } catch (error) {
      _showError(error.toString());
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showError('Enter your email address first.');
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset email sent.')),
      );
    } on FirebaseAuthException catch (error) {
      _showError(_firebaseMessage(error));
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String _firebaseMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'This email is already registered. Sign in instead.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'weak-password':
        return 'Use a password with at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return error.message ?? 'Authentication failed.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8F5EF), Color(0xFFE7F3EF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final loginPanel = AnimatedReveal(
                    delay: const Duration(milliseconds: 100),
                    child: _LoginPanel(
                      formKey: _formKey,
                      nameController: _nameController,
                      emailController: _emailController,
                      passwordController: _passwordController,
                      collegeIdController: _collegeIdController,
                      isRegistering: _isRegistering,
                      isSubmitting: _isSubmitting,
                      selectedRole: _selectedRole,
                      onRoleChanged: (role) => setState(() => _selectedRole = role),
                      onModeChanged: () => setState(() => _isRegistering = !_isRegistering),
                      onSubmit: _submit,
                      onResetPassword: _resetPassword,
                    ),
                  );

                  if (constraints.maxWidth < 860) {
                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const AnimatedReveal(child: _BrandPanel()),
                        const SizedBox(height: 18),
                        loginPanel,
                      ],
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Expanded(child: AnimatedReveal(child: _BrandPanel())),
                        const SizedBox(width: 20),
                        Expanded(child: loginPanel),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF143642), Color(0xFF0F766E), Color(0xFFF4B400)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(24),
            ),
            alignment: Alignment.center,
            child: Text(
              'E+',
              style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Access EVENTIFY+',
            style: theme.textTheme.headlineLarge?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            'Sign in or create an account with a role-specific profile for events, attendance, and admin workflows.',
            style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.88)),
          ),
          const SizedBox(height: 24),
          const _InfoTag(text: 'Firebase Authentication'),
          const SizedBox(height: 10),
          const _InfoTag(text: 'Firestore user profiles'),
          const SizedBox(height: 10),
          const _InfoTag(text: 'Role-based navigation'),
        ],
      ),
    );
  }
}

class _LoginPanel extends StatelessWidget {
  const _LoginPanel({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.collegeIdController,
    required this.isRegistering,
    required this.isSubmitting,
    required this.selectedRole,
    required this.onRoleChanged,
    required this.onModeChanged,
    required this.onSubmit,
    required this.onResetPassword,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController collegeIdController;
  final bool isRegistering;
  final bool isSubmitting;
  final UserRole selectedRole;
  final ValueChanged<UserRole> onRoleChanged;
  final VoidCallback onModeChanged;
  final VoidCallback onSubmit;
  final VoidCallback onResetPassword;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Form(
        key: formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(isRegistering ? 'Create Account' : 'Login', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              isRegistering ? 'Create a Firebase account and store your role profile.' : 'Use your registered account credentials.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 22),
            if (isRegistering) ...[
              TextFormField(
                controller: nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) => value == null || value.trim().length < 2 ? 'Enter your name.' : null,
              ),
              const SizedBox(height: 14),
            ],
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (value) => value == null || !value.contains('@') ? 'Enter a valid email.' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: passwordController,
              obscureText: true,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              validator: (value) => value == null || value.length < 6 ? 'Use at least 6 characters.' : null,
              onFieldSubmitted: (_) => onSubmit(),
            ),
            if (isRegistering) ...[
              const SizedBox(height: 14),
              _RoleSelector(selectedRole: selectedRole, onChanged: onRoleChanged),
              const SizedBox(height: 14),
              TextFormField(
                controller: collegeIdController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: selectedRole == UserRole.outsider ? 'External reference optional' : 'College or staff ID',
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (!isRegistering)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: isSubmitting ? null : onResetPassword,
                  child: const Text('Forgot password?'),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              child: isSubmitting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isRegistering ? 'Create Account' : 'Sign In'),
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: isSubmitting ? null : onModeChanged,
              child: Text(isRegistering ? 'I already have an account' : 'Create Account'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleSelector extends StatelessWidget {
  const _RoleSelector({
    required this.selectedRole,
    required this.onChanged,
  });

  final UserRole selectedRole;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<UserRole>(
      value: selectedRole,
      decoration: const InputDecoration(
        labelText: 'Account role',
        prefixIcon: Icon(Icons.admin_panel_settings_outlined),
      ),
      items: UserRole.values
          .map(
            (role) => DropdownMenuItem(
              value: role,
              child: Text(role.label),
            ),
          )
          .toList(),
      onChanged: (role) {
        if (role != null) {
          onChanged(role);
        }
      },
    );
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white),
      ),
    );
  }
}
