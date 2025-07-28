import 'package:flutter/material.dart';
import 'package:callitris/utils/appTheme.dart';
import 'package:callitris/screens/boutique/product_detail_screen.dart';
import 'package:callitris/screens/boutique/cart_screen.dart';
import 'package:callitris/services/catalogue_service.dart';

class BoutiqueScreen extends StatefulWidget {
  const BoutiqueScreen({super.key});

  @override
  State<BoutiqueScreen> createState() => _BoutiqueScreenState();
}

class _BoutiqueScreenState extends State<BoutiqueScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;
  bool _isLoading = true;
  
  // Liste des catalogues disponibles
  List<Map<String, dynamic>> _catalogues = [];
  
  String _selectedCatalogue = ''; // ID du catalogue sélectionné
  List<Map<String, dynamic>> _products = []; // Produits du catalogue sélectionné
  bool _isLoadingProducts = false;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    _scrollController.addListener(() {
      if (_scrollController.offset > 0 && !_isScrolled) {
        setState(() {
          _isScrolled = true;
        });
      } else if (_scrollController.offset <= 0 && _isScrolled) {
        setState(() {
          _isScrolled = false;
        });
      }
    });
    
    _loadCatalogues();
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Charger les catalogues depuis l'API
  Future<void> _loadCatalogues() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final catalogues = await CatalogueService.getCarnetCatalogues();
      
      if (catalogues.isNotEmpty) {
        // Assigner des couleurs et icônes aux catalogues
        final List<Map<String, dynamic>> formattedCatalogues = catalogues.map((catalogue) {
          // Déterminer l'icône et la couleur en fonction du nom du catalogue
          IconData icon = Icons.book;
          Color color = Colors.blue;
          
          final catalogueName = catalogue['nom_carnet'].toString().toLowerCase();
          
          if (catalogueName.contains('marié') || catalogueName.contains('mariage')) {
            icon = Icons.favorite;
            color = Colors.red;
          } else if (catalogueName.contains('bébé') || catalogueName.contains('enfant')) {
            icon = Icons.child_care;
            color = Colors.purple;
          } else if (catalogueName.contains('cuisine') || catalogueName.contains('électroménager')) {
            icon = Icons.kitchen;
            color = Colors.green;
          } else if (catalogueName.contains('tech') || catalogueName.contains('électronique')) {
            icon = Icons.devices;
            color = Colors.indigo;
          }
          
          return {
            'id': catalogue['id_carnet'].toString(),
            'name': catalogue['nom_carnet'],
            'description': 'Catalogue de produits spécialisés',
            'color': color,
            'icon': icon,
            'products': [], // Sera rempli lors de la sélection
          };
        }).toList();
        
        setState(() {
          _catalogues = formattedCatalogues;
          _isLoading = false;
          
          // Sélectionner le premier catalogue par défaut s'il existe
          if (_catalogues.isNotEmpty) {
            _selectedCatalogue = _catalogues[0]['id'];
            _loadProductsByCatalogue(_selectedCatalogue);
          }
        });
      } else {
        setState(() {
          _catalogues = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Erreur lors du chargement des catalogues: $e');
      setState(() {
        _catalogues = [];
        _isLoading = false;
      });
    }
  }
  
  // Charger les produits d'un catalogue spécifique
  Future<void> _loadProductsByCatalogue(String catalogueId) async {
    print('🔍 Chargement des produits pour le catalogue ID: $catalogueId');
    setState(() {
      _isLoadingProducts = true;
    });

    try {
      final products = await CatalogueService.getProductsByCatalogue(catalogueId);
      print('📦 Nombre de produits reçus: ${products.length}');
      
      if (products.isNotEmpty) {
        print('✅ Produits trouvés, formatage en cours...');
        print('📋 Premier produit brut: ${products.first}');

        final List<Map<String, dynamic>> formattedProducts = products.map((product) {
          // Traiter l'URL de l'image
          String imageUrl = product['photo_kit'] ?? 'assets/images/product_default.jpg';
          
          // Formater l'URL de l'image si nécessaire
          if (!imageUrl.startsWith('http') && !imageUrl.startsWith('assets/')) {
            if (imageUrl.contains('public/img') || imageUrl.contains('img/kit/')) {
              // Nettoyer le chemin pour éviter les doublons
              String cleanPath = imageUrl;
              if (cleanPath.startsWith('app/')) {
                cleanPath = cleanPath.substring(4); // Enlever le préfixe "app/"
              }
              if (cleanPath.startsWith('public/')) {
                cleanPath = cleanPath.substring(7); // Enlever le préfixe "public/"
              }
              if (cleanPath.startsWith('../../')) {
                cleanPath = cleanPath.substring(6); // Enlever le préfixe "../../"
              }
              
              // Construire l'URL complète
              imageUrl = 'https://dev-mani.io/app.callitris-distribution.com/app/public/${cleanPath}';
            }
          }
          
          return {
            'id': product['id_kit']?.toString() ?? '',
            'name': product['option_kit'] ??
                    product['nom_kit'] ??
                    product['nom_produit'] ??
                    'Produit sans nom',
            'price': int.tryParse(product['montant_total_kit']?.toString() ??
                     product['prix_kit']?.toString() ?? '0') ?? 0,
            'dailyPrice': int.tryParse(product['cout_journalier_kit']?.toString() ??
                          product['journalier_kit']?.toString() ?? '0') ?? 0,
            'imageUrl': imageUrl,
            'inStock': true, // Par défaut
            'description': product['description_kit'] ?? 'Aucune description disponible',
          };
        }).toList();
        
        setState(() {
          _products = formattedProducts;
          _isLoadingProducts = false;
        });
      } else {
        setState(() {
          _products = [];
          _isLoadingProducts = false;
        });
      }
    } catch (e) {
      print('Erreur lors du chargement des produits: $e');
      setState(() {
        _products = [];
        _isLoadingProducts = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogues'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Ouvrir la recherche
            },
          ),

        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: () async {
              await _loadCatalogues();
            },
            child: Column(
              children: [
                // Étape 1: Sélection du catalogue
                _buildCatalogueSelector(),
                
                // Étape 2: Liste des produits du catalogue sélectionné
                Expanded(
                  child: _isLoadingProducts
                    ? const Center(child: CircularProgressIndicator())
                    : _products.isEmpty
                      ? _buildEmptyState()
                      : _buildProductsList(screenWidth),
                ),
              ],
            ),
          ),
    );
  }
  
  // Étape 1: Sélection du catalogue
  Widget _buildCatalogueSelector() {
    if (_catalogues.isEmpty) {
      return Container(
        height: 120,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'Aucun catalogue disponible',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.color.brunGris,
            ),
          ),
        ),
      );
    }
    
    return Container(
      height: 160, 
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _catalogues.length,
        itemBuilder: (context, index) {
          final catalogue = _catalogues[index];
          final isSelected = catalogue['id'] == _selectedCatalogue;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCatalogue = catalogue['id'];
              });
              _loadProductsByCatalogue(catalogue['id']);
            },
            child: Container(
              width: 150,
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: isSelected ? catalogue['color'] : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  if (isSelected)
                    Positioned(
                      right: -10,
                      bottom: -10,
                      child: Icon(
                        catalogue['icon'],
                        size: 80,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          catalogue['icon'],
                          color: isSelected ? Colors.white : catalogue['color'],
                          size: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          catalogue['name'],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppTheme.color.textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          catalogue['description'],
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? Colors.white.withOpacity(0.8) : AppTheme.color.brunGris,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  
  // Étape 2: Liste des produits du catalogue sélectionné
  Widget _buildProductsList(double screenWidth) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre du catalogue sélectionné
          Row(
            children: [
              Icon(
                _catalogues.firstWhere(
                  (c) => c['id'] == _selectedCatalogue,
                  orElse: () => {'icon': Icons.book},
                )['icon'],
                color: AppTheme.color.primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                _catalogues.firstWhere(
                  (c) => c['id'] == _selectedCatalogue,
                  orElse: () => {'name': 'Catalogue'},
                )['name'],
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.color.textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Grille des produits (image + prix seulement)
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7, // Ratio ajusté pour accommoder nom + prix
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final product = _products[index];
                return _buildSimpleProductCard(product);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Widget pour afficher une carte produit simple (image + nom + prix)
  Widget _buildSimpleProductCard(Map<String, dynamic> product) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(
              product: product,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image du produit
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  product['imageUrl'],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: Icon(
                          Icons.image_not_supported,
                          color: Colors.grey[400],
                          size: 32,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Nom et prix du produit
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Nom du produit
                    Text(
                      product['name'] ?? 'Produit sans nom',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.color.textColor,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Prix du produit
                    Text(
                      '${_formatPrice(product['price'])} FCFA',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.color.primaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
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
            'Ce catalogue ne contient pas encore de produits',
            style: TextStyle(
              color: AppTheme.color.brunGris,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]} ',
    );
  }
}
