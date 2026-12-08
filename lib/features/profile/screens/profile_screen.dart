import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/fade_slide.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  Future<void> _openSheet(Widget sheet) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => sheet,
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Cerrar sesión'),
        content: const Text(
          'Tus análisis seguirán guardados en este teléfono para cuando '
          'vuelvas a entrar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final name = (user?.name.isNotEmpty ?? false) ? user!.name : 'Usuario';
    final email = user?.email ?? '';
    final initial = name.trim().isEmpty ? 'U' : name.trim()[0].toUpperCase();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            const FadeSlide(
              child: PageHeader(
                title: 'Perfil',
                subtitle: 'Tu cuenta y ajustes de la app',
              ),
            ),
            const SizedBox(height: 24),
            FadeSlide(
              delay: const Duration(milliseconds: 100),
              child: SectionCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primaryLight,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const FadeSlide(
              delay: Duration(milliseconds: 160),
              child: _SectionTitle('Cuenta'),
            ),
            const SizedBox(height: 10),
            FadeSlide(
              delay: const Duration(milliseconds: 200),
              child: SectionCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    _OptionTile(
                      icon: Icons.badge_outlined,
                      title: 'Cambiar nombre',
                      subtitle: 'Necesita internet',
                      onTap: () => _openSheet(_NameSheet(initialName: name)),
                    ),
                    const _TileDivider(),
                    _OptionTile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Cambiar contraseña',
                      subtitle: 'Necesita internet',
                      onTap: () => _openSheet(_PasswordSheet(email: email)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const FadeSlide(
              delay: Duration(milliseconds: 240),
              child: _SectionTitle('Aplicación'),
            ),
            const SizedBox(height: 10),
            FadeSlide(
              delay: const Duration(milliseconds: 280),
              child: SectionCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    _OptionTile(
                      icon: Icons.help_outline_rounded,
                      title: 'Ayuda',
                      subtitle: 'Cómo tomar buenas fotos y glosario',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.help),
                    ),
                    const _TileDivider(),
                    FutureBuilder<PackageInfo>(
                      future: _packageInfo,
                      builder: (_, snapshot) {
                        final info = snapshot.data;
                        final version = info == null
                            ? '...'
                            : '${info.version} (${info.buildNumber})';
                        return _OptionTile(
                          icon: Icons.info_outline_rounded,
                          title: 'Versión',
                          subtitle: '${AppStrings.appName} $version',
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            FadeSlide(
              delay: const Duration(milliseconds: 320),
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Cerrar sesión'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(
                    color: AppColors.error.withValues(alpha: 0.4),
                  ),
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textLight,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _TileDivider extends StatelessWidget {
  const _TileDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      indent: 64,
      endIndent: 16,
      color: AppColors.fieldFill,
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 13, color: AppColors.textLight),
      ),
      trailing: onTap == null
          ? null
          : const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
    );
  }
}

/// Contenedor común de las hojas inferiores con un título.
class _SheetFrame extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _SheetFrame({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 14, color: AppColors.textLight),
            ),
            const SizedBox(height: 22),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _NameSheet extends StatefulWidget {
  final String initialName;

  const _NameSheet({required this.initialName});

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl = TextEditingController(
    text: widget.initialName == 'Usuario' ? '' : widget.initialName,
  );

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    final ok = await auth.updateName(_nameCtrl.text.trim());
    if (!mounted) return;

    if (ok) {
      Navigator.pop(context);
      AppSnackbar.show(context, 'Nombre actualizado.');
    } else {
      AppSnackbar.show(
        context,
        auth.errorMessage ?? 'No se pudo cambiar el nombre.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return _SheetFrame(
      title: 'Cambiar nombre',
      subtitle: 'Así te saludará la app.',
      children: [
        Form(
          key: _formKey,
          child: CustomTextField(
            controller: _nameCtrl,
            label: 'Nombre completo',
            icon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.done,
            validator: Validators.name,
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(label: 'Guardar', isLoading: isLoading, onPressed: _save),
      ],
    );
  }
}

class _PasswordSheet extends StatefulWidget {
  final String email;

  const _PasswordSheet({required this.email});

  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    final ok = await auth.changePassword(
      currentPassword: _currentCtrl.text,
      newPassword: _newCtrl.text,
    );
    if (!mounted) return;

    if (ok) {
      Navigator.pop(context);
      AppSnackbar.show(context, 'Contraseña actualizada.');
    } else {
      AppSnackbar.show(
        context,
        auth.errorMessage ?? 'No se pudo cambiar la contraseña.',
        isError: true,
      );
    }
  }

  Future<void> _sendResetEmail() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.sendPasswordReset(widget.email);
    if (!mounted) return;

    if (ok) {
      Navigator.pop(context);
      AppSnackbar.show(
        context,
        'Te enviamos un enlace a ${widget.email} para crear una nueva '
        'contraseña.',
      );
    } else {
      AppSnackbar.show(
        context,
        auth.errorMessage ?? 'No se pudo enviar el correo.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return _SheetFrame(
      title: 'Cambiar contraseña',
      subtitle: 'Por seguridad, primero confirma tu contraseña actual.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _currentCtrl,
                label: 'Contraseña actual',
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                validator: Validators.password,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _newCtrl,
                label: 'Nueva contraseña',
                icon: Icons.lock_reset_rounded,
                isPassword: true,
                validator: Validators.password,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _confirmCtrl,
                label: 'Confirmar nueva contraseña',
                icon: Icons.lock_reset_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: Validators.confirmPassword(() => _newCtrl.text),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Guardar contraseña',
          isLoading: isLoading,
          onPressed: _save,
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: isLoading ? null : _sendResetEmail,
            child: const Text(
              '¿No la recuerdas? Enviar correo de restablecimiento',
            ),
          ),
        ),
      ],
    );
  }
}
