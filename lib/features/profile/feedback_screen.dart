import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:chrysotile_app/core/api/api_error.dart';
import 'package:chrysotile_app/core/theme/app_theme.dart';
import 'package:chrysotile_app/features/auth/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:chrysotile_app/shared/widgets/readable_width.dart';

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  bool _consent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (!_consent) {
      setState(() => _error = context.l10n.consentRequired);
      return;
    }

    final user = ref.read(authControllerProvider).valueOrNull;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ref
          .read(apiProvider)
          .submitContact(
            name: user == null ? _nameController.text.trim() : null,
            phone: _phoneController.text.trim(),
            email: user == null ? _emailController.text.trim() : null,
            message: _messageController.text.trim(),
            consent: _consent,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.messageSent)));
      Navigator.of(context).pop();
    } catch (error) {
      setState(() {
        _error = describeApiError(error);
        _loading = false;
      });
      return;
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).valueOrNull;
    final isAuthed = user != null;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.feedback)),
      body: ReadableWidth(child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            context.l10n.writeToUs,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: Column(
              children: [
                if (!isAuthed) ...[
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(labelText: context.l10n.firstNameLabel),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return context.l10n.firstNameRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: context.l10n.phoneLabel,
                      hintText: '+7 700 000 00 00',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return context.l10n.phoneRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (value) {
                      if (value == null || !value.contains('@')) {
                        return context.l10n.emailInvalidFeedback;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                ] else ...[
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: context.l10n.phoneLabel,
                      hintText: '+7 700 000 00 00',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return context.l10n.phoneRequired;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _messageController,
                  maxLines: 5,
                  decoration: InputDecoration(labelText: context.l10n.messageLabel),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return context.l10n.messageRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _consent,
                  onChanged: (value) =>
                      setState(() => _consent = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(context.l10n.consentText),
                      GestureDetector(
                        onTap: () => launchUrl(
                          Uri.parse(
                            'https://chrysotile.kz/rulse_use_material/',
                          ),
                          mode: LaunchMode.externalApplication,
                        ),
                        child: Text(
                          context.l10n.rulesLink,
                          style: const TextStyle(
                            color: AppColors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const Text('.'),
                    ],
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.l10n.send),
                  ),
                ),
              ],
            ),
          ),
        ],
      )),
    );
  }
}
