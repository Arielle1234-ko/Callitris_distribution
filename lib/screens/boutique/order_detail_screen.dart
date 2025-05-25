import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:callitris/utils/appTheme.dart';
import 'package:intl/intl.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  
  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Map<String, dynamic> _order;
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }
  
  Future<void> _loadOrderDetails() async {
    // Simuler un chargement depuis une API
    await Future.delayed(const Duration(milliseconds: 800));
    
    // Données fictives pour la commande
    final Map<String, Map<String, dynamic>> orderData = {
      '1': {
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
        'imageUrl': 'assets/images/phone1.jpg',
        'nextPaymentDate': '15/09/2023',
        'status': 'En cours',
        'orderDate': '01/08/2023',
        'estimatedCompletionDate': '20/09/2023',
        'versements': [
          {'date': '05/08/2023', 'montant': 12500},
          {'date': '12/08/2023', 'montant': 12500},
          {'date': '19/08/2023', 'montant': 12500},
          {'date': '26/08/2023', 'montant': 12500},
          {'date': '02/09/2023', 'montant': 12500},
        ],
        'features': [
          'Écran Super AMOLED 6.4 pouces',
          'Processeur Exynos 1380',
          'RAM 6 Go, Stockage 128 Go',
          'Batterie 5000mAh',
          'Appareil photo principal 50MP',
          'Android 13',
        ],
      },
      '2': {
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
        'imageUrl': 'assets/images/tv1.jpg',
        'nextPaymentDate': '18/09/2023',
        'status': 'En cours',
        'orderDate': '10/07/2023',
        'estimatedCompletionDate': '30/08/2023',
        'versements': [
          {'date': '15/07/2023', 'montant': 9000},
          {'date': '22/07/2023', 'montant': 9000},
          {'date': '29/07/2023', 'montant': 9000},
          {'date': '05/08/2023', 'montant': 9000},
          {'date': '12/08/2023', 'montant': 9000},
          {'date': '19/08/2023', 'montant': 9000},
          {'date': '26/08/2023', 'montant': 9000},
          {'date': '02/09/2023', 'montant': 9000},
          {'date': '09/09/2023', 'montant': 9000},
          {'date': '16/09/2023', 'montant': 9000},
        ],
        'features': [
          'Écran LED 43 pouces',
          'Résolution 4K UHD',
          'Smart TV avec webOS',
          'Connectivité Wi-Fi et Bluetooth',
          'HDMI x3, USB x2',
        ],
      },
      '3': {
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
        'imageUrl': 'assets/images/washer1.jpg',
        'completionDate': '10/08/2023',
        'status': 'Terminé',
        'orderDate': '01/06/2023',
        'estimatedCompletionDate': '20/07/2023',
        'versements': [
          {'date': '05/06/2023', 'montant': 7500},
          {'date': '12/06/2023', 'montant': 7500},
          {'date': '19/06/2023', 'montant': 7500},
          {'date': '26/06/2023', 'montant': 7500},
          {'date': '03/07/2023', 'montant': 7500},
          {'date': '10/07/2023', 'montant': 7500},
          {'date': '17/07/2023', 'montant': 7500},
          {'date': '24/07/2023', 'montant': 7500},
          {'date': '31/07/2023', 'montant': 7500},
          {'date': '07/08/2023', 'montant': 7500},
          {'date': '14/08/2023', 'montant': 7500},
          {'date': '21/08/2023', 'montant': 7500},
          {'date': '28/08/2023', 'montant': 7500},
          {'date': '04/09/2023', 'montant': 7500},
          {'date': '11/09/2023', 'montant': 7500},
          {'date': '18/09/2023', 'montant': 7500},
          {'date': '25/09/2023', 'montant': 7500},
          {'date': '02/10/2023', 'montant': 7500},
          {'date': '09/10/2023', 'montant': 7500},
          {'date': '16/10/2023', 'montant': 7500},
        ],
        'features': [
          'Capacité 7kg',
          '15 programmes de lavage',
          'Essorage 1200 tours/min',
          'Départ différé',
          'Classe énergétique A++',
        ],
      },
    };
    
    setState(() {
      _order = orderData[widget.orderId] ?? {};
      _isLoading = false;
    });
  }
  
  String _formatPrice(dynamic price) {
    final formatter = NumberFormat('#,###', 'fr_FR');
    final int priceInt = price is int ? price : price.toInt();
    return formatter.format(priceInt).replaceAll(',', ' ');
  }
  
  void _showVersementDialog(BuildContext context, int montantJournalier) {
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
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              elevation: 0,
              backgroundColor: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // En-tête avec icône
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppTheme.color.primaryColor.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 40,
                          color: AppTheme.color.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Titre et sous-titre
                    const Text(
                      'Effectuer un versement',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0A0A0A),
                        letterSpacing: -0.5,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Versement journalier: ${_formatPrice(montantJournalier)} FCFA',
                      style: const TextStyle(
                        color: Color(0xFF8F9BB3),
                        fontSize: 16,
                        letterSpacing: -0.3,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    
                    // Champ de saisie avec style Djamo
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 8),
                          child: Text(
                            'Montant à verser',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2E3A59),
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F9FC),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFE4E9F2),
                              width: 1,
                            ),
                          ),
                          child: TextField(
                            controller: montantController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2E3A59),
                              letterSpacing: -0.3,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Ex: 25000',
                              hintStyle: TextStyle(
                                color: const Color(0xFF8F9BB3).withOpacity(0.6),
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 18,
                              ),
                              border: InputBorder.none,
                              suffixText: 'FCFA',
                              suffixStyle: TextStyle(
                                color: AppTheme.color.primaryColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(left: 16, right: 8),
                                child: Icon(
                                  Icons.payments_rounded,
                                  color: AppTheme.color.primaryColor,
                                  size: 24,
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 0,
                                minHeight: 0,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                calculerVersement(value);
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    
                    // Résumé du calcul avec style Djamo
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F9FC),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          // Nombre de jours
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Nombre de jours',
                                style: TextStyle(
                                  color: Color(0xFF2E3A59),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.color.primaryColor.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.calendar_today_rounded,
                                      size: 16,
                                      color: AppTheme.color.primaryColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$versementsComplets jour${versementsComplets > 1 ? 's' : ''}',
                                      style: TextStyle(
                                        color: AppTheme.color.primaryColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(height: 1, color: Color(0xFFE4E9F2)),
                          const SizedBox(height: 16),
                          
                          // Monnaie
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Monnaie',
                                style: TextStyle(
                                  color: Color(0xFF2E3A59),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.color.greenColor.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.savings_rounded,
                                      size: 16,
                                      color: AppTheme.color.greenColor,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${_formatPrice(monnaie.toInt())} FCFA',
                                      style: TextStyle(
                                        color: AppTheme.color.greenColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Boutons d'action style Djamo
                    Row(
                      children: [
                        // Bouton Annuler
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF8F9BB3),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Annuler',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        
                        // Bouton Verser
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              
                              // Afficher un message de confirmation
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          versementsComplets > 0
                                              ? 'Versement de $versementsComplets jour(s) effectué'
                                              : 'Monnaie de ${_formatPrice(monnaie.toInt())} FCFA ajoutée',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: AppTheme.color.greenColor,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  margin: const EdgeInsets.all(16),
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                              
                              // Recharger les détails de la commande
                              _loadOrderDetails();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.color.primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              shadowColor: AppTheme.color.primaryColor.withOpacity(0.3),
                            ),
                            child: const Text(
                              'Verser',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                letterSpacing: -0.3,
                                color: Colors.white,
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF9FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Détails de la commande',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0A0A0A),
              letterSpacing: -0.3,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF0A0A0A)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  color: AppTheme.color.primaryColor,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Chargement des détails...',
                style: TextStyle(
                  color: Color(0xFF8F9BB3),
                  fontSize: 15,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    if (_order.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF9FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Détails de la commande',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0A0A0A),
              letterSpacing: -0.3,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF0A0A0A)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Commande introuvable',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0A0A0A),
                    letterSpacing: -0.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'La commande que vous recherchez n\'existe pas ou a été supprimée',
                  style: TextStyle(
                    color: AppTheme.color.brunGris,
                    fontSize: 16,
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
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Retour',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        letterSpacing: -0.2,
                        color: Colors.white,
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
    
    final bool isActive = _order['status'] == 'En cours';
    
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App bar avec image
          SliverAppBar(
            expandedHeight: 240,
            backgroundColor: Colors.white,
            elevation: 0,
            pinned: true,
            stretch: true,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF0A0A0A)),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Image du produit
                  Image.asset(
                    _order['imageUrl'],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: Icon(
                          Icons.image_not_supported,
                          color: Colors.grey[400],
                          size: 64,
                        ),
                      );
                    },
                  ),
                  // Dégradé pour meilleure lisibilité
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.4),
                          Colors.transparent,
                          Colors.black.withOpacity(0.4),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                  // Badge de statut
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.color.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _order['status'],
                        style: TextStyle(
                          color: AppTheme.color.primaryColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            title: Text(
              _order['productName'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            centerTitle: true,
          ),
          SliverList(
            delegate: SliverChildListDelegate(
              [
                const SizedBox(height: 16),
                // Progression
                _buildProgressSection(isActive),
                const SizedBox(height: 24),
                
                // Détails du produit
                _buildProductDetails(),
                const SizedBox(height: 24),
                
                // Historique des versements
                _buildPaymentHistory(),
                const SizedBox(height: 32),
                
                // Bouton de versement (si la commande est active)
                if (isActive)
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _showVersementDialog(context, _order['dailyPrice']);
                      },
                      icon: const Icon(Icons.add_circle),
                      label: const Text('Effectuer un versement'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildProgressSection(bool isActive) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progression',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.brunGris,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: _order['progress'],
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.color.primaryColor),
              borderRadius: BorderRadius.circular(4),
              minHeight: 10,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Versements effectués',
                      style: TextStyle(
                        color: AppTheme.color.brunGris,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${_order['versementsEffectues']}/${_order['duration']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Montant versé',
                      style: TextStyle(
                        color: AppTheme.color.brunGris,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${_formatPrice(_order['montantVerse'])} FCFA',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.color.greenColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Versements restants',
                      style: TextStyle(
                        color: AppTheme.color.brunGris,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${_order['versementsRestants']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Montant restant',
                      style: TextStyle(
                        color: AppTheme.color.brunGris,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${_formatPrice(_order['montantRestant'])} FCFA',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isActive ? AppTheme.color.orangeColor : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isActive ? 'Prochain versement:' : 'Terminé le:',
                  style: TextStyle(
                    color: AppTheme.color.brunGris,
                    fontSize: 14,
                  ),
                ),
                Text(
                  isActive ? _order['nextPaymentDate'] : _order['completionDate'] ?? 'N/A',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isActive ? AppTheme.color.orangeColor : AppTheme.color.greenColor,
                  ),
                ),
              ],
            ),
            if (isActive) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Date de fin estimée:',
                    style: TextStyle(
                      color: AppTheme.color.brunGris,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    _order['estimatedCompletionDate'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildProductDetails() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Caractéristiques du produit',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.brunGris,
              ),
            ),
            const SizedBox(height: 16),
            Column(
              children: (_order['features'] as List).map<Widget>((feature) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.color.greenColor
                      ),
                      const SizedBox(width: 8),
                      Text(
                        feature,
                        style: TextStyle(
                          color: AppTheme.color.brunGris,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildPaymentHistory() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Historique des versements',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.brunGris,
              ),
            ),
            const SizedBox(height: 16),
            if (_order['versements'] == null || _order['versements'].isEmpty)
              Text(
                'Aucun versement effectué',
                style: TextStyle(
                  color: AppTheme.color.brunGris,
                ),
              )
            else
              Column(
                children: (_order['versements'] as List).map<Widget>((versement) {
                  return ListTile(
                    leading: Icon(
                      Icons.attach_money,
                      color: AppTheme.color.primaryColor,
                    ),
                    title: Text(
                      'Versement du ${versement['date']}',
                      style: TextStyle(
                        color: AppTheme.color.brunGris,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      '${_formatPrice(versement['montant'])} FCFA',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.color.greenColor,
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
