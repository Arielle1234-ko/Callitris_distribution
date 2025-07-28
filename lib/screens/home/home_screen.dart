import 'package:flutter/material.dart';
import 'package:callitris/utils/appTheme.dart';
import 'package:callitris/screens/boutique/my_orders_screen.dart';
import 'package:callitris/screens/boutique/boutique_screen.dart';
import 'package:callitris/screens/profile/profile_screen.dart';
import 'package:callitris/widgets/product_carousel.dart';
import 'package:callitris/screens/catalogue/catalogue_screen.dart';
import 'package:callitris/screens/carnet/carnet_screen.dart';
import 'package:callitris/services/order_service.dart';
import 'package:callitris/services/catalogue_service.dart';
import 'package:callitris/utils/image_utils.dart';
import 'package:callitris/screens/boutique/order_detail_screen.dart';
import 'package:callitris/widgets/loading_indicator.dart';

import '../boutique/product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  // Données réelles pour les commandes en cours
  List<Map<String, dynamic>> _activeOrders = [];
  bool _isLoadingOrders = true;

  // Données réelles pour le carrousel
  List<Map<String, dynamic>> _promoProducts = [];
  bool _isLoadingProducts = true;

  @override
  void initState() {
    super.initState();
    _loadActiveOrders();
    _loadPromoProducts();
  }

  // Charger les commandes actives depuis l'API
  Future<void> _loadActiveOrders() async {
    setState(() {
      _isLoadingOrders = true;
    });

    try {
      // Appel à l'API pour récupérer les commandes actives
      final result = await OrderService.getActiveOrders();

      print(
        'Résultat API commandes actives: $result',
      ); // Ajout de log pour déboguer

      if (result['success'] == true) {
        final List<Map<String, dynamic>> activeOrders =
            (result['activeOrders'] as List<dynamic>?)
                ?.map((item) => Map<String, dynamic>.from(item as Map))
                .toList() ??
            [];

        setState(() {
          _activeOrders = activeOrders;
          _isLoadingOrders = false;
        });
      } else {
        // En cas d'erreur, utiliser une liste vide (pas de données fictives)
        setState(() {
          _activeOrders = [];
          _isLoadingOrders = false;
        });
      }
    } catch (e) {
      print('Erreur lors du chargement des commandes: $e');
      // En cas d'exception, utiliser une liste vide (pas de données fictives)
      setState(() {
        _activeOrders = [];
        _isLoadingOrders = false;
      });
    }
  }

  // Charger les données publicitaires statiques
  Future<void> _loadPromoProducts() async {
    setState(() {
      _isLoadingProducts = true;
    });

    // Simuler un délai de chargement
    await Future.delayed(const Duration(milliseconds: 500));

    // Données publicitaires statiques avec des images
    final List<Map<String, dynamic>> staticAds = [
      {
        'id': '1',
        'name': 'Offre Spéciale Électronique',
        'description': 'Jusqu\'à 50% de réduction sur tous les appareils électroniques',
        'price': 25000,
        'imageUrl': 'https://images.unsplash.com/photo-1498049794561-7780e7231661?w=800&h=600&fit=crop',
        'category': 'Électronique',
        'isPromo': true,
      },
      {
        'id': '2',
        'name': 'Collection Mode Été',
        'description': 'Découvrez notre nouvelle collection de vêtements d\'été',
        'price': 15000,
        'imageUrl': 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&h=600&fit=crop',
        'category': 'Mode',
        'isPromo': true,
      },
      {
        'id': '3',
        'name': 'Équipements de Sport',
        'description': 'Tout pour vos activités sportives et de fitness',
        'price': 35000,
        'imageUrl': 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800&h=600&fit=crop',
        'category': 'Sport',
        'isPromo': true,
      },
      {
        'id': '4',
        'name': 'Décoration Maison',
        'description': 'Transformez votre intérieur avec nos objets déco',
        'price': 20000,
        'imageUrl': 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=800&h=600&fit=crop',
        'category': 'Maison',
        'isPromo': true,
      },
      {
        'id': '5',
        'name': 'Produits de Beauté',
        'description': 'Soins et cosmétiques pour votre bien-être',
        'price': 12000,
        'imageUrl': 'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=800&h=600&fit=crop',
        'category': 'Beauté',
        'isPromo': true,
      },
    ];

    setState(() {
      _promoProducts = staticAds;
      _isLoadingProducts = false;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: [
          _buildHomeContent(),
          const CatalogueScreen(),
          _buildCarnetScreen(), // Vous devrez créer cette méthode
          const BoutiqueScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
            _pageController.jumpToPage(index);
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppTheme.color.primaryColor,
        unselectedItemColor: AppTheme.color.brunGris,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            activeIcon: Icon(Icons.shopping_cart),
            label: 'Boutique',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            activeIcon: Icon(Icons.book),
            label: 'Carnet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),

            label: 'Catalogue',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              setState(() {
                _currentIndex = 4; // Aller à l'écran de profil
                _pageController.jumpToPage(4);
              });
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Rafraîchir les données réelles
          await Future.wait([_loadActiveOrders(), _loadPromoProducts()]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Carrousel publicitaire
              // Carrousel publicitaire
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const Text(
                      'Publicités',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _isLoadingProducts
                        ? const ProductCarouselSkeleton()
                        : _promoProducts.isEmpty
                        ? _buildEmptyPromoSection()
                        : _buildPromoCarousel(),
                  ],
                ),
              ),
              // Actions rapides
              _buildQuickActions(),

              const SizedBox(height: 24),
              const SizedBox(height: 24),

              // Section commande en cours
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Vos commandes en cours',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_activeOrders.length > 3)
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MyOrdersScreen(),
                                ),
                              ).then((_) {
                                _loadActiveOrders(); // Recharger les commandes au retour
                              });
                            },
                            child: Text(
                              'Voir tout',
                              style: TextStyle(
                                color: AppTheme.color.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _isLoadingOrders
                        ? const OrderCardSkeleton()
                        : _activeOrders.isEmpty
                        ? _buildNoActiveOrdersSection()
                        : Column(
                          children: [
                            // Afficher les 3 premières commandes actives
                            ..._activeOrders
                                .take(3) // Limiter à 3 commandes
                                .map(
                                  (order) => Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: _buildOrderCard(order),
                                  ),
                                )
                                .toList(),
                          ],
                        ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyPromoSection() {
    return Container(
      height: 200,
      width: double.infinity,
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
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.campaign_outlined,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune publicité disponible',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.brunGris,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCarousel() {
    return _AdvertisementCarousel(
      advertisements: _promoProducts,
    );
  }

  // Widget pour afficher un message quand il n'y a pas de commandes actives
  Widget _buildNoActiveOrdersSection() {
    return Container(
      padding: const EdgeInsets.all(24),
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
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.color.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 36,
              color: AppTheme.color.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Vous n\'avez pas de commande en cours',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Explorez notre catalogue pour trouver des produits qui vous intéressent',
            style: TextStyle(fontSize: 14, color: AppTheme.color.brunGris),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _currentIndex = 1; // Aller à l'écran de boutique
                _pageController.jumpToPage(1);
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.color.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'EXPLORER LA BOUTIQUE',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarnetScreen() {
    return CarnetScreen();
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    // Extraire les données de la commande avec des valeurs par défaut
    final String id =
        order['id']?.toString() ?? order['id_commande']?.toString() ?? '';
    final String productName =
        order['nom_kit'] ??
        order['livret'] ??
        order['productName'] ??
        'Produit sans nom';
    final int totalPrice =
        int.tryParse(
          order['montant_total_kit']?.toString() ??
              order['totalPrice']?.toString() ??
              '0',
        ) ??
        0;
    final int dailyPrice =
        int.tryParse(
          order['cout_journalier_kit']?.toString() ??
              order['journalier']?.toString() ??
              order['dailyPrice']?.toString() ??
              '0',
        ) ??
        0;
    final int duration =
        int.tryParse(
          order['jour']?.toString() ?? order['duration']?.toString() ?? '0',
        ) ??
        0;
    final int paye =
        int.tryParse(
          order['paye']?.toString() ??
              order['versementsEffectues']?.toString() ??
              '0',
        ) ??
        0;
    final int reste =
        int.tryParse(
          order['reste']?.toString() ??
              order['versementsRestants']?.toString() ??
              '0',
        ) ??
        0;

    // Calculer les montants versés et restants
    final int montantVerse = paye * dailyPrice;
    final int montantRestant = reste * dailyPrice;

    // Calculer la progression
    final double progress =
        duration > 0 ? (paye / duration).clamp(0.0, 1.0) : 0.0;

    // Formater l'URL de l'image
    String imageUrl =
        order['photo_kit'] ??
        order['imageUrl'] ??
        'assets/images/placeholder.jpg';
    if (!imageUrl.startsWith('assets/') && !imageUrl.startsWith('http')) {
      imageUrl = ImageUtils.formatImageUrl(imageUrl);
    }

    // Déterminer la date du prochain paiement (aujourd'hui par défaut)
    final String nextPaymentDate =
        order['nextPaymentDate'] ??
        DateTime.now()
            .add(const Duration(days: 1))
            .toString()
            .substring(0, 10)
            .split('-')
            .reversed
            .join('/');

    return Container(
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
          // Image et informations
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                ),
                child:
                    imageUrl.startsWith('assets/')
                        ? Image.asset(
                          imageUrl,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 100,
                              height: 100,
                              color: Colors.grey[200],
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey[400],
                              ),
                            );
                          },
                        )
                        : Image.network(
                          imageUrl,
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print(
                              'Erreur de chargement d\'image: $imageUrl - $error',
                            );
                            return Container(
                              width: 100,
                              height: 100,
                              color: Colors.grey[200],
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey[400],
                              ),
                            );
                          },
                        ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Total: ${_formatPrice(totalPrice)} FCFA',
                        style: TextStyle(
                          color: AppTheme.color.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$paye/$duration jours payés',
                        style: TextStyle(
                          color: AppTheme.color.brunGris,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Barre de progression
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.color.primaryColor,
                  ),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Versé: ${_formatPrice(montantVerse)} FCFA',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      'Restant: ${_formatPrice(montantRestant)} FCFA',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // Bouton de paiement
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prochain paiement',
                        style: TextStyle(
                          color: AppTheme.color.brunGris,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        nextPaymentDate,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Navigation vers l'écran de paiement
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderDetailScreen(orderId: id),
                      ),
                    ).then((_) {
                      // Recharger les commandes au retour
                      _loadActiveOrders();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.color.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'PAYER',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Actions rapides',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  icon: Icons.shopping_basket_outlined,
                  label: 'Commander',
                  color: AppTheme.color.primaryColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyOrdersScreen(),
                      ),
                    );
                  },
                ),
                _buildActionButton(
                  icon: Icons.menu_book,
                  label: 'Catalogue',
                  color: AppTheme.color.orangeColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BoutiqueScreen() ,
                      ),
                    );
                  },
                ),
                _buildActionButton(
                  icon: Icons.book,
                  label: 'Carnet',
                  color: AppTheme.color.greenColor,
                  onTap: () {
                     Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CarnetScreen(),
                      ),
                    );
                  },
                ),
                _buildActionButton(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Acheter',
                  color: AppTheme.color.secondaryColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CatalogueScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.color.textColor,
            ),
          ),
        ],
      ),
    );
  }

  void _showCatalogueSelectionDialog(BuildContext context) {
    // Afficher le dialogue de sélection du catalogue
  }

  void _showCarnetSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Sélection du carnet',
            style: TextStyle(
              color: AppTheme.color.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choisissez la durée de votre carnet',
                style: TextStyle(color: AppTheme.color.brunGris),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(
                  Icons.calendar_month,
                  color: AppTheme.color.primaryColor,
                ),
                title: const Text('Carnet 1 mois'),
                subtitle: const Text('Idéal pour les petits projets'),
                onTap: () {
                  Navigator.pop(context);
                  _showCarnetUnavailableDialog(context, 1);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.calendar_month,
                  color: AppTheme.color.orangeColor,
                ),
                title: const Text('Carnet 3 mois'),
                subtitle: const Text('Pour les projets à moyen terme'),
                onTap: () {
                  Navigator.pop(context);
                  _showCarnetUnavailableDialog(context, 3);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.calendar_month,
                  color: AppTheme.color.greenColor,
                ),
                title: const Text('Carnet 6 mois'),
                subtitle: const Text('Pour les projets à long terme'),
                onTap: () {
                  Navigator.pop(context);
                  _showAvailableCarnetsDialog(context);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.calendar_month,
                  color: AppTheme.color.secondaryColor,
                ),
                title: const Text('Carnet 12 mois'),
                subtitle: const Text('Pour les grands projets'),
                onTap: () {
                  Navigator.pop(context);
                  _showCarnetUnavailableDialog(context, 12);
                },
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
          ],
        );
      },
    );
  }

  void _showCarnetUnavailableDialog(BuildContext context, int months) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Carnet non disponible',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                'Désolé, le carnet pour une durée de $months mois n\'est pas disponible actuellement.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Veuillez essayer une autre durée ou réessayer plus tard.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _showCarnetSelectionDialog(context);
              },
              child: const Text('Choisir une autre durée'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showAvailableCarnetsDialog(BuildContext context) {
    // Liste fictive des carnets disponibles pour 6 mois
    final List<Map<String, dynamic>> availableCarnets = [
      {
        'id': '1',
        'name': 'Carnet Standard',
        'description': 'Pour les achats du quotidien',
        'montant': 150000,
        'color': AppTheme.color.primaryColor,
      },
      {
        'id': '2',
        'name': 'Carnet Premium',
        'description': 'Pour les achats de luxe',
        'montant': 300000,
        'color': AppTheme.color.orangeColor,
      },
      {
        'id': '3',
        'name': 'Carnet Famille',
        'description': 'Pour les achats familiaux',
        'montant': 250000,
        'color': AppTheme.color.greenColor,
      },
    ];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Carnets disponibles (6 mois)',
            style: TextStyle(
              color: AppTheme.color.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: availableCarnets.length,
              itemBuilder: (context, index) {
                final carnet = availableCarnets[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      backgroundColor: carnet['color'],
                      child: const Icon(Icons.book, color: Colors.white),
                    ),
                    title: Text(
                      carnet['name'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(carnet['description']),
                        const SizedBox(height: 8),
                        Text(
                          'Montant: ${_formatPrice(carnet['montant'])} FCFA',
                          style: TextStyle(
                            color: AppTheme.color.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showCarnetConfirmationDialog(context, carnet);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: carnet['color'],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Choisir'),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _showCarnetSelectionDialog(context);
              },
              child: const Text('Retour'),
            ),
          ],
        );
      },
    );
  }

  void _showCarnetConfirmationDialog(
    BuildContext context,
    Map<String, dynamic> carnet,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Confirmation',
            style: TextStyle(
              color: AppTheme.color.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle,
                color: AppTheme.color.greenColor,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'Vous avez choisi le ${carnet['name']} pour 6 mois',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Montant total: ${_formatPrice(carnet['montant'])} FCFA',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Votre carnet sera activé après confirmation',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _showAvailableCarnetsDialog(context);
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Carnet activé avec succès!'),
                    backgroundColor: AppTheme.color.greenColor,
                    duration: const Duration(seconds: 3),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
              ),
              child: const Text('Confirmer'),
            ),
          ],
        );
      },
    );
  }

  // Formater le prix avec des espaces comme séparateurs de milliers
  String _formatPrice(dynamic price) {
    // Convertir en entier si nécessaire
    final int priceInt = price is int ? price : price.toInt();
    final String priceString = priceInt.toString();
    final StringBuffer result = StringBuffer();

    for (int i = 0; i < priceString.length; i++) {
      if (i > 0 && (priceString.length - i) % 3 == 0) {
        result.write(' ');
      }
      result.write(priceString[i]);
    }

    return result.toString();
  }
}

