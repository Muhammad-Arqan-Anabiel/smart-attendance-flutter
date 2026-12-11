import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import '../../utils/date_helper.dart';
import '../../utils/dummy_data.dart';
import '../../utils/validators.dart';
import '../../widgets/app_state_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../auth/login_screen.dart';

/// Halaman Profil pengguna untuk Participant dan Admin (PRD 3.2 & 5.2).
/// Pengguna dapat mengubah nama dan nomor telepon, melihat email/role, serta logout.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.embeddedInTab = false,
    this.onProfileUpdated,
  });

  final bool embeddedInTab;
  final VoidCallback? onProfileUpdated;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _roleController;

  @override
  void initState() {
    super.initState();
    final user = DummyDataStore.instance.currentUser;
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _roleController = TextEditingController(text: user?.roleLabel ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _roleController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    DummyDataStore.instance.updateProfile(
      displayName: _nameController.text,
      phone: _phoneController.text,
    );
    widget.onProfileUpdated?.call();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil diperbarui.')),
    );
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Keluar dari Akun',
      message: 'Apakah Anda yakin ingin keluar dari aplikasi Smart Attendance?',
      confirmLabel: 'Logout',
      isDanger: true,
    );
    if (!confirmed || !mounted) return;

    DummyDataStore.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = DummyDataStore.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: EmptyState(
          title: 'Sesi Berakhir',
          description: 'Silakan login kembali untuk melihat profil Anda.',
        ),
      );
    }

    return Scaffold(
      appBar: ReusableAppBar(
        title: 'Profil Saya',
        automaticallyImplyLeading: !widget.embeddedInTab,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ProfileHeader(user: user),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Akun',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _nameController,
                      label: 'Nama Lengkap',
                      hintText: 'Masukkan nama lengkap',
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (v) =>
                          Validators.validateRequired(v, 'Nama lengkap'),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _phoneController,
                      label: 'Nomor Telepon (Opsional)',
                      hintText: 'Contoh: 081234567890',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: Validators.validatePhoneOptional,
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _emailController,
                      label: 'Email',
                      prefixIcon: Icons.email_outlined,
                      enabled: false,
                      helperText:
                          'Email tidak dapat diubah melalui edit profil.',
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _roleController,
                      label: 'Role Akun',
                      prefixIcon: Icons.verified_user_outlined,
                      enabled: false,
                      helperText:
                          'Role ditetapkan oleh sistem dan tidak dapat diubah sendiri.',
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          size: 16,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Akun dibuat: ${DateHelper.formatDate(user.createdAt)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    CustomButton(
                      label: 'Simpan Perubahan',
                      icon: Icons.save_outlined,
                      onPressed: _saveProfile,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            CustomButton(
              label: 'Logout',
              icon: Icons.logout_rounded,
              variant: CustomButtonVariant.danger,
              onPressed: _logout,
            ),
          ],
        ),
      ),
    );
  }
}
