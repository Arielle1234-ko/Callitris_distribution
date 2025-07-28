import 'package:callitris/screens/carnet/carnet_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:callitris/utils/appTheme.dart';
import 'package:callitris/services/carnet_service.dart';
import 'package:callitris/services/auth_service.dart';

import 'carnet_elements_screen.dart';

class CarnetScreen extends StatefulWidget {
  const CarnetScreen({super.key});

  @override
  State<CarnetScreen> createState() => _CarnetScreenState();
}

class _CarnetScreenState extends State<CarnetScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _carnetCategories = [];
  String? _selectedCarnetId;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadCarnetCategories();
  }

  // Méthode pour traiter les éléments du carnet selon la structure de la réponse API
  // Méthode pour traiter les éléments du carnet selon la structure de la réponse API
List<Map<String, dynamic>> _processCarnetElements(dynamic data) {
  print("Structure des données reçues: ${data.runtimeType}");
  
  if (data is List && data.isNotEmpty) {
    if (data[0] is List) {
      // Structure observée dans votre réponse: [ [ {item1}, {item2}, ... ] ]
      print("Structure détectée: liste de listes");
      return List<Map<String, dynamic>>.from(data[0]);
    } else {
      // Structure alternative: [ {item1}, {item2}, ... ]
      print("Structure détectée: liste simple");
      return List<Map<String, dynamic>>.from(data);
    }
  } else if (data is Map && data.containsKey('id_kit')) {
    // Structure pour un seul élément: { id_kit: ..., ... }
    print("Structure détectée: élément unique");
    return [Map<String, dynamic>.from(data)];
  } else {
    // Aucun élément trouvé ou format non reconnu
    print("Structure non reconnue ou vide");
    return [];
  }
}

  Future<void> _loadCarnetCategories() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    final result = await CarnetService.getCarnetCategories();

    if (result['success']) {
      final data = result['data'];

      // Déboguer la structure des données
      _debugPrintDataStructure(data);

      // Vérifier les différentes structures possibles de la réponse
      if (data.containsKey('catégories')) {
        setState(() {
          _carnetCategories = List<Map<String, dynamic>>.from(
            data['catégories'],
          );
          _isLoading = false;
        });
      } else if (data.containsKey('categories')) {
        // Alternative si la clé est sans accent
        setState(() {
          _carnetCategories = List<Map<String, dynamic>>.from(
            data['categories'],
          );
          _isLoading = false;
        });
      } else if (data is List) {
        // Si les données sont directement une liste
        setState(() {
          _carnetCategories = List<Map<String, dynamic>>.from(data);
          _isLoading = false;
        });
      } else {
        // Essayer de trouver une clé qui pourrait contenir les catégories
        bool foundCategories = false;
        data.forEach((key, value) {
          if (value is List && !foundCategories) {
            setState(() {
              _carnetCategories = List<Map<String, dynamic>>.from(value);
              _isLoading = false;
              foundCategories = true;
            });
          }
        });

        if (!foundCategories) {
          setState(() {
            _isLoading = false;
            _hasError = true;
            _errorMessage =
                'Structure de données non reconnue. Veuillez contacter le support.';
          });
        }
      }
    } else {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = result['message'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Carnet',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppTheme.color.textColor,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body:
          _isLoading
              ? _buildLoadingState()
              : _hasError
              ? _buildErrorState()
              : _carnetCategories.isEmpty
              ? _buildEmptyState()
              : _buildCarnetCategoriesList(),
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildErrorState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
            const SizedBox(height: 24),
            Text(
              'Erreur de chargement',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.textColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage,
              style: TextStyle(fontSize: 16, color: AppTheme.color.brunGris),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton(
                onPressed: _loadCarnetCategories,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.color.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Réessayer',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'Aucun carnet disponible',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.textColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune catégorie de carnet n\'est disponible actuellement',
              style: TextStyle(fontSize: 16, color: AppTheme.color.brunGris),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton(
                onPressed: _loadCarnetCategories,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.color.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Actualiser',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarnetCategoriesList() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec icône
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.color.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  color: AppTheme.color.primaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catégories de carnets',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.color.textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sélectionnez une catégorie pour voir les détails',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.color.brunGris,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Liste de carnets (au lieu de la grille)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _carnetCategories.length,
            itemBuilder: (context, index) {
              final category = _carnetCategories[index];
              final isSelected =
                  _selectedCarnetId == category['id_carnet']?.toString();

              return _buildCarnetCategoryCard(category, isSelected);
            },
          ),

          const SizedBox(height: 24),

          // Bouton d'actualisation
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _loadCarnetCategories,
              icon: const Icon(Icons.refresh),
              label: const Text(
                'Actualiser les Carnets',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarnetCategoryCard(
    Map<String, dynamic> category,
    bool isSelected,
  ) {
    // Extraire les valeurs avec des fallbacks
    final String id =
        category['id_carnet']?.toString() ??
        category['id']?.toString() ??
        'ID inconnu';

    final String name =
        category['nom_carnet'] ??
        category['nom'] ??
        category['name'] ??
        'Carnet sans nom';

    // Description ou sous-titre (utiliser une valeur par défaut si non disponible)
    final String description =
        category['description'] ??
        category['details'] ??
        'Appuyez pour voir les détails';

    // Générer une couleur basée sur l'ID
    final int colorSeed = id.hashCode;
    final List<Color> iconColors = [
      Color(0xFF5E72E4), // Bleu Djamo
      Color(0xFF11CDEF), // Bleu clair
      Color(0xFFFB6340), // Orange
      Color(0xFF2DCE89), // Vert
      Color(0xFFF5365C), // Rose
      Color(0xFFFFD600), // Jaune
    ];

    // Icônes variées pour les carnets
    final List<IconData> cardIcons = [
      Icons.book,
      Icons.menu_book,
      Icons.library_books,
      Icons.auto_stories,
      Icons.chrome_reader_mode,
      Icons.import_contacts,
    ];

    final Color iconColor = iconColors[colorSeed % iconColors.length];
    final IconData cardIcon = cardIcons[colorSeed % cardIcons.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? iconColor.withOpacity(0.08) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? iconColor : Colors.grey.shade200,
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
  onTap: () async {
    setState(() {
      _selectedCarnetId = id;
    });

    // Afficher un indicateur de chargement
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    // Récupérer les éléments du carnet directement
    final result = await CarnetService.getCarnetElements(id);

    // Fermer l'indicateur de chargement
    Navigator.pop(context);

    if (result['success']) {
      // Naviguer vers l'écran des éléments du carnet avec les éléments préchargés
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CarnetElementsScreen(
            carnetId: id,
            carnetName: name,
            carnetData: category,
            preloadedElements: _processCarnetElements(result['data']),
          ),
        ),
      );
    } else {
      // En cas d'erreur, naviguer quand même vers l'écran des éléments
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CarnetElementsScreen(
            carnetId: id,
            carnetName: name,
            carnetData: category,
          ),
        ),
      );

      // Afficher un message d'erreur
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors du chargement des éléments: ${result['message']}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  },
  borderRadius: BorderRadius.circular(16),
  // Reste du code inchangé...
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              children: [
                // Avatar/Icon container
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isSelected ? iconColor : iconColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      cardIcon,
                      color: isSelected ? Colors.white : iconColor,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.color.textColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.color.brunGris,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Right side - status indicator and action
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: iconColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: iconColor,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Actif',
                              style: TextStyle(
                                color: iconColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(width: 8),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? iconColor.withOpacity(0.1)
                                : Colors.grey.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.arrow_forward_ios,
                          color: isSelected ? iconColor : Colors.grey.shade400,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCarnetDetails(Map<String, dynamic> category) async {
    // Afficher un dialogue de chargement
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    // Récupérer les détails du carnet (simulation pour l'instant)
    // Dans une implémentation réelle, vous utiliseriez CarnetService.getCarnetDetails
    await Future.delayed(const Duration(milliseconds: 500));

    // Fermer le dialogue de chargement
    Navigator.pop(context);

    // Afficher les détails du carnet
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            category['nom_carnet'] ?? 'Détails du carnet',
            style: TextStyle(
              color: AppTheme.color.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ID: ${category['id_carnet']}',
                style: TextStyle(fontSize: 16, color: AppTheme.color.brunGris),
              ),
              const SizedBox(height: 16),
              Text(
                'Pour accéder aux détails complets et aux options de ce carnet, veuillez continuer.',
                style: TextStyle(fontSize: 14, color: AppTheme.color.textColor),
              ),
            ],
          ),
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
                Navigator.pop(context);

                // Vérifier si l'utilisateur est connecté
                final isLoggedIn = await AuthService.isLoggedIn();

                if (isLoggedIn) {
                  // Récupérer les données de l'utilisateur
                  final userData = await AuthService.getUserData();

                  if (userData != null && userData.containsKey('id_client')) {
                    // Simuler la souscription à un carnet
                    _subscribeToCarnet(
                      category,
                      userData['id_client'].toString(),
                    );
                  } else {
                    _showLoginRequiredDialog();
                  }
                } else {
                  _showLoginRequiredDialog();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
              ),
              child: const Text('Continuer'),
            ),
          ],
        );
      },
    );
  }

  void _subscribeToCarnet(Map<String, dynamic> category, String userId) async {
    // Afficher un dialogue de chargement
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    // Simuler une souscription à un carnet
    // Dans une implémentation réelle, vous utiliseriez CarnetService.subscribeToCarnet
    await Future.delayed(const Duration(seconds: 1));

    // Fermer le dialogue de chargement
    Navigator.pop(context);

    // Afficher un message de succès
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Carnet sélectionné: ${category['nom_carnet']}'),
        backgroundColor: AppTheme.color.primaryColor,
      ),
    );

    // Ici, vous pourriez naviguer vers un écran de détails du carnet
    // Navigator.push(context, MaterialPageRoute(builder: (context) =>
    //   CarnetDetailScreen(carnetId: category['id_carnet'].toString())));
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Connexion requise',
            style: TextStyle(
              color: AppTheme.color.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Vous devez être connecté pour souscrire à un carnet.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Naviguer vers l'écran de connexion
                // Navigator.pushNamed(context, '/login');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
              ),
              child: const Text('Se connecter'),
            ),
          ],
        );
      },
    );
  }

  // Fonction de débogage pour afficher la structure des données
  void _debugPrintDataStructure(dynamic data) {
    print('=== STRUCTURE DES DONNÉES ===');
    if (data is Map) {
      print('Type: Map');
      print('Clés: ${data.keys.toList()}');
      data.forEach((key, value) {
        if (value is List) {
          print('$key: Liste de ${value.length} éléments');
          if (value.isNotEmpty) {
            print('Premier élément: ${value.first}');
          }
        } else {
          print('$key: $value');
        }
      });
    } else if (data is List) {
      print('Type: Liste de ${data.length} éléments');
      if (data.isNotEmpty) {
        print('Premier élément: ${data.first}');
      }
    } else {
      print('Type: ${data.runtimeType}');
      print('Valeur: $data');
    }
    print('============================');
  }
}
