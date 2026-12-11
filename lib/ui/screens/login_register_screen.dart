import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../exceptions/app_exception.dart';
import '../theme.dart';
import '../widgets/error_dialog.dart';
import '../widgets/hero_image.dart';
import '../widgets/language_switcher.dart';
import '../widgets/pill_tabs.dart';
import '../widgets/primary_button.dart';
import '../widgets/theme_toggle.dart';

enum _AuthTab {
  signIn,
  register,
}

class LoginRegisterScreen extends StatefulWidget {
  final AppState state;

  const LoginRegisterScreen({
    super.key,
    required this.state,
  });

  @override
  State<LoginRegisterScreen> createState() => _LoginRegisterScreenState();
}

class _LoginRegisterScreenState extends State<LoginRegisterScreen> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  _AuthTab _tab = _AuthTab.signIn;
  bool _obscurePassword = true;
  bool _submittingAuth = false;
  bool _submittingGuest = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _switchTab(_AuthTab next) {
    if (_tab == next) return;
    setState(() {
      _tab = next;
      _formKey.currentState?.reset();
    });
  }

  Future<void> _submit() async {
    if (widget.state.isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submittingAuth = true);
    AppException? error;
    try {
      if (_tab == _AuthTab.register) {
        await widget.state.register(
          name: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        await widget.state.login(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }
    } on AppException catch (e) {
      error = e;
    } finally {
      if (mounted) {
        setState(() => _submittingAuth = false);
      }
    }

    if (error != null && mounted) {
      await ErrorDialog.show(
        context,
        strings: widget.state.strings,
        code: error.code,
      );
    }
  }

  Future<void> _continueAsGuest() async {
    if (widget.state.isLoading) return;

    setState(() => _submittingGuest = true);
    AppException? error;
    try {
      await widget.state.continueAsGuest();
    } on AppException catch (e) {
      error = e;
    } finally {
      if (mounted) {
        setState(() => _submittingGuest = false);
      }
    }

    if (error != null && mounted) {
      await ErrorDialog.show(
        context,
        strings: widget.state.strings,
        code: error.code,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final strings = state.strings;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isRegister = _tab == _AuthTab.register;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final padding = wattPagePadding(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: wattMaxContentWidth),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: ThemeToggle(
                      strings: strings,
                      onToggle: state.toggleTheme,
                    ),
                  ),
                  const SizedBox(height: wattSpaceSm),
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(wattRadiusLg),
                      ),
                      child: Icon(
                        Icons.bolt_rounded,
                        color: colors.onPrimary,
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: wattSpaceMd),
                  Text(
                    strings.appName,
                    style: textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: wattSpaceXs),
                  Text(
                    strings.tagline,
                    style: textTheme.bodyLarge!
                        .copyWith(color: colors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: wattSpaceLg),
                  HeroImage(hidden: keyboardOpen),
                  LanguageSwitcher.segmented(
                    current: state.language,
                    onChanged: state.setLanguage,
                  ),
                  const SizedBox(height: wattSpaceLg),
                  PillTabs<_AuthTab>(
                    values: _AuthTab.values,
                    selected: _tab,
                    labelBuilder: (tab) => tab == _AuthTab.signIn
                        ? strings.tabSignIn
                        : strings.tabRegister,
                    onChanged: _switchTab,
                  ),
                  const SizedBox(height: wattSpaceLg),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isRegister) ...[
                          TextFormField(
                            key: const ValueKey('auth_name'),
                            controller: _nameController,
                            autofocus: true,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: strings.fieldName,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return strings.requiredField;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: wattSpaceMd),
                        ],
                        TextFormField(
                          key: const ValueKey('auth_email'),
                          controller: _emailController,
                          autofocus: !isRegister,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: strings.fieldEmail,
                          ),
                          validator: (value) {
                            final trimmed = value?.trim() ?? '';
                            if (trimmed.isEmpty) {
                              return strings.requiredField;
                            }
                            if (!_emailPattern.hasMatch(trimmed)) {
                              return strings.invalidEmail;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: wattSpaceMd),
                        TextFormField(
                          key: const ValueKey('auth_password'),
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: strings.fieldPassword,
                            helperText:
                                isRegister ? strings.passwordHint : null,
                            suffixIcon: IconButton(
                              constraints: const BoxConstraints(
                                minWidth: wattMinTouchTarget,
                                minHeight: wattMinTouchTarget,
                              ),
                              tooltip: _obscurePassword
                                  ? strings.tooltipShowPassword
                                  : strings.tooltipHidePassword,
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_rounded
                                    : Icons.visibility_off_rounded,
                              ),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return strings.requiredField;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: wattSpaceLg),
                        PrimaryButton.filled(
                          label: isRegister
                              ? strings.buttonCreateAccount
                              : strings.buttonSignIn,
                          isLoading: _submittingAuth,
                          onPressed: state.isLoading ? null : _submit,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: wattSpaceLg),
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: wattSpaceMd,
                        ),
                        child: Text(
                          strings.dividerOr,
                          style: textTheme.bodySmall,
                        ),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: wattSpaceLg),
                  PrimaryButton.outlined(
                    label: strings.buttonContinueGuest,
                    isLoading: _submittingGuest,
                    onPressed: state.isLoading ? null : _continueAsGuest,
                  ),
                  const SizedBox(height: wattSpaceSm),
                  Text(
                    strings.guestNote,
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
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
