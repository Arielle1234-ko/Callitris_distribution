import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:callitris/utils/appTheme.dart';
import 'package:callitris/screens/auth/login_screen.dart';
import 'package:callitris/utils/navigation_service.dart';

import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _telephoneController = TextEditingController();
  // final _emailController = TextEditingController();
  final _villeController = TextEditingController();
  final _communeController = TextEditingController();
  // final _passwordController = TextEditingController();
  // final _confirmPasswordController = TextEditingController();

  // DateTime? _dateNaissance;
  String _sexe = 'Homme';
  // bool _obscurePassword = true;
  // bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _acceptTerms = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 2;

  // Variables pour les localités et zones
  List<Map<String, dynamic>> _localites = [];
  List<Map<String, dynamic>> _zones = [];
  String? _selectedLocalId;
  String? _selectedZoneId;
  final _domicileController = TextEditingController();
  final _fonctionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_animationController);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();

    // Charger les localités et zones
    _loadLocalitesAndZones();
  }

  Future<void> _loadLocalitesAndZones() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final localites = await AuthService.getLocalites();
      final zones = await AuthService.getZones();

      print('Localités chargées: ${localites.length}');
      print('Zones chargées: ${zones.length}');

      setState(() {
        _localites = localites;
        _zones = zones;
        _isLoading = false;
      });
    } catch (e) {
      print('Erreur lors du chargement des localités et zones: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _telephoneController.dispose();
    // _emailController.dispose();
    _villeController.dispose();
    _communeController.dispose();
    // _passwordController.dispose();
    // _confirmPasswordController.dispose();
    _animationController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // Future<void> _selectDate(BuildContext context) async {
  //   final DateTime? picked = await showDatePicker(
  //     context: context,
  //     initialDate: _dateNaissance ?? DateTime(DateTime.now().year - 18),
  //     firstDate: DateTime(1900),
  //     lastDate: DateTime.now(),
  //     builder: (context, child) {
  //       return Theme(
  //         data: Theme.of(context).copyWith(
  //           colorScheme: ColorScheme.light(
  //             primary: AppTheme.color.primaryColor,
  //             onPrimary: Colors.white,
  //             surface: Colors.white,
  //             onSurface: Colors.black87,
  //           ),
  //           dialogBackgroundColor: Colors.white,
  //           textButtonTheme: TextButtonThemeData(
  //             style: TextButton.styleFrom(
  //               foregroundColor: AppTheme.color.primaryColor,
  //               textStyle: const TextStyle(
  //                 fontWeight: FontWeight.w600,
  //                 fontSize: 14,
  //               ),
  //             ),
  //           ),
  //         ),
  //         child: child!,
  //       );
  //     },
  //   );
  //   if (picked != null && picked != _dateNaissance) {
  //     setState(() {
  //       _dateNaissance = picked;
  //     });
  //   }
  // }

  bool _validateFirstPage() {
    if (_nomController.text.isEmpty ||
        _prenomController.text.isEmpty ||
        _telephoneController.text.isEmpty ) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Veuillez remplir tous les champs obligatoires'),
          backgroundColor: AppTheme.color.redColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return false;
    }
    return true;
  }

  void _nextPage() {
    if (_currentPage == 0 && !_validateFirstPage()) {
      return;
    }

    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentPage++;
      });
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentPage--;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  void _register() async {
    if (_formKey.currentState!.validate()) {
      if (!_acceptTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Veuillez accepter les conditions d\'utilisation',
            ),
            backgroundColor: AppTheme.color.redColor,
          ),
        );
        return;
      }

      if (_selectedLocalId == null || _selectedZoneId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Veuillez sélectionner une localité et une zone',
            ),
            backgroundColor: AppTheme.color.redColor,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        // String? formattedDate;
        // if (_dateNaissance != null) {
        //   formattedDate =
        //       "${_dateNaissance!.year}-${_dateNaissance!.month.toString().padLeft(2, '0')}-${_dateNaissance!.day.toString().padLeft(2, '0')}";
        // }

        print('Données d\'inscription:');
        print('Nom: ${_nomController.text.trim()}');
        print('Prénom: ${_prenomController.text.trim()}');
        print('Téléphone: ${_telephoneController.text.trim()}');
        print('Localité ID: $_selectedLocalId');
        print('Zone ID: $_selectedZoneId');
        // print('Date de naissance: $formattedDate');

        final result = await AuthService.registerClient(
          nom: _nomController.text.trim(),
          prenom: _prenomController.text.trim(),
          telephone: _telephoneController.text.trim(),
          localId: _selectedLocalId!,
          zoneId: _selectedZoneId!,
          domicile: _domicileController.text.trim(),
          sexe: _sexe,
          fonction: _fonctionController.text.trim(),
          // email: _emailController.text.trim(),
          // dateNaissance: formattedDate,
        );

        setState(() {
          _isLoading = false;
        });

        if (result['success'] == true) {
          if (mounted) {
            await _showSuccessDialog(result['code_client'] ?? 'N/A');
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  result['message'] ?? 'Erreur lors de l\'inscription',
                ),
                backgroundColor: AppTheme.color.redColor,
                duration: const Duration(seconds: 5),
              ),
            );
          }
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: ${e.toString()}'),
              backgroundColor: AppTheme.color.redColor,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppTheme.color.primaryColor,
            size: 20,
          ),
          onPressed: _previousPage,
        ),
        title: Text(
          'Inscription',
          style: TextStyle(
            color: AppTheme.color.primaryColor,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              children: [
                // Indicateur de progression
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Row(
                    children: List.generate(
                      _totalPages,
                      (index) => Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color:
                                index <= _currentPage
                                    ? AppTheme.color.primaryColor
                                    : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Formulaire d'inscription
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },
                      children: [
                        _buildPersonalInfoPage(),
                        _buildLocationAndPasswordPage(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPersonalInfoPage() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informations personnelles',
            style: TextStyle(
              color: AppTheme.color.primaryColor,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Veuillez remplir vos informations personnelles pour créer votre compte',
            style: TextStyle(
              color: AppTheme.color.brunGris,
              fontSize: 15,
              height: 1.4,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 32),

          // Nom
          _buildInputField(
            controller: _nomController,
            label: 'Nom',
            icon: Icons.person_outline_rounded,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez entrer votre nom';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Prénom
          _buildInputField(
            controller: _prenomController,
            label: 'Prénom',
            icon: Icons.person_outline_rounded,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez entrer votre prénom';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Téléphone
          _buildInputField(
            controller: _telephoneController,
            label: 'Numéro de téléphone',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Veuillez entrer votre numéro de téléphone';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Email (facultatif)
          // _buildInputField(
          //   controller: _emailController,
          //   label: 'Email (facultatif)',
          //   icon: Icons.email_outlined,
          //   keyboardType: TextInputType.emailAddress,
          // ),
          // const SizedBox(height: 16),

          // Date de naissance
          // GestureDetector(
          //   onTap: () => _selectDate(context),
          //   child: AbsorbPointer(
          //     child: _buildInputField(
          //       controller: TextEditingController(
          //         text:
          //             _dateNaissance == null
          //                 ? ''
          //                 : '${_dateNaissance!.day}/${_dateNaissance!.month}/${_dateNaissance!.year}',
          //       ),
          //       label: 'Date de naissance',
          //       icon: Icons.calendar_today_outlined,
          //       suffixIcon: Icon(
          //         Icons.arrow_drop_down,
          //         color: AppTheme.color.primaryColor,
          //       ),
          //       validator: (value) {
          //         if (_dateNaissance == null) {
          //           return 'Veuillez sélectionner votre date de naissance';
          //         }
          //         return null;
          //       },
          //     ),
          //   ),
          // ),
          const SizedBox(height: 16),

          // Sexe
          _buildDropdownField(
            value: _sexe,
            label: 'Sexe',
            icon: Icons.wc_outlined,
            items: ['Homme', 'Femme'],
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _sexe = newValue;
                });
              }
            },
          ),
          const SizedBox(height: 32),

          // Bouton suivant
          _buildActionButton(
            label: 'Suivant',
            onPressed: _nextPage,
            showArrow: true,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLocationAndPasswordPage() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Localisation et sécurité',
            style: TextStyle(
              color: AppTheme.color.primaryColor,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Complétez votre profil et sécurisez votre compte',
            style: TextStyle(
              color: AppTheme.color.brunGris,
              fontSize: 15,
              height: 1.4,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 32),

          // Localité
          _isLoading
              ? Center(child: CircularProgressIndicator())
              : DropdownButtonFormField<String>(
                value: _selectedLocalId,
                hint: const Text('Sélectionnez une localité'),
                decoration: InputDecoration(
                  labelText: 'Localité',
                  labelStyle: TextStyle(
                    color: AppTheme.color.brunGris,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12),
                    child: Icon(
                      Icons.location_city_outlined,
                      color: AppTheme.color.primaryColor,
                      size: 22,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: AppTheme.color.primaryColor,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                items:
                    _localites.isEmpty
                        ? [
                          const DropdownMenuItem<String>(
                            value: '0',
                            child: Text('Aucune localité disponible'),
                          ),
                        ]
                        : _localites.map<DropdownMenuItem<String>>((
                          Map<String, dynamic> localite,
                        ) {
                          return DropdownMenuItem<String>(
                            value: localite['id'],
                            child: Text(localite['libelle']),
                          );
                        }).toList(),
                onChanged: (String? newValue) {
                  print('Localité sélectionnée: $newValue');
                  setState(() {
                    _selectedLocalId = newValue;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty || value == '0') {
                    return 'Veuillez sélectionner une localité';
                  }
                  return null;
                },
              ),
          const SizedBox(height: 16),

          // Zone
          _isLoading
              ? Center(child: CircularProgressIndicator())
              : DropdownButtonFormField<String>(
                value: _selectedZoneId,
                hint: const Text('Sélectionnez une zone'),
                decoration: InputDecoration(
                  labelText: 'Zone',
                  labelStyle: TextStyle(
                    color: AppTheme.color.brunGris,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 12),
                    child: Icon(
                      Icons.map_outlined,
                      color: AppTheme.color.primaryColor,
                      size: 22,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: AppTheme.color.primaryColor,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                items:
                    _zones.isEmpty
                        ? [
                          const DropdownMenuItem<String>(
                            value: '0',
                            child: Text('Aucune zone disponible'),
                          ),
                        ]
                        : _zones.map<DropdownMenuItem<String>>((
                          Map<String, dynamic> zone,
                        ) {
                          return DropdownMenuItem<String>(
                            value: zone['id'],
                            child: Text(zone['libelle']),
                          );
                        }).toList(),
                onChanged: (String? newValue) {
                  print('Zone sélectionnée: $newValue');
                  setState(() {
                    _selectedZoneId = newValue;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty || value == '0') {
                    return 'Veuillez sélectionner une zone';
                  }
                  return null;
                },
              ),
          const SizedBox(height: 16),

          // Domicile
          _buildInputField(
            controller: _domicileController,
            label: 'Domicile',
            icon: Icons.home_outlined,
          ),
          const SizedBox(height: 16),

          // Fonction
          _buildInputField(
            controller: _fonctionController,
            label: 'Fonction/Profession',
            icon: Icons.work_outline,
          ),
          const SizedBox(height: 16),

          // Mot de passe
          // _buildInputField(
          //   controller: _passwordController,
          //   label: 'Mot de passe',
          //   icon: Icons.lock_outline_rounded,
          //   obscureText: _obscurePassword,
          //   suffixIcon: IconButton(
          //     icon: Icon(
          //       _obscurePassword
          //           ? Icons.visibility_outlined
          //           : Icons.visibility_off_outlined,
          //       color: AppTheme.color.brunGris,
          //       size: 20,
          //     ),
          //     onPressed: () {
          //       setState(() {
          //         _obscurePassword = !_obscurePassword;
          //       });
          //     },
          //   ),
          //   validator: (value) {
          //     if (value == null || value.isEmpty) {
          //       return 'Veuillez entrer un mot de passe';
          //     }
          //     if (value.length < 6) {
          //       return 'Le mot de passe doit contenir au moins 6 caractères';
          //     }
          //     return null;
          //   },
          // ),
          // const SizedBox(height: 16),

          // // Confirmation du mot de passe
          // _buildInputField(
          //   controller: _confirmPasswordController,
          //   label: 'Confirmer le mot de passe',
          //   icon: Icons.lock_outline_rounded,
          //   obscureText: _obscureConfirmPassword,
          //   suffixIcon: IconButton(
          //     icon: Icon(
          //       _obscureConfirmPassword
          //           ? Icons.visibility_outlined
          //           : Icons.visibility_off_outlined,
          //       color: AppTheme.color.brunGris,
          //       size: 20,
          //     ),
          //     onPressed: () {
          //       setState(() {
          //         _obscureConfirmPassword = !_obscureConfirmPassword;
          //       });
          //     },
          //   ),
          //   validator: (value) {
          //     if (value == null || value.isEmpty) {
          //       return 'Veuillez confirmer votre mot de passe';
          //     }
          //     if (value != _passwordController.text) {
          //       return 'Les mots de passe ne correspondent pas';
          //     }
          //     return null;
          //   },
          // ),
          // const SizedBox(height: 24),

          // Conditions d'utilisation
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _acceptTerms,
                  onChanged: (value) {
                    setState(() {
                      _acceptTerms = value ?? false;
                    });
                  },
                  activeColor: AppTheme.color.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _acceptTerms = !_acceptTerms;
                    });
                  },
                  child: Text(
                    'J\'accepte les conditions d\'utilisation et la politique de confidentialité',
                    style: TextStyle(
                      color: AppTheme.color.brunGris,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Bouton d'inscription
          _buildActionButton(
            label: 'S\'inscrire',
            onPressed: _register,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF2E3A59),
          letterSpacing: -0.2,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: AppTheme.color.brunGris,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 12),
            child: Icon(icon, color: AppTheme.color.primaryColor, size: 22),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 50),
          suffixIcon:
              suffixIcon != null
                  ? Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: suffixIcon,
                  )
                  : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppTheme.color.primaryColor,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppTheme.color.redColor, width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppTheme.color.redColor, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
          filled: true,
          fillColor: Colors.white,
          errorStyle: TextStyle(
            color: AppTheme.color.redColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildDropdownField({
    required String value,
    required String label,
    required IconData icon,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        onChanged: onChanged,
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppTheme.color.primaryColor,
          size: 24,
        ),
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF2E3A59),
          letterSpacing: -0.2,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: AppTheme.color.brunGris,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 12),
            child: Icon(icon, color: AppTheme.color.primaryColor, size: 22),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 50),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppTheme.color.primaryColor,
              width: 1.5,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(16),
        items:
            items.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2E3A59),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
    bool isLoading = false,
    bool showArrow = false,
  }) {
    return Container(
      height: 60,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.color.primaryColor,
            Color(0xFF0052CC), // Version plus foncée
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.color.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(16),
          splashColor: Colors.white.withOpacity(0.1),
          highlightColor: Colors.white.withOpacity(0.05),
          child: Ink(
            child: Center(
              child:
                  isLoading
                      ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                      : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          if (showArrow) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ],
                        ],
                      ),
            ),
          ),
        ),
      ),
    );
  }

  // Méthode pour afficher un dialogue de succès après l'inscription
  Future<void> _showSuccessDialog(String codeClient) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Inscription réussie !',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  'Votre compte a été créé avec succès. Votre code client est:',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.color.brunGris,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.color.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.color.primaryColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    codeClient,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.color.primaryColor,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.color.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      'Se connecter',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
