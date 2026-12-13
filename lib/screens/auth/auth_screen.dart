import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../state/app_state.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _universityCtrl = TextEditingController();
  final _degreeCtrl = TextEditingController();
  final _gradYearCtrl = TextEditingController(text: '2027');

  bool _isSignUp = false;
  bool _obscurePassword = true;
  String _selectedRole = 'Student';
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _universityCtrl.dispose();
    _degreeCtrl.dispose();
    _gradYearCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final appState = context.read<AppState>();
    try {
      if (_isSignUp) {
        await appState.signUp(
          fullName: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          university: _universityCtrl.text,
          degree: _degreeCtrl.text,
          graduationYear: _gradYearCtrl.text,
          role: _selectedRole,
        );
      } else {
        await appState.signIn(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString());
    }
  }

  Future<void> _demoLogin() async {
    setState(() => _errorMessage = null);
    await context.read<AppState>().signInDemo();
  }

  Future<void> _showResetDialog() async {
    final emailCtrl = TextEditingController(text: _emailCtrl.text);
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Password'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Registered Email',
              hintText: 'you@university.edu',
            ),
            validator: AppValidators.validateEmail,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final messenger = ScaffoldMessenger.of(context);
              final appState = context.read<AppState>();
              Navigator.pop(dialogContext);
              await appState.sendPasswordReset(emailCtrl.text);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    appState.isFirebaseBacked
                        ? 'Password reset instructions sent to ${emailCtrl.text.trim()}.'
                        : 'Demo Mode: Password reset simulated for ${emailCtrl.text.trim()}.',
                  ),
                ),
              );
            },
            child: const Text('Send Reset Link'),
          ),
        ],
      ),
    );
    emailCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeaderBanner(appState.isFirebaseBacked),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _isSignUp
                                  ? 'Join the Student Network'
                                  : 'Sign in to GPI Connect',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isSignUp
                                  ? 'Connect with peers, mentors & internships'
                                  : 'Build skills, showcase projects & find internships',
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 18),
                            if (_errorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerSoft,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.danger.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (_isSignUp) ...[
                              TextFormField(
                                controller: _nameCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Full Name',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: AppValidators.validateName,
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                hintText: 'name@university.edu',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: AppValidators.validateEmail,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                              validator: _isSignUp
                                  ? AppValidators.validatePassword
                                  : (v) => (v == null || v.isEmpty)
                                      ? 'Password is required.'
                                      : null,
                            ),
                            if (_isSignUp) ...[
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue: _selectedRole,
                                decoration: const InputDecoration(
                                  labelText: 'Account Role',
                                  prefixIcon: Icon(Icons.badge_outlined),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Student',
                                    child: Text('Higher-Education Student'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Alumni Mentor',
                                    child: Text('Alumni / Industry Mentor'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Recruiter',
                                    child: Text('Recruiter / Hiring Partner'),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedRole = val);
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _universityCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'University / Organization',
                                  prefixIcon: Icon(Icons.school_outlined),
                                ),
                                validator: (v) =>
                                    AppValidators.validateRequiredText(
                                  v,
                                  fieldLabel: 'University',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextFormField(
                                      controller: _degreeCtrl,
                                      decoration: const InputDecoration(
                                        labelText: 'Degree / Track',
                                        hintText: 'B.Tech CS',
                                      ),
                                      validator: (v) =>
                                          AppValidators.validateRequiredText(
                                        v,
                                        fieldLabel: 'Degree',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _gradYearCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: 'Grad Year',
                                      ),
                                      validator: (v) =>
                                          AppValidators.validateRequiredText(
                                        v,
                                        fieldLabel: 'Year',
                                        minLength: 4,
                                        maxLength: 4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _showResetDialog,
                                  child: const Text('Forgot password?'),
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: appState.isBusy ? null : _submit,
                              child: appState.isBusy
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      _isSignUp ? 'Create Account' : 'Sign In',
                                    ),
                            ),
                            if (!appState.isFirebaseBacked && !_isSignUp) ...[
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: appState.isBusy ? null : _demoLogin,
                                icon: const Icon(Icons.bolt),
                                label: const Text(
                                  'Quick Explore as Demo Student',
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _isSignUp
                                      ? 'Already on GPI Connect?'
                                      : 'New to GPI Connect?',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13.5,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => setState(() {
                                    _isSignUp = !_isSignUp;
                                    _errorMessage = null;
                                  }),
                                  child: Text(
                                    _isSignUp ? 'Sign in' : 'Join now',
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
    );
  }

  Widget _buildHeaderBanner(bool isFirebaseBacked) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'GPI',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Connect',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 24,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Higher-Education Professional Network & Continuous Learning',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isFirebaseBacked
                ? AppColors.successSoft
                : AppColors.accentGoldSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isFirebaseBacked
                  ? AppColors.success.withValues(alpha: 0.35)
                  : AppColors.accentGold.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isFirebaseBacked
                    ? Icons.cloud_done_outlined
                    : Icons.developer_mode,
                size: 15,
                color:
                    isFirebaseBacked ? AppColors.success : AppColors.warning,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  isFirebaseBacked
                      ? 'Firebase Auth & Cloud Firestore Active'
                      : 'Local Demo Mode (add Firebase config for live cloud)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: isFirebaseBacked
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
