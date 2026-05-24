import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../auth/auth_api_client.dart';
import '../auth/auth_session.dart';
import '../theme/app_theme.dart';
import 'signup_step1_screen.dart';

class LoginCinScreen extends StatefulWidget {
  static const routeName = '/login-cin';

  const LoginCinScreen({super.key});

  @override
  State<LoginCinScreen> createState() => _LoginCinScreenState();
}

class _LoginCinScreenState extends State<LoginCinScreen> {
  final _cinController = TextEditingController();
  final _dateController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  File? _cinImage;
  bool _isLoading = false;

  static const Color _darkGreen = Color(0xFF006B3F);
  static const Color _lightBackground = Color(0xFFF3FAF6);
  static const Color _fieldBorder = Color(0xFFD7E8DE);
  static const Color _mutedText = Color(0xFF7C9085);
  static const Color _gold = Color(0xFFD6A84F);
  static const Color _warningBg = Color(0xFFFFF8EA);
  static const Color _warningBorder = Color(0xFFEEDDB6);
  static const Color _warningText = Color(0xFF8B7333);

  @override
  void dispose() {
    _cinController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickCinImage(ImageSource source) async {
    final image = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );

    if (image == null) return;

    setState(() => _cinImage = File(image.path));
  }

  Future<void> _loginWithCin() async {
    final cin = _cinController.text.trim().toUpperCase();
    final dateNaissance = _dateController.text.trim();

    if (cin.isEmpty || dateNaissance.isEmpty || _cinImage == null) {
      _showMessage('Veuillez saisir la CIN, la date et ajouter une photo');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await AuthApiClient().loginWithCin(
        cin: cin,
        dateNaissance: dateNaissance,
        documentPath: _cinImage!.path,
      );

      AuthSession.saveAuth(response);

      if (!mounted) return;

      final routeName = AuthSession.routeForMode(
        AuthSession.user?['mode_interface'] as String?,
      );

      Navigator.pushNamedAndRemoveUntil(context, routeName, (route) => false);
    } catch (error) {
      if (!mounted) return;
      _showMessage(
        ApiErrorMessages.from(
          error,
          fallback: 'Connexion CIN impossible pour le moment.',
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _scanCard(),
              const SizedBox(height: 18),
              _manualDivider(),
              const SizedBox(height: 14),
              _label('Numéro CIN'),
              const SizedBox(height: 8),
              TextField(
                controller: _cinController,
                textCapitalization: TextCapitalization.characters,
                decoration: _inputDecoration(
                  hint: 'Ex: AB123456',
                  icon: Icons.credit_card_outlined,
                ),
              ),
              const SizedBox(height: 14),
              _label('Date de naissance'),
              const SizedBox(height: 8),
              TextField(
                controller: _dateController,
                keyboardType: TextInputType.datetime,
                decoration: _inputDecoration(
                  hint: 'JJ / MM / AAAA',
                  icon: Icons.calendar_today_outlined,
                ),
              ),
              const SizedBox(height: 18),
              _securityBox(),
              const SizedBox(height: 18),
              _accessButton(),
              const SizedBox(height: 12),
              _signupLink(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scanCard() {
    return InkWell(
      onTap: _isLoading ? null : () => _pickCinImage(ImageSource.camera),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _gold,
            width: 1.2,
            style: BorderStyle.solid,
          ),
        ),
        child: _cinImage == null ? _scanPlaceholder() : _selectedImageView(),
      ),
    );
  }

  Widget _scanPlaceholder() {
    return Column(
      children: [
        SizedBox(
          height: 88,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.badge_outlined,
                size: 34,
                color: Color(0xFFDDE8E2),
              ),
              Positioned(
                top: 4,
                left: 72,
                child: _corner(top: true, left: true),
              ),
              Positioned(
                top: 4,
                right: 72,
                child: _corner(top: true, left: false),
              ),
              Positioned(
                bottom: 4,
                left: 72,
                child: _corner(top: false, left: true),
              ),
              Positioned(
                bottom: 4,
                right: 72,
                child: _corner(top: false, left: false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Placez votre ',
                style: TextStyle(
                  color: _mutedText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextSpan(
                text: 'CIN',
                style: TextStyle(
                  color: _darkGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
              TextSpan(
                text: ' face à la caméra',
                style: TextStyle(
                  color: _mutedText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 3),
        const Text(
          'Remplissage automatique',
          style: TextStyle(
            color: Color(0xFFA5B3AC),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _smallActionButton(
                icon: Icons.photo_camera_outlined,
                label: 'Caméra',
                onTap: () => _pickCinImage(ImageSource.camera),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _smallActionButton(
                icon: Icons.upload_file_outlined,
                label: 'Importer',
                onTap: () => _pickCinImage(ImageSource.gallery),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _selectedImageView() {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.file(
            _cinImage!,
            width: double.infinity,
            height: 150,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _smallActionButton(
                icon: Icons.photo_camera_outlined,
                label: 'Reprendre',
                onTap: () => _pickCinImage(ImageSource.camera),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _smallActionButton(
                icon: Icons.upload_file_outlined,
                label: 'Changer',
                onTap: () => _pickCinImage(ImageSource.gallery),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _corner({required bool top, required bool left}) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(
        painter: _CornerPainter(color: _darkGreen, top: top, left: left),
      ),
    );
  }

  Widget _smallActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: _isLoading ? null : onTap,
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: _darkGreen,
        side: const BorderSide(color: _fieldBorder),
        backgroundColor: const Color(0xFFF8FCFA),
        padding: const EdgeInsets.symmetric(vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _manualDivider() {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: _fieldBorder)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'ou saisir manuellement',
            style: TextStyle(
              color: Color(0xFFA3B2AA),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(child: Container(height: 1, color: _fieldBorder)),
      ],
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF617568),
        fontSize: 13,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFA7B6AE),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      suffixIcon: Icon(icon, color: const Color(0xFFA9B8B0), size: 19),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _fieldBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _darkGreen, width: 1.6),
      ),
    );
  }

  Widget _securityBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _warningBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _warningBorder),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: _gold),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Vos données sont chiffrées et protégées conformément à la réglementation marocaine.',
              style: TextStyle(
                color: _warningText,
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accessButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _loginWithCin,
        style: ElevatedButton.styleFrom(
          backgroundColor: _darkGreen,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.3,
                  color: Colors.white,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline_rounded, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'Vérifier & Accéder',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _signupLink() {
    return Center(
      child: TextButton(
        onPressed: () {
          Navigator.pushNamed(context, SignupStep1Screen.routeName);
        },
        child: const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Pas encore de compte ? ',
                style: TextStyle(
                  color: Color(0xFFA3B2AA),
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: 'S’inscrire',
                style: TextStyle(
                  color: AppColors.highlight,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final bool top;
  final bool left;

  _CornerPainter({required this.color, required this.top, required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();

    if (top && left) {
      path.moveTo(0, size.height);
      path.lineTo(0, 0);
      path.lineTo(size.width, 0);
    } else if (top && !left) {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, size.height);
    } else if (!top && left) {
      path.moveTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.lineTo(0, 0);
    } else {
      path.moveTo(0, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, 0);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.top != top ||
        oldDelegate.left != left;
  }
}
