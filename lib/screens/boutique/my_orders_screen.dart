import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/appTheme.dart';
import '../../utils/navigation_service.dart';
import 'order_detail_screen.dart';
import 'package:intl/intl.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({Key? key}) : super(key: key);

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  
  // Données fictives pour les commandes
  final List<Map<String, dynamic>> _activeOrders = [
    {
      'id': '1',
      'productName': 'Smartphone Samsung Galaxy A54',
      'totalPrice': 250000,
      'dailyPrice': 12500,
      'duration': 20,
      'versementsEffectues': 5,
      'versementsRestants': 15,
      'montantVerse': 62500,
      'montantRestant': 187500,
      'progress': 0.25,
      'imageUrl': 'https://images.samsung.com/is/image/samsung/p6pim/fr/sm-a546blvheub/gallery/fr-galaxy-a54-5g-sm-a546-sm-a546blvheub-535868719',
      'nextPaymentDate': '15/09/2023',
      'status': 'En cours',
    },
    {
      'id': '2',
      'productName': 'Téléviseur LG 43 pouces Smart TV',
      'totalPrice': 180000,
      'dailyPrice': 9000,
      'duration': 20,
      'versementsEffectues': 10,
      'versementsRestants': 10,
      'montantVerse': 90000,
      'montantRestant': 90000,
      'progress': 0.5,
      'imageUrl': 'https://www.lg.com/africa_fr/images/tvs/md07529605/gallery/medium01.jpg',
      'nextPaymentDate': '18/09/2023',
      'status': 'En cours',
    },
  ];
  
  final List<Map<String, dynamic>> _completedOrders = [
    {
      'id': '3',
      'productName': 'Machine à laver Hisense 7kg',
      'totalPrice': 150000,
      'dailyPrice': 7500,
      'duration': 20,
      'versementsEffectues': 20,
      'versementsRestants': 0,
      'montantVerse': 150000,
      'montantRestant': 0,
      'progress': 1.0,
      'imageUrl': 'https://www.hisense.fr/wp-content/uploads/2022/03/WFQY1014EVJM-1.jpg',
      'completionDate': '10/08/2023',
      'status': 'Terminé',
    },
  ];
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Simuler un chargement
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  
  String _formatPrice(dynamic price) {
    final formatter = NumberFormat('#,###', 'fr_FR');
    final int priceInt = price is int ? price : price.toInt();
    return formatter.format(priceInt).replaceAll(',', ' ');
  }
  
  void _showVersementDialog(BuildContext context, String orderId, int montantJournalier) {
    final TextEditingController montantController = TextEditingController();
    montantController.text = montantJournalier.toString();
    
    // Variables pour le calcul en temps réel
    int versementsComplets = 1; // Par défaut, 1 jour
    double monnaie = 0;
    
    // Fonction pour calculer les jours et la monnaie
    void calculerVersement(String value) {
      final double montantVerse = double.tryParse(value) ?? 0;
      versementsComplets = (montantVerse / montantJournalier).floor();
      monnaie = montantVerse - (versementsComplets * montantJournalier);
    }
    
    // Calculer les valeurs initiales
    calculerVersement(montantController.text);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
              backgroundColor: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppTheme.color.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.payments_outlined,
                        size: 32,
                        color: AppTheme.color.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Effectuer un versement',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0A0A0A),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Montant par versement: ${_formatPrice(montantJournalier)} FCFA',
                      style: const TextStyle(
                        color: Color(0xFF8F9BB3),
                        fontSize: 14,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: montantController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Montant à verser',
                        labelStyle: const TextStyle(
                          color: Color(0xFF8F9BB3),
                          letterSpacing: -0.2,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.grey[300]!,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.grey[300]!,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppTheme.color.primaryColor,
                            width: 2,
                          ),
                        ),
                        prefixIcon: Icon(
                          Icons.payments_outlined,
                          color: AppTheme.color.primaryColor,
                        ),
                        suffixText: 'FCFA',
                      ),
                      onChanged: (value) {
                        setState(() {
                          calculerVersement(value);
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F6FA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey[200]!,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Nombre de jours:',
                                style: TextStyle(
                                  color: Color(0xFF8F9BB3),
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.color.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$versementsComplets jour${versementsComplets > 1 ? 's' : ''}',
                                  style: TextStyle(
                                    color: AppTheme.color.primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Monnaie:',
                                style: TextStyle(
                                  color: AppTheme.color.brunGris,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.color.greenColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${_formatPrice(monnaie.toInt())} FCFA',
                                  style: TextStyle(
                                    color: AppTheme.color.greenColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: BorderSide(
                                color: AppTheme.color.brunGris,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Annuler',
                              style: TextStyle(
                                color: AppTheme.color.brunGris,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              // Logique pour effectuer le versement
                              final double montantVerse = double.tryParse(montantController.text) ?? 0;
                              
                              if (montantVerse <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Veuillez entrer un montant valide'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }
                              
                              // Dans une application réelle, mettre à jour la commande dans la base de données
                              
                              Navigator.of(context).pop();
                              
                              // Afficher un message de confirmation
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    versementsComplets > 0
                                        ? 'Versement de $versementsComplets jour(s) effectué avec succès${monnaie > 0 ? ' + ${_formatPrice(monnaie.toInt())} FCFA de monnaie' : ''}'
                                        : 'Monnaie de ${_formatPrice(monnaie.toInt())} FCFA ajoutée',
                                  ),
                                  backgroundColor: AppTheme.color.greenColor,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.color.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Verser',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }
  
  Widget _buildOrderCard(Map<String, dynamic> order, bool isActive) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              routeAnimation(
                context,
                OrderDetailScreen(orderId: order['id']),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image du produit avec statut
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 16/9,
                      child: Image.network(
                        order['imageUrl'],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFF5F6FA),
                            child: Center(
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey[400],
                                size: 40,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isActive 
                              ? AppTheme.color.orangeColor
                              : AppTheme.color.greenColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          order['status'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ),
                    if (isActive)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 4,
                          child: LinearProgressIndicator(
                            value: order['progress'],
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isActive 
                                  ? AppTheme.color.primaryColor
                                  : AppTheme.color.greenColor,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                
                // Informations de la commande
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nom du produit
                      Text(
                        order['productName'],
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          height: 1.3,
                          color: Color(0xFF0A0A0A),
                          letterSpacing: -0.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 16),
                      
                      // Progression
                      if (isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F6FA),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: AppTheme.color.primaryColor.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${(order['progress'] * 100).toInt()}%',
                                    style: TextStyle(
                                      color: AppTheme.color.primaryColor,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${order['versementsEffectues']}/${order['duration']} versements effectués',
                                      style: const TextStyle(
                                        color: Color(0xFF0A0A0A),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Prochain versement: ${order['nextPaymentDate']}',
                                      style: TextStyle(
                                        color: AppTheme.color.orangeColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppTheme.color.greenColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.check,
                                    color: AppTheme.color.greenColor,
                                    size: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Commande terminée',
                                      style: TextStyle(
                                        color: Color(0xFF0A0A0A),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Terminé le: ${order['completionDate']}',
                                      style: TextStyle(
                                        color: AppTheme.color.greenColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      
                      const SizedBox(height: 20),
                      
                      // Prix total et versement journalier
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Prix total',
                                  style: TextStyle(
                                    color: Color(0xFF8F9BB3),
                                    fontSize: 12,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${_formatPrice(order['totalPrice'])} FCFA',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: Color(0xFF0A0A0A),
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 36,
                            width: 1,
                            color: Colors.grey[300],
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Versement journalier',
                                    style: TextStyle(
                                      color: Color(0xFF8F9BB3),
                                      fontSize: 12,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${_formatPrice(order['dailyPrice'])} FCFA',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: AppTheme.color.primaryColor,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // Bouton de versement pour les commandes actives
                      if (isActive) ...[
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () {
                              _showVersementDialog(context, order['id'], order['dailyPrice']);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.color.primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shadowColor: AppTheme.color.primaryColor.withOpacity(0.3),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Effectuer un versement',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                letterSpacing: -0.2,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildActiveOrdersTab() {
    return _activeOrders.isEmpty
        ? _buildEmptyState(
            'Aucune commande en cours',
            'Parcourez notre boutique pour trouver des produits qui vous intéressent.',
            Icons.shopping_bag_outlined,
          )
        : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemCount: _activeOrders.length,
            itemBuilder: (context, index) {
              return _buildOrderCard(_activeOrders[index], true);
            },
          );
  }
  
  Widget _buildCompletedOrdersTab() {
    return _completedOrders.isEmpty
        ? _buildEmptyState(
            'Aucune commande terminée',
            'Vos commandes terminées apparaîtront ici.',
            Icons.check_circle_outline,
          )
        : ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemCount: _completedOrders.length,
            itemBuilder: (context, index) {
              return _buildOrderCard(_completedOrders[index], false);
            },
          );
  }
  
  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.color.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 36,
                color: AppTheme.color.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0A0A0A),
                letterSpacing: -0.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF8F9BB3),
                height: 1.4,
                letterSpacing: -0.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 220,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.color.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shadowColor: AppTheme.color.primaryColor.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Parcourir la boutique',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    letterSpacing: -0.2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC), // Fond légèrement plus clair comme Djamo
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Mes commandes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0A0A0A), // Noir plus profond pour meilleur contraste
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: true, // Centré comme Djamo
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey[200]!,
                  width: 1,
                ),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.color.primaryColor,
              unselectedLabelColor: const Color(0xFF8F9BB3), // Gris bleuté comme Djamo
              indicatorColor: AppTheme.color.primaryColor,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: -0.2,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                letterSpacing: -0.2,
              ),
              tabs: const [
                Tab(text: 'En cours'),
                Tab(text: 'Terminées'),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppTheme.color.primaryColor,
                strokeWidth: 3,
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildActiveOrdersTab(),
                _buildCompletedOrdersTab(),
              ],
            ),
    );
  }
}
