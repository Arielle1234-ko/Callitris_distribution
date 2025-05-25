import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:callitris/utils/appTheme.dart';
import 'package:callitris/screens/boutique/product_detail_screen.dart';
import 'package:callitris/screens/boutique/my_orders_screen.dart';
import 'dart:ui';

import '../../utils/navigation_service.dart';

class BoutiqueScreen extends StatefulWidget {
  const BoutiqueScreen({super.key});

  @override
  State<BoutiqueScreen> createState() => _BoutiqueScreenState();
}

class _BoutiqueScreenState extends State<BoutiqueScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late ScrollController _scrollController;
  bool _isScrolled = false;
  
  // Étape du workflow
  int _currentStep = 0; // 0: sélection durée, 1: sélection type, 2: sélection catalogue/carnet, 3: produits
  
  // Sélections de l'utilisateur
  int _selectedDuration = 1;
  String _selectedType = '';
  String _selectedCollection = '';
  
  // Types de produits disponibles
  final List<String> _productTypes = ['Catalogue', 'Carnet'];
  
  // Collections disponibles par type
  final Map<String, List<Map<String, dynamic>>> _collections = {
    'Catalogue': [
      {'id': 'cat1', 'name': 'Catalogue 1', 'imageUrl': 'assets/images/catalogue1.jpg'},
      {'id': 'cat2', 'name': 'Catalogue 2', 'imageUrl': 'assets/images/catalogue2.jpg'},
      {'id': 'cat3', 'name': 'Catalogue 3', 'imageUrl': 'assets/images/catalogue3.jpg'},
    ],
    'Carnet': [
      {'id': 'car1', 'name': 'Nouvel An 2026', 'imageUrl': 'assets/images/carnet1.jpg'},
      {'id': 'car2', 'name': 'Carnet 2', 'imageUrl': 'assets/images/carnet2.jpg'},
    ],
  };
  
  // Données fictives pour les packages (produits)
  final List<Map<String, dynamic>> _packages = [
    {
      'id': '1',
      'name': 'Pack Smartphone Samsung Galaxy A54',
      'price': 250000,
      'dailyPrice': 12500,
      'duration': 20, // jours
      'imageUrl': 'assets/images/phone1.jpg',
      'category': 'Anniversaire',
      'rating': 4.5,
      'reviews': 120,
      'badge': 'Populaire',
      'description': 'Smartphone Samsung Galaxy A54 avec 128Go de stockage et 6Go de RAM. Écran Super AMOLED 6.4 pouces, batterie 5000mAh.',
      'features': [
        'Écran Super AMOLED 6.4 pouces',
        'Processeur Exynos 1380',
        'RAM 6 Go, Stockage 128 Go',
        'Batterie 5000mAh',
        'Appareil photo principal 50MP',
        'Android 13',
      ],
      'colors': ['Noir', 'Bleu', 'Blanc'],
      'inStock': true,
      'deliveryTime': '2-3 jours',
      'collectionId': 'cat1', // ID de la collection à laquelle ce produit appartient
    },
    // Autres produits avec leur collectionId...
  ];

  String _selectedCategory = 'Tous';
  
  // Catégories disponibles
  final List<String> _categories = [
    'Tous',
    'Anniversaire',
    'Mariage',
    'Baptême',
    'Noël',
    'Nouvel An',
    'Tabaski',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.offset > 0 && !_isScrolled) {
      setState(() {
        _isScrolled = true;
      });
    } else if (_scrollController.offset <= 0 && _isScrolled) {
      setState(() {
        _isScrolled = false;
      });
    }
  }
  
  // Méthode pour passer à l'étape suivante
  void _goToNextStep() {
    setState(() {
      _currentStep++;
    });
  }
  
  // Méthode pour revenir à l'étape précédente
  void _goToPreviousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }
  
  // Filtrer les produits en fonction des sélections
  List<Map<String, dynamic>> _getFilteredProducts() {
    if (_currentStep < 3) return [];
    
    // Filtrer par collection sélectionnée
    var filteredProducts = _packages.where((product) => 
      product['collectionId'] == _selectedCollection).toList();
    
    return filteredProducts;
  }

  @override
  Widget build(BuildContext context) {
    // Obtenir les dimensions de l'écran pour la responsivité
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: _isScrolled ? Colors.white : Colors.transparent,
        elevation: _isScrolled ? 2 : 0,
        systemOverlayStyle: _isScrolled 
            ? SystemUiOverlayStyle.dark 
            : SystemUiOverlayStyle.light,
        title: Text(
          _getAppBarTitle(),
          style: TextStyle(
            color: _isScrolled ? AppTheme.color.textColor : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        leading: _currentStep > 0 
          ? IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: _isScrolled ? AppTheme.color.textColor : Colors.white,
              ),
              onPressed: _goToPreviousStep,
            )
          : null,
        actions: [
          IconButton(
            icon: Icon(
              Icons.search,
              color: _isScrolled ? AppTheme.color.textColor : Colors.white,
              size: 26,
            ),
            onPressed: () {
              _showSearchDialog();
            },
            tooltip: 'Rechercher',
          ),
          const SizedBox(width: 8),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: Icon(
                  Icons.shopping_bag_outlined,
                  color: _isScrolled ? AppTheme.color.textColor : Colors.white,
                  size: 26,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MyOrdersScreen()),
                  );
                },
                tooltip: 'Mes commandes',
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppTheme.color.orangeColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _isScrolled ? Colors.white : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
        flexibleSpace: _isScrolled 
            ? null 
            : Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.color.primaryColor,
                      AppTheme.color.primaryColor.withOpacity(0),
                    ],
                  ),
                ),
              ),
      ),
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // En-tête avec bannière
          SliverToBoxAdapter(
            child: _buildHeader(screenWidth, screenHeight),
          ),
          
          // Contenu principal en fonction de l'étape actuelle
          SliverToBoxAdapter(
            child: _buildCurrentStepContent(screenWidth),
          ),
        ],
      ),
    );
  }
  
  // Obtenir le titre de l'AppBar en fonction de l'étape actuelle
  String _getAppBarTitle() {
    switch (_currentStep) {
      case 0:
        return 'Boutique';
      case 1:
        return 'Choisir un type';
      case 2:
        return _selectedType;
      case 3:
        return _getCollectionName();
      default:
        return 'Boutique';
    }
  }
  
  // Obtenir le nom de la collection sélectionnée
  String _getCollectionName() {
    if (_selectedType.isEmpty || _selectedCollection.isEmpty) return '';
    
    final collections = _collections[_selectedType] ?? [];
    final collection = collections.firstWhere(
      (c) => c['id'] == _selectedCollection,
      orElse: () => {'name': ''},
    );
    
    return collection['name'] ?? '';
  }
  
  // Construire le contenu en fonction de l'étape actuelle
  Widget _buildCurrentStepContent(double screenWidth) {
    switch (_currentStep) {
      case 0:
        return _buildDurationSelection();
      case 1:
        return _buildTypeSelection();
      case 2:
        return _buildCollectionSelection();
      case 3:
        return _buildProductsList(screenWidth);
      default:
        return const SizedBox.shrink();
    }
  }
  
  // Étape 1: Sélection de la durée
  Widget _buildDurationSelection() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choisissez la durée',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.color.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'La durée détermine les options disponibles et le coût total',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.color.brunGris,
            ),
          ),
          const SizedBox(height: 32),
          
          // Sélecteur de durée
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Durée',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.color.textColor,
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: _selectedDuration,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppTheme.color.primaryColor),
                    ),
                    prefixIcon: Icon(
                      Icons.calendar_today,
                      color: AppTheme.color.primaryColor,
                    ),
                  ),
                  items: List.generate(14, (index) => index + 1).map((months) {
                    return DropdownMenuItem<int>(
                      value: months,
                      child: Text(
                        months == 1 ? '$months mois' : '$months mois',
                        style: TextStyle(
                          color: AppTheme.color.textColor,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedDuration = value!;
                    });
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppTheme.color.brunGris,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _selectedDuration == 6 
                            ? 'Durée recommandée avec tous les produits disponibles'
                            : 'Disponibilité limitée pour cette durée',
                        style: TextStyle(
                          fontSize: 12,
                          color: _selectedDuration == 6 ? AppTheme.color.greenColor : AppTheme.color.brunGris,
                          fontWeight: _selectedDuration == 6 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          
          // Bouton pour continuer
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                _goToNextStep();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Continuer',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Étape 2: Sélection du type (Catalogue ou Carnet)
  Widget _buildTypeSelection() {
    // Si la durée sélectionnée n'est pas 6 mois, afficher un message
    if (_selectedDuration != 6) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.info_outline,
              size: 60,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              'Aucun produit disponible',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.textColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Pour la durée de $_selectedDuration mois, aucun catalogue ni carnet n\'est disponible actuellement.',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.color.brunGris,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedDuration = 6;
                    // Rester sur la même étape pour que l'utilisateur puisse voir les options
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.color.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Essayer avec 6 mois',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                _goToPreviousStep();
              },
              child: Text(
                'Retour à la sélection de durée',
                style: TextStyle(
                  color: AppTheme.color.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    // Si la durée est de 6 mois, afficher les types disponibles
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choisissez un type',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.color.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sélectionnez le type de produit que vous souhaitez explorer',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.color.brunGris,
            ),
          ),
          const SizedBox(height: 32),
          
          // Liste des types
          ...List.generate(_productTypes.length, (index) {
            final type = _productTypes[index];
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedType = type;
                  _goToNextStep();
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppTheme.color.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        type == 'Catalogue' ? Icons.menu_book : Icons.book,
                        color: AppTheme.color.primaryColor,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.color.textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            type == 'Catalogue' 
                                ? 'Explorez notre sélection de catalogues' 
                                : 'Découvrez nos carnets exclusifs',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.color.brunGris,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: AppTheme.color.brunGris,
                      size: 16,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
  
  // Étape 3: Sélection de la collection (catalogue ou carnet spécifique)
  Widget _buildCollectionSelection() {
    final collections = _collections[_selectedType] ?? [];
    
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choisissez un $_selectedType',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.color.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sélectionnez le $_selectedType qui vous intéresse',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.color.brunGris,
            ),
          ),
          const SizedBox(height: 32),
          
          // Liste des collections
          ...List.generate(collections.length, (index) {
            final collection = collections[index];
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCollection = collection['id'];
                  _goToNextStep();
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        image: DecorationImage(
                          image: AssetImage(collection['imageUrl']),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            collection['name'],
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.color.textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Découvrez nos produits exclusifs pour ce $_selectedType',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.color.brunGris,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 16,
                                color: AppTheme.color.brunGris,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Durée: $_selectedDuration mois',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.color.brunGris,
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                Icons.arrow_forward,
                                color: AppTheme.color.primaryColor,
                                size: 20,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
  
  // Étape 4: Liste des produits
  Widget _buildProductsList(double screenWidth) {
    final filteredProducts = _getFilteredProducts();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Informations sur la collection
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _selectedType == 'Catalogue' ? Icons.menu_book : Icons.book,
                      color: AppTheme.color.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _getCollectionName(),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.color.textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 16,
                      color: AppTheme.color.brunGris,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Durée: $_selectedDuration mois',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.color.brunGris,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 16,
                      color: AppTheme.color.brunGris,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${filteredProducts.length} produits disponibles',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.color.brunGris,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        
        // Liste des produits
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: filteredProducts.isEmpty
              ? _buildEmptyState()
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: screenWidth > 600 ? 3 : 2,
                    childAspectRatio: 0.6,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 20,
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    return _buildProductCard(product);
                  },
                ),
        ),
      ],
    );
  }
  
  Widget _buildHeader(double screenWidth, double screenHeight) {
    return Container(
      height: screenHeight * 0.25,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.color.primaryColor,
            AppTheme.color.primaryColor.withOpacity(0.8),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Éléments décoratifs
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          
          // Motif en arrière-plan
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: Image.asset(
                'assets/images/pattern.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox(),
              ),
            ),
          ),
          
          // Contenu
          Padding(
            padding: EdgeInsets.fromLTRB(20, screenHeight * 0.10, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Achetez maintenant,',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: screenWidth < 360 ? 22 : 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Payez jour après jour',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: screenWidth < 360 ? 22 : 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Découvrez nos offres exclusives',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  // Méthode pour afficher la boîte de dialogue de recherche
  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Rechercher un produit...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.color.primaryColor,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Rechercher'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Méthode pour construire l'état vide (aucun produit trouvé)
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun produit disponible',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.color.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ce ${_selectedType.toLowerCase()} ne contient pas encore de produits',
            style: TextStyle(
              color: AppTheme.color.brunGris,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              _goToPreviousStep();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.color.primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Choisir un autre ${_selectedType.toLowerCase()}'),
          ),
        ],
      ),
    );
  }

  // Méthode pour construire une carte de produit avec design amélioré
  Widget _buildProductCard(Map<String, dynamic> product) {
    final bool hasBadge = product['badge'] != null;
    final String formattedPrice = '${(product['price'] / 1000).toStringAsFixed(0)} K';
    final String formattedDailyPrice = '${(product['dailyPrice'] / 1000).toStringAsFixed(1)} K';
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(
              product: product,
              duration: product['duration'] ?? _selectedDuration * 20, // Convertir mois en jours approximatifs
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image du produit avec badge si nécessaire
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.asset(
                    product['imageUrl'],
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 140,
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.grey[400],
                        size: 40,
                      ),
                    ),
                  ),
                ),
                if (hasBadge)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.color.orangeColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        product['badge'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            
            // Informations du produit
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom du produit
                  Text(
                    product['name'],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.color.textColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  
                  // Prix journalier
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: AppTheme.color.brunGris,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$formattedDailyPrice/jour',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.color.brunGris,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  
                  // Prix total
                  Text(
                    'Total: $formattedPrice FCFA',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.color.textColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Évaluation
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        size: 14,
                        color: AppTheme.color.orangeColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${product['rating']} (${product['reviews']})',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.color.brunGris,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
