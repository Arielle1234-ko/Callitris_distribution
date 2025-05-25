import 'package:flutter/material.dart';
import 'package:callitris/utils/appTheme.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  final List<Map<String, dynamic>> _services = [
    {
      'id': '1',
      'name': 'Électricien',
      'icon': Icons.electrical_services,
      'color': Colors.orange,
      'providers': 12,
    },
    {
      'id': '2',
      'name': 'Plombier',
      'icon': Icons.plumbing,
      'color': Colors.blue,
      'providers': 8,
    },
    {
      'id': '3',
      'name': 'Menuisier',
      'icon': Icons.carpenter,
      'color': Colors.brown,
      'providers': 5,
    },
    {
      'id': '4',
      'name': 'Peintre',
      'icon': Icons.format_paint,
      'color': Colors.purple,
      'providers': 7,
    },
    {
      'id': '5',
      'name': 'Jardinier',
      'icon': Icons.yard,
      'color': Colors.green,
      'providers': 4,
    },
    {
      'id': '6',
      'name': 'Mécanicien',
      'icon': Icons.car_repair,
      'color': Colors.red,
      'providers': 9,
    },
    {
      'id': '7',
      'name': 'Coiffeur',
      'icon': Icons.content_cut,
      'color': Colors.pink,
      'providers': 15,
    },
    {
      'id': '8',
      'name': 'Cuisinier',
      'icon': Icons.restaurant,
      'color': Colors.amber,
      'providers': 6,
    },
  ];

  final List<Map<String, dynamic>> _products = [
    {
      'id': '1',
      'name': 'Matériaux de construction',
      'icon': Icons.domain,
      'color': Colors.grey,
      'providers': 10,
    },
    {
      'id': '2',
      'name': 'Électroménager',
      'icon': Icons.kitchen,
      'color': Colors.teal,
      'providers': 8,
    },
    {
      'id': '3',
      'name': 'Mobilier',
      'icon': Icons.chair,
      'color': Colors.brown,
      'providers': 6,
    },
    {
      'id': '4',
      'name': 'Informatique',
      'icon': Icons.computer,
      'color': Colors.blue,
      'providers': 12,
    },
    {
      'id': '5',
      'name': 'Téléphonie',
      'icon': Icons.smartphone,
      'color': Colors.indigo,
      'providers': 15,
    },
    {
      'id': '6',
      'name': 'Vêtements',
      'icon': Icons.checkroom,
      'color': Colors.purple,
      'providers': 9,
    },
    {
      'id': '7',
      'name': 'Alimentation',
      'icon': Icons.shopping_basket,
      'color': Colors.green,
      'providers': 14,
    },
    {
      'id': '8',
      'name': 'Santé & Beauté',
      'icon': Icons.spa,
      'color': Colors.pink,
      'providers': 7,
    },
  ];

  List<Map<String, dynamic>> _filteredServices = [];
  List<Map<String, dynamic>> _filteredProducts = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _filteredServices = List.from(_services);
    _filteredProducts = List.from(_products);

    _tabController.addListener(() {
      if (_isSearching) {
        _filterItems(_searchController.text);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    if (query.isEmpty) {
      setState(() {
        _filteredServices = List.from(_services);
        _filteredProducts = List.from(_products);
      });
      return;
    }

    final servicesResults = _services
        .where((service) =>
            service['name'].toLowerCase().contains(query.toLowerCase()))
        .toList();

    final productsResults = _products
        .where((product) =>
            product['name'].toLowerCase().contains(query.toLowerCase()))
        .toList();

    setState(() {
      _filteredServices = servicesResults;
      _filteredProducts = productsResults;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Rechercher...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: AppTheme.color.brunGris),
                ),
                style: const TextStyle(
                  fontSize: 16,
                ),
                onChanged: _filterItems,
              )
            : Text(
                'Catalogue',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.color.textColor,
                  letterSpacing: -0.5,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: AppTheme.color.textColor,
            ),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                  _filterItems('');
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: AppTheme.color.textColor,
            ),
            onPressed: () {
              // Afficher les options de filtrage
              _showFilterOptions();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.color.primaryColor,
          unselectedLabelColor: AppTheme.color.brunGris,
          indicatorColor: AppTheme.color.primaryColor,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          tabs: const [
            Tab(text: 'Services'),
            Tab(text: 'Produits'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Onglet Services
          _buildServicesTab(),
          
          // Onglet Produits
          _buildProductsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Naviguer vers l'écran d'ajout de service/produit
          _showAddItemDialog();
        },
        backgroundColor: AppTheme.color.primaryColor,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.add,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildServicesTab() {
    return _filteredServices.isEmpty
        ? _buildEmptyState('Aucun service trouvé')
        : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.1,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _filteredServices.length,
            itemBuilder: (context, index) {
              final service = _filteredServices[index];
              return _buildCategoryCard(
                service['name'],
                service['icon'],
                service['color'],
                service['providers'],
                'prestataires',
              );
            },
          );
  }

  Widget _buildProductsTab() {
    return _filteredProducts.isEmpty
        ? _buildEmptyState('Aucun produit trouvé')
        : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.1,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _filteredProducts.length,
            itemBuilder: (context, index) {
              final product = _filteredProducts[index];
              return _buildCategoryCard(
                product['name'],
                product['icon'],
                product['color'],
                product['providers'],
                'fournisseurs',
              );
            },
          );
  }

  Widget _buildCategoryCard(
    String name,
    IconData icon,
    Color color,
    int providersCount,
    String providerLabel,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          // Naviguer vers la liste des prestataires/fournisseurs
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const Spacer(),
              Text(
                name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.color.textColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '$providersCount $providerLabel',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.color.brunGris,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppTheme.color.brunGris,
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filtrer par',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.color.textColor,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Localisation',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip('À proximité'),
                  _buildFilterChip('Conakry'),
                  _buildFilterChip('Kindia'),
                  _buildFilterChip('Kankan'),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Évaluation',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip('5 étoiles'),
                  _buildFilterChip('4+ étoiles'),
                  _buildFilterChip('3+ étoiles'),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.color.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Appliquer les filtres',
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
      },
    );
  }

  Widget _buildFilterChip(String label) {
    return FilterChip(
      label: Text(label),
      selected: false,
      onSelected: (selected) {
        // Gérer la sélection du filtre
      },
      backgroundColor: Colors.grey[200],
      selectedColor: AppTheme.color.primaryColor.withOpacity(0.2),
      checkmarkColor: AppTheme.color.primaryColor,
      labelStyle: TextStyle(
        color: AppTheme.color.textColor,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    );
  }

  void _showAddItemDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Ajouter au catalogue',
            style: TextStyle(
              color: AppTheme.color.textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.color.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.handyman,
                    color: AppTheme.color.primaryColor,
                  ),
                ),
                title: const Text('Ajouter un service'),
                subtitle: const Text('Proposer vos compétences'),
                onTap: () {
                  Navigator.pop(context);
                  // Naviguer vers l'écran d'ajout de service
                },
              ),
              const Divider(),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.color.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.inventory_2,
                    color: AppTheme.color.primaryColor,
                  ),
                ),
                title: const Text('Ajouter un produit'),
                subtitle: const Text('Vendre vos articles'),
                onTap: () {
                  Navigator.pop(context);
                  // Naviguer vers l'écran d'ajout de produit
                },
              ),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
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
}
