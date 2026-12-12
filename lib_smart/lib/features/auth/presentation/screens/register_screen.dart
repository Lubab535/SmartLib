import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lib_smart/core/network/api_exception.dart';
import 'package:lib_smart/core/theme/app_theme.dart';
import 'package:lib_smart/core/utils/validators.dart';
import 'package:lib_smart/features/auth/providers/auth_provider.dart';
import 'package:lib_smart/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:lib_smart/features/auth/presentation/widgets/auth_error_message.dart';
import 'package:lib_smart/shared/widgets/app_button.dart';
import 'package:lib_smart/shared/widgets/app_text_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await ref
        .read(authProvider.notifier)
        .register(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
          passwordConfirmation: _confirmationController.text,
        );
  }

  String? _confirmationValidator(String? value) {
    if (value != _passwordController.text) {
      return 'Konfirmasi kata sandi tidak sama.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final error = authState.error;
    final errorMessage = error == null
        ? null
        : error is ApiException
        ? error.message
        : 'Pendaftaran tidak berhasil. Silakan coba lagi.';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingMedium),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.authFormMaxWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AuthBrandHeader(),
                  const SizedBox(height: AppTheme.spacingLarge),
                  Card(
                    color: Theme.of(context).colorScheme.surfaceContainerLowest,
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingLarge),
                      child: AutofillGroup(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Buat akun LibSmart',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: AppTheme.spacingLarge),
                              AppTextField(
                                controller: _nameController,
                                label: 'Nama',
                                validator: requiredTextValidator,
                                prefixIcon: Icons.person_outline,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.name],
                              ),
                              const SizedBox(height: AppTheme.spacingMedium),
                              AppTextField(
                                controller: _emailController,
                                label: 'Email',
                                validator: emailValidator,
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                              ),
                              const SizedBox(height: AppTheme.spacingMedium),
                              AppTextField(
                                controller: _phoneController,
                                label: 'Nomor telepon',
                                validator: requiredTextValidator,
                                prefixIcon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.telephoneNumber,
                                ],
                              ),
                              const SizedBox(height: AppTheme.spacingMedium),
                              AppTextField(
                                controller: _passwordController,
                                label: 'Kata sandi',
                                validator: passwordValidator,
                                obscureText: true,
                                prefixIcon: Icons.lock_outline,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                              ),
                              const SizedBox(height: AppTheme.spacingMedium),
                              AppTextField(
                                controller: _confirmationController,
                                label: 'Konfirmasi kata sandi',
                                validator: _confirmationValidator,
                                obscureText: true,
                                prefixIcon: Icons.lock_outline,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submit(),
                              ),
                              if (errorMessage != null) ...[
                                const SizedBox(height: AppTheme.spacingMedium),
                                AuthErrorMessage(message: errorMessage),
                              ],
                              const SizedBox(height: AppTheme.spacingLarge),
                              AppButton(
                                label: 'Daftar',
                                isLoading: authState.isLoading,
                                onPressed: _submit,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingSmall),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Sudah punya akun? Masuk'),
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
