import 'package:flutter/material.dart';
import 'package:callitris/utils/appTheme.dart';
import 'package:callitris/services/auth_service.dart';
import 'package:callitris/screens/auth/login_screen.dart';
import 'package:callitris/screens/profile/personal_info_screen.dart';
import 'package:callitris/utils/image_utils.dart';
import 'package:callitris/screens/profile/help_support_screen.dart';
import 'package:callitris/screens/profile/about_screen.dart';
import 'package:callitris/screens/profile/security_screen.dart';
import 'package:callitris/screens/profile/notifications_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:convert';

import '../../utils/navigation_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  Map<String, dynamic> _userData = {};
  bool _isLoading = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _loadUserData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final userData = await AuthService.getUserData();

    if (userData != null) {
      setState(() {
        _userData = userData;
        _isLoading = false;
      });
      _animationController.forward();
    } else {
      // Fallback pour les anciennes installations qui n'ont pas userData
      final phoneNumber = await AuthService.getLoggedInPhoneNumber();
      setState(() {
        _userData = {'telephone_client': phoneNumber};
        _isLoading = false;
      });
      _animationController.forward();
    }
  }

  // Méthode pour formater les valeurs nulles ou vides
  String _formatValue(dynamic value) {
    if (value == null || value.toString().trim().isEmpty || value.toString().trim() == ' ') {
      return 'Non renseigné';
    }
    return value.toString();
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Déconnexion',
          style: TextStyle(
            color: AppTheme.color.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text(
              'Annuler',
              style: TextStyle(color: AppTheme.color.brunGris),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              // Fermer la boîte de dialogue
              Navigator.pop(context);

              // Afficher un indicateur de chargement
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (BuildContext context) {
                  return Dialog(
                    backgroundColor: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(
                            'Déconnexion en cours...',
                            style: TextStyle(
                              color: AppTheme.color.textColor,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );

              try {
                // Effectuer la déconnexion
                await AuthService.logout();

                if (mounted) {
                  // Fermer le dialogue de chargement et rediriger vers l'écran de connexion
                  Navigator.of(context).pop();

                  // Utiliser le service de navigation pour une redirection plus fiable
                  routeAndRemoveUntil(context, const LoginScreen());
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop(); // Fermer le dialogue de chargement

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Erreur lors de la déconnexion. Veuillez réessayer.',
                      ),
                      backgroundColor: AppTheme.color.redColor,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.color.redColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );
  }

  // Méthode pour obtenir les initiales du nom
  String _getInitials() {
    String prenom = _userData['prenom_client']?.toString() ?? '';
    String nom = _userData['nom_client']?.toString() ?? '';

    if (prenom.isEmpty && nom.isEmpty) {
      return 'U';
    }

    String initials = '';
    if (prenom.isNotEmpty) {
      initials += prenom[0];
    }
    if (nom.isNotEmpty) {
      initials += nom[0];
    }

    return initials.toUpperCase();
  }

  // Méthode pour formater le nom complet
  String _formatUserName() {
    String prenom = _userData['prenom_client']?.toString() ?? '';
    String nom = _userData['nom_client']?.toString() ?? '';

    if (prenom.isEmpty && nom.isEmpty) {
      return 'Utilisateur';
    }

    return '$prenom $nom'.trim();
  }

  // Méthode pour formater la date
  String _formatDate(dynamic dateStr) {
    if (dateStr == null || dateStr.toString().isEmpty) {
      return DateTime.now().year.toString();
    }

    try {
      final parts = dateStr.toString().split('-');
      if (parts.length == 3) {
        return parts[0]; // Année
      }
    } catch (e) {
      print('Erreur lors du formatage de la date: $e');
    }

    return DateTime.now().year.toString();
  }

  void _showQrCodeDialog() {
    final String codeClient = _userData['code_client']?.toString() ?? '';
    
    if (codeClient.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Code client non disponible'),
          backgroundColor: AppTheme.color.redColor,
        ),
      );
      return;
    }
    
    // Créer un JSON avec les informations essentielles
    final Map<String, dynamic> qrData = {
      'code_client': codeClient,
      'telephone': _userData['telephone_client']?.toString() ?? '',
      'nom': _userData['nom_client']?.toString() ?? '',
      'prenom': _userData['prenom_client']?.toString() ?? '',
      'type': 'callitris_client',
    };
    
    // Convertir en JSON
    final String qrDataString = jsonEncode(qrData);
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mon QR Code',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.color.primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Scannez ce code pour partager vos informations',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.color.brunGris,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: QrImageView(
                  data: qrDataString,
                  version: QrVersions.auto,
                  size: 200,
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.color.primaryColor,
                  embeddedImage: const AssetImage('assets/images/logo_small.png'),
                  embeddedImageStyle: QrEmbeddedImageStyle(
                    size: const Size(40, 40),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Code client: $codeClient',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_formatUserName()}',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.color.brunGris,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.color.brunGris,
                      side: BorderSide(color: AppTheme.color.brunGris),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Fermer'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      // Fonctionnalité de partage à implémenter ultérieurement
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Fonctionnalité de partage à venir'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('Partager'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.color.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Mon Profil',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.qr_code,
              color: AppTheme.color.primaryColor,
            ),
            onPressed: _showQrCodeDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),

                    // Avatar
                    _userData['photo'] != null && _userData['photo'].toString().isNotEmpty
                        ? CircleAvatar(
                            radius: 50,
                            backgroundColor: AppTheme.color.primaryColor.withOpacity(0.1),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: ImageUtils.networkImageWithErrorHandling(
                                imageUrl: _userData['photo'].toString(),
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                placeholderColor: AppTheme.color.primaryColor.withOpacity(0.1),
                              ),
                            ),
                          )
                        : CircleAvatar(
                            radius: 50,
                            backgroundColor: AppTheme.color.primaryColor.withOpacity(0.1),
                            child: Text(
                              _getInitials(),
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.color.primaryColor,
                              ),
                            ),
                          ),
                    const SizedBox(height: 16),

                    // Nom et prénom de l'utilisateur
                    Text(
                      _formatUserName(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Numéro de téléphone
                    Text(
                      _userData['telephone_client'] ?? 'Numéro non disponible',
                      style: TextStyle(
                        color: AppTheme.color.brunGris,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Code client
                    Text(
                      'Code client: ${_userData['code_client'] ?? 'Non disponible'}',
                      style: TextStyle(
                        color: AppTheme.color.brunGris,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Date d'inscription
                    Text(
                      'Membre depuis ${_formatDate(_userData['date_ajout'])}',
                      style: TextStyle(
                        color: AppTheme.color.brunGris,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Options du profil
                    _buildProfileOption(
                      icon: Icons.person_outline,
                      title: 'Informations personnelles',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PersonalInfoScreen(),
                          ),
                        );
                      },
                    ),
                    _buildProfileOption(
                      icon: Icons.qr_code,
                      title: 'Mon QR Code',
                      onTap: _showQrCodeDialog,
                    ),
                    _buildProfileOption(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NotificationsScreen(),
                          ),
                        );
                      },
                    ),
                    _buildProfileOption(
                      icon: Icons.security_outlined,
                      title: 'Sécurité',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SecurityScreen(),
                          ),
                        );
                      },
                    ),
                    _buildProfileOption(
                      icon: Icons.help_outline,
                      title: 'Aide et support',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HelpSupportScreen(),
                          ),
                        );
                      },
                    ),
                    _buildProfileOption(
                      icon: Icons.info_outline,
                      title: 'À propos',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AboutScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Bouton de déconnexion
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ElevatedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout),
                        label: const Text('Déconnexion'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.color.redColor.withOpacity(0.1),
                          foregroundColor: AppTheme.color.redColor,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.color.primaryColor,
            Color.lerp(AppTheme.color.primaryColor, Colors.black, 0.3) ?? AppTheme.color.primaryColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.color.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _userData['photo'] != null && _userData['photo'].toString().isNotEmpty
                  ? Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: ImageUtils.networkImageWithErrorHandling(
                          imageUrl: _userData['photo'].toString(),
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          placeholderColor: Colors.white,
                        ),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white,
                        child: Text(
                          _getInitials(),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.color.primaryColor,
                          ),
                        ),
                      ),
                    ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_formatValue(_userData['prenom_client'])} ${_formatValue(_userData['nom_client'])}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.phone_android,
                          color: Colors.white.withOpacity(0.8),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatValue(_userData['telephone_client']),
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.work_outline,
                          color: Colors.white.withOpacity(0.8),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatValue(_userData['fonction_client']),
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.verified_user, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Code client: ${_formatValue(_userData['code_client'])}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.color.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.color.primaryColor, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: AppTheme.color.brunGris,
          size: 16,
        ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
