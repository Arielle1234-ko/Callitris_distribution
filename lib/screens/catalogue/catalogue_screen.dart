import 'package:flutter/material.dart';
import 'package:callitris/utils/appTheme.dart';
import 'package:callitris/screens/catalogue/category_products_screen.dart';
import 'package:callitris/services/catalogue_service.dart';

import '../boutique/product_detail_screen.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _featuredProducts = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Méthode utilitaire pour formater les URL d'images
    // Méthode utilitaire pour formater les URL d'images
  /// Formate une URL d'image pour s'assurer qu'elle est complète et valide
static String formatImageUrl(String imageUrl) {
  if (imageUrl.isEmpty) {
    return '';
  }
  
  // Si c'est déjà une URL complète
  if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
    return imageUrl;
  } 
  
  // Si c'est un chemin relatif
  else {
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
    
    // Déterminer si c'est une image de kit
    if (cleanPath.contains('img/kit/')) {
      return 'https://dev-mani.io/app.callitris-distribution.com/app/public/${cleanPath}';
    } else {
      return 'https://dev-mani.io/app.callitris-distribution.com/${cleanPath}';
    }
  }
}

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Charger les catégories depuis l'API
      final categories = await CatalogueService.getCategories();

      if (categories.isNotEmpty) {
        // Transformer les données pour correspondre à notre format
        final List<Map<String, dynamic>> formattedCategories =
            categories.map((category) {
              // Déterminer l'icône en fonction du nom de la catégorie
              IconData icon = Icons.category;
              Color color = Colors.blue;

              final categoryName = category['nom_cat'].toString().toLowerCase();

              if (categoryName.contains('electronique') ||
                  categoryName.contains('telephone')) {
                icon = Icons.phone_android;
                color = Colors.blue;
              } else if (categoryName.contains('electroménager') ||
                  categoryName.contains('ustensile')) {
                icon = Icons.kitchen;
                color = Colors.green;
              } else if (categoryName.contains('textile') ||
                  categoryName.contains('couture')) {
                icon = Icons.shopping_bag;
                color = Colors.purple;
              } else if (categoryName.contains('mobilier') ||
                  categoryName.contains('chantier')) {
                icon = Icons.chair;
                color = Colors.orange;
              } else if (categoryName.contains('coiffure') ||
                  categoryName.contains('acessoire')) {
                icon = Icons.spa;
                color = Colors.pink;
              } else if (categoryName.contains('jouet') ||
                  categoryName.contains('scolaire')) {
                icon = Icons.sports_soccer;
                color = Colors.red;
              } else if (categoryName.contains('moto')) {
                icon = Icons.motorcycle;
                color = Colors.grey;
              } else if (categoryName.contains('vivres') ||
                  categoryName.contains('alimentaire')) {
                icon = Icons.restaurant;
                color = Colors.amber;
              }

              return {
                'id': category['id_categorie'].toString(),
                'name': category['nom_cat'],
                'icon': icon,
                'color': color,
                'image':
                    'assets/images/category_default.jpg', // Image par défaut
              };
            }).toList();

        setState(() {
          _categories = formattedCategories;
        });
      }

      // Charger quelques produits en vedette
      List<Map<String, dynamic>> featuredProducts = [];

      if (_categories.isNotEmpty) {
        final firstCategoryProducts =
            await CatalogueService.getProductsByCategoryNewApi(
              _categories[0]['id'],
            );

        if (firstCategoryProducts.isNotEmpty) {
          // Prendre les 3 premiers produits comme produits en vedette
          // Dans la méthode _loadData, mettre à jour la partie qui traite les URL d'images

          // Prendre les 3 premiers produits comme produits en vedette
          // Dans _loadData, pour les produits en vedette
          featuredProducts =
              firstCategoryProducts.take(3).map((product) {
                // Traiter l'URL de l'image
                String imageUrl =
                    product['photo_kit'] ?? 'assets/images/product_default.jpg';

                return {
                  'id': product['id_kit'].toString(),
                  'name':
                      product['nom_produit'] ??
                      product['nom_kit'] ??
                      'Produit sans nom',
                  'price':
                      int.tryParse(
                        product['montant_total_kit']?.toString() ??
                            product['prix_kit']?.toString() ??
                            '0',
                      ) ??
                      0,
                  'dailyPrice':
                      int.tryParse(
                        product['cout_journalier_kit']?.toString() ??
                            product['journalier_kit']?.toString() ??
                            '0',
                      ) ??
                      0,
                  'imageUrl': formatImageUrl(imageUrl),
                  'discount': '15%', // Valeur par défaut
                  'categoryId': _categories[0]['id'].toString(),
                  'description':
                      product['description_kit'] ??
                      'Aucune description disponible',
                  'inStock': true, // Par défaut
                };
              }).toList();
        }
      }

      setState(() {
        _featuredProducts = featuredProducts;
      });

      // ...
    } catch (e) {
      print('Erreur lors du chargement des données: $e');
      // En cas d'erreur, utiliser les données fictives
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Boutique'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Ouvrir la recherche
            },
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: () async {
                  await _loadData();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Bannière promotionnelle
                      _buildPromoBanner(),

                      const SizedBox(height: 24),

                      // Catégories
                      _buildCategoriesSection(),

                      const SizedBox(height: 24),

                      // Produits en vedette
                      _buildFeaturedProductsSection(),

                      const SizedBox(height: 24),

                      // Options de paiement
                      _buildPaymentOptionsSection(),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      width: double.infinity,
      height: 150,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.color.primaryColor, AppTheme.color.secondaryColor],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.color.primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.shopping_cart,
              size: 150,
              color: Colors.white.withOpacity(0.1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Nouveaux produits',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Découvrez notre nouvelle collection',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Navigation vers les nouveaux produits
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.color.primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Voir plus'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Catégories',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  // Voir toutes les catégories
                },
                child: Text(
                  'Voir tout',
                  style: TextStyle(color: AppTheme.color.primaryColor),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 135,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              return _buildCategoryItem(category);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(Map<String, dynamic> category) {
    return GestureDetector(
      onTap: () async {
        // Afficher un indicateur de chargement
        showDialog(
          context: context,
          barrierDismissible: false,
          builder:
              (context) => const Center(child: CircularProgressIndicator()),
        );

        try {
          // Récupérer les produits de cette catégorie avec la nouvelle API
          final products = await CatalogueService.getProductsByCategoryNewApi(
            category['id'],
          );

          // Fermer l'indicateur de chargement
          Navigator.pop(context);

          // Naviguer vers l'écran des produits de la catégorie
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => CategoryProductsScreen(
                    categoryId: category['id'],
                    categoryName: category['name'],

                    initialProducts:
                        products
                            .map(
                              (product) => {
                                'id': product['id_kit'].toString(),
                                'name':
                                    product['nom_produit'] ??
                                    product['nom_kit'] ??
                                    'Produit sans nom',
                                'price':
                                    int.tryParse(
                                      product['montant_total_kit']
                                              ?.toString() ??
                                          product['prix_kit']?.toString() ??
                                          '0',
                                    ) ??
                                    0,
                                'cashPrice':
                                    (int.tryParse(
                                          product['montant_total_kit']
                                                  ?.toString() ??
                                              product['prix_kit']?.toString() ??
                                              '0',
                                        ) ??
                                        0) *
                                    0.85, // 15% de réduction
                                'dailyPrice':
                                    int.tryParse(
                                      product['cout_journalier_kit']
                                              ?.toString() ??
                                          product['journalier_kit']
                                              ?.toString() ??
                                          '0',
                                    ) ??
                                    0,
                                'imageUrl': formatImageUrl(
                                  product['photo_kit'] ??
                                      'assets/images/product_default.jpg',
                                ),
                                'rating': 4.5, // Valeur par défaut
                                'inStock':
                                    true, // Par défaut, considérer en stock
                                'description':
                                    product['description_kit'] ??
                                    'Aucune description disponible',
                                'categoryId': category['id'].toString(),
                                'popularity': 80, // Valeur par défaut
                              },
                            )
                            .toList(),
                  ),
            ),
          );
        } catch (e) {
          // Fermer l'indicateur de chargement
          Navigator.pop(context);

          // Afficher un message d'erreur
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors du chargement des produits: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Container(
        width: 100,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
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
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: category['color'].withOpacity(0.3),
                ),
                child: Center(
                  child: Icon(
                    category['icon'],
                    color: category['color'],
                    size: 36,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category['name'],
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedProductsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Produits en vedette',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  // Naviguer vers l'écran qui affiche tous les produits en vedette
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => CategoryProductsScreen(
                            categoryId: "featured",
                            categoryName: "Produits en vedette",
                            initialProducts:
                                _featuredProducts
                                    .map(
                                      (product) => {
                                        'id': product['id'],
                                        'name': product['name'],
                                        'price': product['price'],
                                        'cashPrice':
                                            (product['price'] * 0.85)
                                                .toInt(), // 15% de réduction
                                        'dailyPrice': product['dailyPrice'],
                                        'imageUrl': product['imageUrl'],
                                        'rating': 4.5, // Valeur par défaut
                                        'inStock': true, // Par défaut
                                        'description':
                                            product['description'] ??
                                            'Produit en vedette de notre catalogue',
                                        'categoryId': product['categoryId'],
                                        'popularity':
                                            90, // Valeur par défaut élevée pour les produits en vedette
                                      },
                                    )
                                    .toList(),
                          ),
                    ),
                  );
                },
                child: Text(
                  'Voir tout',
                  style: TextStyle(color: AppTheme.color.primaryColor),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 220,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            scrollDirection: Axis.horizontal,
            itemCount: _featuredProducts.length,
            itemBuilder: (context, index) {
              final product = _featuredProducts[index];
              return _buildProductItem(product);
            },
          ),
        ),
      ],
    );
  }

  // Dans _buildProductItem
  Widget _buildProductItem(Map<String, dynamic> product) {
    // Vérifier si l'URL de l'image est une URL complète ou un chemin relatif
    final String imageUrl = product['imageUrl'];
    final bool isNetworkImage =
        imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://') ||
        imageUrl.contains('public/img') ||
        imageUrl.startsWith('/');

    // Construire l'URL correcte pour les images
    String finalImageUrl = formatImageUrl(imageUrl);

    return GestureDetector(
      onTap: () {
        // Navigation vers le détail du produit
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => ProductDetailScreen(
                  product: {
                    ...product,
                    'imageUrl': finalImageUrl, // Utiliser l'URL corrigée
                    'nombre_jour_cat': 150, // Valeur par défaut
                    'inStock': product['inStock'] ?? true,
                    'categoryName': 'Produit en vedette',
                  },
                ),
          ),
        );
      },
      // Reste du code inchangé...
      child: Container(
        width: 160,
        margin: const EdgeInsets.symmetric(horizontal: 8),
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
            // Image du produit avec badge
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child:
                      isNetworkImage
                          ? Image.network(
                            finalImageUrl,
                            width: double.infinity,
                            height: 120,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              print(
                                'Erreur de chargement d\'image: $finalImageUrl - $error',
                              );
                              return Container(
                                height: 120,
                                color: Colors.grey[200],
                                child: Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey[400],
                                  ),
                                ),
                              );
                            },
                          )
                          : Image.asset(
                            finalImageUrl,
                            width: double.infinity,
                            height: 120,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 120,
                                color: Colors.grey[200],
                                child: Center(
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey[400],
                                  ),
                                ),
                              );
                            },
                          ),
                ),
                if (product['discount'] != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.color.orangeColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '-${product['discount']}',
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
                  Text(
                    product['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatPrice(product['price'])} FCFA',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.color.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_formatPrice(product['dailyPrice'])} FCFA/jour',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.color.brunGris,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOptionsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Options de paiement',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildPaymentOptionCard(
                  title: 'Paiement cash',
                  description: 'Économisez jusqu\'à 15% sur votre achat',
                  icon: Icons.payments_outlined,
                  color: AppTheme.color.greenColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildPaymentOptionCard(
                  title: 'Paiement échelonné',
                  description: 'Payez en petites tranches journalières',
                  icon: Icons.calendar_today_outlined,
                  color: AppTheme.color.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOptionCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Container(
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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.color.brunGris,
              height: 1.3,
            ),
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