/// Widget carrousel publicitaire avec élément central mis en avant
class _AdvertisementCarousel extends StatefulWidget {
  final List<Map<String, dynamic>> advertisements;

  const _AdvertisementCarousel({
    required this.advertisements,
  });

  @override
  State<_AdvertisementCarousel> createState() => _AdvertisementCarouselState();
}

class _AdvertisementCarouselState extends State<_AdvertisementCarousel> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.8, // Permet de voir les éléments adjacents
      initialPage: 0,
    );

    _pageController.addListener(() {
      int next = _pageController.page!.round();
      if (_currentPage != next) {
        setState(() {
          _currentPage = next;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 280, // Hauteur augmentée pour l'élément central plus grand
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.advertisements.length,
            itemBuilder: (context, index) {
              return _buildAdvertisementCard(index);
            },
          ),
        ),
        const SizedBox(height: 16),
        // Indicateurs de page
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.advertisements.length,
            (index) => _buildPageIndicator(index),
          ),
        ),
      ],
    );
  }

  Widget _buildAdvertisementCard(int index) {
    final advertisement = widget.advertisements[index];
    final bool isActive = index == _currentPage;

    // Utiliser directement l'URL de l'image des données statiques
    String imageUrl = advertisement['imageUrl'] ?? 'assets/images/placeholder.jpg';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutQuint,
      margin: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: isActive ? 0 : 20, // L'élément actif est plus grand
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isActive ? 0.15 : 0.08),
            blurRadius: isActive ? 15 : 8,
            offset: Offset(0, isActive ? 8 : 4),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () {
          // Navigation vers le détail du produit
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailScreen(product: advertisement),
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image de fond
              imageUrl.startsWith('assets/')
                  ? Image.asset(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey[400],
                            size: 48,
                          ),
                        );
                      },
                    )
                  : Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey[400],
                            size: 48,
                          ),
                        );
                      },
                    ),

              // Overlay dégradé
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.8),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),

              // Badge "PROMO" pour l'élément actif
              if (isActive)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Text(
                      'PROMO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

              // Contenu textuel
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(isActive ? 20 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        advertisement['name'] ?? 'Publicité',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isActive ? 20 : 16,
                          fontWeight: FontWeight.bold,
                          shadows: const [
                            Shadow(
                              offset: Offset(0, 2),
                              blurRadius: 4,
                              color: Colors.black,
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: isActive ? 8 : 6),
                      if (isActive && advertisement['description'] != null)
                        Text(
                          advertisement['description'],
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            shadows: [
                              Shadow(
                                offset: Offset(0, 1),
                                blurRadius: 2,
                                color: Colors.black,
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      SizedBox(height: isActive ? 8 : 6),
                      Text(
                        'À partir de ${_formatPrice(advertisement['price'] ?? 0)} FCFA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isActive ? 16 : 14,
                          fontWeight: FontWeight.w600,
                          shadows: const [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 2,
                              color: Colors.black,
                            ),
                          ],
                        ),
                      ),
                      if (isActive) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.color.primaryColor,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.color.primaryColor.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Text(
                            'DÉCOUVRIR',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator(int index) {
    final bool isActive = index == _currentPage;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? AppTheme.color.primaryColor : Colors.grey[300],
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  // Formater le prix avec des espaces comme séparateurs de milliers
  String _formatPrice(dynamic price) {
    final int priceInt = price is int ? price : price.toInt();
    final String priceString = priceInt.toString();
    final StringBuffer result = StringBuffer();

    for (int i = 0; i < priceString.length; i++) {
      if (i > 0 && (priceString.length - i) % 3 == 0) {
        result.write(' ');
      }
      result.write(priceString[i]);
    }

    return result.toString();
  }
}
