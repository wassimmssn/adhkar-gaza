import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../services/auth_service.dart';
import 'google_logo_widget.dart';

class GoogleAccountChooserDialog extends StatefulWidget {
  final bool isDark;
  final bool isAr;
  final String lang;

  const GoogleAccountChooserDialog({
    super.key,
    required this.isDark,
    required this.isAr,
    required this.lang,
  });

  @override
  State<GoogleAccountChooserDialog> createState() => _GoogleAccountChooserDialogState();
}

class _GoogleAccountChooserDialogState extends State<GoogleAccountChooserDialog> {
  bool _showForm = false;
  bool _isLoading = false;
  final _nameController = TextEditingController(text: 'Wassim Bousmaa');
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSelect(String name, String email) async {
    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);
    await Future.delayed(const Duration(milliseconds: 500));
    final success = await authService.signInWithGoogle(email: email, displayName: name);
    if (!mounted) return;
    Navigator.of(context).pop();
    if (success && authService.currentUser != null) {
      authService.onUserSignedIn?.call(authService.currentUser!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgCard = widget.isDark ? const Color(0xFF202124) : Colors.white;
    final borderColor = widget.isDark ? const Color(0xFF3C4043) : const Color(0xFFDADCE0);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          decoration: _dialogDecoration(bgCard, borderColor),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: _buildDialogBody(borderColor),
          ),
        ),
      ),
    );
  }

  BoxDecoration _dialogDecoration(Color bgCard, Color borderColor) {
    return BoxDecoration(
      color: bgCard,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: borderColor, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: widget.isDark ? 0.4 : 0.08),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  Widget _buildDialogBody(Color borderColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isLoading)
          const LinearProgressIndicator(
            minHeight: 4,
            backgroundColor: Color(0xFFE8F0FE),
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A73E8)),
          )
        else
          const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Center(child: GoogleLogoWidget(size: 38)),
              const SizedBox(height: 16),
              _showForm ? _buildEmailForm(borderColor) : _buildChooserList(borderColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChooserList(Color borderColor) {
    final textColor = widget.isDark ? const Color(0xFFE8EAED) : const Color(0xFF202124);
    final subtextColor = widget.isDark ? const Color(0xFF9AA0A6) : const Color(0xFF5F6368);
    final font = widget.isAr ? 'Cairo' : 'Roboto';
    return Column(
      children: [
        Text(
          AppStrings.get('dialog_google_title', widget.lang),
          style: TextStyle(fontFamily: font, fontSize: 22, fontWeight: FontWeight.w600, color: textColor),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(AppStrings.get('dialog_google_subtitle', widget.lang), style: TextStyle(fontFamily: font, fontSize: 14, color: subtextColor)),
        const SizedBox(height: 24),
        _buildAccountRows(borderColor, textColor, subtextColor, font),
        const SizedBox(height: 20),
        Text(AppStrings.get('google_privacy_notice', widget.lang), style: TextStyle(fontFamily: font, fontSize: 11.5, color: subtextColor, height: 1.45)),
      ],
    );
  }

  Widget _buildAccountRows(Color borderColor, Color textColor, Color subtextColor, String font) {
    final hoverColor = widget.isDark ? const Color(0xFF303134) : const Color(0xFFF8FAFD);
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: borderColor, width: 0.8), bottom: BorderSide(color: borderColor, width: 0.8)),
      ),
      child: Column(
        children: [
          _buildDefaultAccountRow(hoverColor, textColor, subtextColor, font),
          Divider(height: 1, thickness: 0.8, color: borderColor),
          _buildUseAnotherAccountRow(hoverColor, textColor, subtextColor, font),
        ],
      ),
    );
  }

  Widget _buildDefaultAccountRow(Color hoverColor, Color textColor, Color subtextColor, String font) {
    return InkWell(
      onTap: _isLoading ? null : () => _handleSelect('Wassim Bousmaa', 'wassimbousmaa@gmail.com'),
      hoverColor: hoverColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundColor: Color(0xFF0B57D0),
              child: Text('W', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Wassim Bousmaa', style: TextStyle(fontFamily: font, fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
                  Text('wassimbousmaa@gmail.com', style: TextStyle(fontFamily: 'Roboto', fontSize: 12, color: subtextColor)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFE6F4EA), borderRadius: BorderRadius.circular(12)),
              child: const Text('Google', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF137333))),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUseAnotherAccountRow(Color hoverColor, Color textColor, Color subtextColor, String font) {
    return InkWell(
      onTap: _isLoading ? null : () => setState(() => _showForm = true),
      hoverColor: hoverColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: widget.isDark ? const Color(0xFF303134) : const Color(0xFFF1F3F4),
              child: Icon(Icons.person_add_alt_1_rounded, size: 20, color: subtextColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                AppStrings.get('google_use_another_account', widget.lang),
                style: TextStyle(fontFamily: font, fontSize: 14, fontWeight: FontWeight.w600, color: textColor),
              ),
            ),
            Icon(widget.isAr ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: subtextColor, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailForm(Color borderColor) {
    final textColor = widget.isDark ? const Color(0xFFE8EAED) : const Color(0xFF202124);
    final subtextColor = widget.isDark ? const Color(0xFF9AA0A6) : const Color(0xFF5F6368);
    final font = widget.isAr ? 'Cairo' : 'Roboto';
    return Column(
      children: [
        _buildFormHeader(textColor, subtextColor, font),
        const SizedBox(height: 16),
        _buildTextField(_nameController, AppStrings.get('dialog_google_name_hint', widget.lang), Icons.person_outline_rounded, borderColor, subtextColor),
        const SizedBox(height: 12),
        _buildTextField(_emailController, AppStrings.get('google_enter_email', widget.lang), Icons.mail_outline_rounded, borderColor, subtextColor, isEmail: true),
        const SizedBox(height: 20),
        _buildFormActions(subtextColor, font),
      ],
    );
  }

  Widget _buildFormHeader(Color textColor, Color subtextColor, String font) {
    return Row(
      children: [
        IconButton(
          icon: Icon(widget.isAr ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, color: subtextColor),
          onPressed: () => setState(() => _showForm = false),
          tooltip: 'Retour',
        ),
        const SizedBox(width: 4),
        Text(AppStrings.get('google_use_another_account', widget.lang), style: TextStyle(fontFamily: font, fontSize: 18, fontWeight: FontWeight.w600, color: textColor)),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String label,
    IconData icon,
    Color borderColor,
    Color subtextColor, {
    bool isEmail = false,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
      autofocus: isEmail,
      decoration: InputDecoration(
        labelText: label,
        hintText: isEmail ? 'exemple@gmail.com' : null,
        labelStyle: TextStyle(color: subtextColor, fontSize: 13),
        prefixIcon: Icon(icon, size: 20),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: borderColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0B57D0), width: 2)),
      ),
    );
  }

  Widget _buildFormActions(Color subtextColor, String font) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: () => setState(() => _showForm = false),
          child: Text(AppStrings.get('dialog_google_cancel', widget.lang), style: TextStyle(color: subtextColor, fontFamily: font)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0B57D0),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          onPressed: _submitManualEmail,
          child: Text(AppStrings.get('google_next', widget.lang), style: TextStyle(fontFamily: font, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  void _submitManualEmail() {
    final email = _emailController.text.trim();
    var name = _nameController.text.trim();
    if (email.isEmpty || !email.contains('@')) return;
    if (name.isEmpty) name = email.split('@').first;
    _handleSelect(name, email);
  }
}
