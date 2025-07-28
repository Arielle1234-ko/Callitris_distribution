import 'package:flutter/material.dart' hide DateUtils;
import 'package:flutter/services.dart';
import '../../utils/appTheme.dart';
import 'package:intl/intl.dart';
import '../../services/order_service.dart';
import '../../utils/image_utils.dart';
import '../../utils/date_utils.dart';
import '../../widgets/payment_method_selector.dart';
import 'dart:convert';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({Key? key, required this.orderId}) : super(key: key);

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen>
    with SingleTickerProviderStateMixin {
  late Map<String, dynamic> _order;
  bool _isLoading = true;
  String? _error;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Initialiser _order avec une structure de base pour éviter les erreurs de type null
    _order = {
      'versements': <dynamic>[],
      'features': <dynamic>[],
      // Autres valeurs par défaut
      'id': '',
      'productName': '',
      'imageUrl': 'assets/images/product_default.jpg',
      'totalPrice': 0,
      'dailyPrice': 0,
      'duration': 0,
      'versementsEffectues': 0,
      'versementsRestants': 0,
      'montantVerse': 0,
      'montantRestant': 0,
      'progress': 0.0,
      'status': 'En cours',
      'orderDate': 'N/A',
      'estimatedCompletionDate': 'N/A',
      'nextPaymentDate': 'N/A',
      'description': 'Chargement...',
      'rawData': {},
    };

    _loadOrderDetails();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadOrderDetails() async {
  setState(() {
    _isLoading = true;
    _error = null;
  });

  try {
    print('Chargement des détails de la commande: ${widget.orderId}');
    
    // Récupérer les détails de la commande
    final result = await OrderService.getOrderDetails(widget.orderId);
    
    print('Résultat de getOrderDetails: $result');
    
    if (result['success']) {
      final orderData = result['data'] ?? {};
      
      print('Données de la commande: $orderData');
      
      // Récupérer l'historique des versements
      final versementsResult = await OrderService.getOrderVersements(widget.orderId);
      
      print('Résultat de getOrderVersements: $versementsResult');
      
      // S'assurer que versements est une liste, jamais null
      final List<dynamic> versements = versementsResult['success'] 
          ? (versementsResult['versements'] ?? []) 
          : [];
      
      // Extraire les valeurs importantes avec des valeurs par défaut sécurisées
      final int dailyPrice = int.tryParse(orderData['cout_journalier_kit']?.toString() ?? 
                            orderData['journalier']?.toString() ?? '0') ?? 0;
                            
      final int totalDays = int.tryParse(orderData['jour']?.toString() ?? '0') ?? 0;
      final int paidDays = int.tryParse(orderData['paye']?.toString() ?? '0') ?? 0;
      final int remainingDays = int.tryParse(orderData['reste']?.toString() ?? '0') ?? 0;
      
      // Vérifier la cohérence des données
      if (paidDays + remainingDays != totalDays) {
        print('Avertissement: Incohérence dans les jours - Total: $totalDays, Payés: $paidDays, Restants: $remainingDays');
      }
      
      // Calculer les montants
      final int totalAmount = dailyPrice * totalDays;
      final int paidAmount = dailyPrice * paidDays;
      final int remainingAmount = dailyPrice * remainingDays;
      
      // Calculer la progression
      final double progress = totalDays > 0 ? paidDays / totalDays : 0.0;
      
      // Déterminer le statut
      final String status = remainingDays > 0 ? 'En cours' : 'Terminé';
      
      // Formater les dates
      String orderDate = 'N/A';
      String estimatedCompletionDate = 'N/A';
      String nextPaymentDate = 'N/A';

      if (orderData['date_commande'] != null && orderData['date_commande'].toString().isNotEmpty) {
        try {
          // Utiliser notre classe utilitaire pour formater la date de commande
          orderDate = DateUtils.formatToFrenchDate(orderData['date_commande']);
          
          // Convertir en DateTime pour les calculs
          final DateTime date = DateTime.parse(orderData['date_commande'].toString());
          
          // Date de fin estimée
          if (totalDays > 0) {
            final DateTime completionDate = date.add(Duration(days: totalDays));
            estimatedCompletionDate = DateUtils.formatToFrenchDate(completionDate);
          }
          
          // Date du prochain paiement
          if (paidDays < totalDays) {
            final DateTime nextPayment = date.add(Duration(days: paidDays + 1));
            nextPaymentDate = DateUtils.formatToFrenchDate(nextPayment);
          } else {
            nextPaymentDate = 'Terminé';
          }
        } catch (e) {
          print('Erreur lors du formatage des dates: $e');
          
          // En cas d'erreur, essayer de formater directement la chaîne
          orderDate = DateUtils.formatToFrenchDate(orderData['date_commande']);
        }
      }
      
      setState(() {
        _order = {
          'id': orderData['id']?.toString() ?? widget.orderId,
          'productName': orderData['nom_kit']?.toString() ?? orderData['option_kit']?.toString() ?? 'Produit',
          'imageUrl': orderData['photo_kit'] != null 
              ? ImageUtils.formatImageUrl(orderData['photo_kit'].toString())
              : 'assets/images/product_default.jpg',
          'totalPrice': totalAmount,
          'dailyPrice': dailyPrice,
          'duration': totalDays,
          'versementsEffectues': paidDays,
          'versementsRestants': remainingDays,
          'montantVerse': paidAmount,
          'montantRestant': remainingAmount,
          'progress': progress,
          'status': status,
          'orderDate': orderDate,
          'estimatedCompletionDate': estimatedCompletionDate,
          'nextPaymentDate': nextPaymentDate,
          'description': orderData['description_kit']?.toString() ?? 'Aucune description disponible',
          // Ajouter l'historique des versements (toujours une liste, jamais null)
          'versements': versements,
          // Conserver les données originales pour référence
          'rawData': orderData,
          // Ajouter des champs pour faciliter l'accès dans le reste du code
          'paye': paidDays,
          'reste': remainingDays,
          'jour': totalDays,
        };
        _isLoading = false;
      });
      
      print('Données de commande chargées avec succès: ${_order['id']}');
    } else {
      print('Erreur lors du chargement des détails: ${result['message']}');
      setState(() {
        _error = result['message'] ?? 'Erreur lors de la récupération des détails de la commande';
        _isLoading = false;
      });
    }
  } catch (e) {
    print('Exception lors du chargement des détails: $e');
    setState(() {
      _error = 'Exception: $e';
      _isLoading = false;
    });
  }
}

  String _formatPrice(dynamic price) {
    final formatter = NumberFormat('#,###', 'fr_FR');
    final int priceInt = price is int ? price : price.toInt();
    return formatter.format(priceInt).replaceAll(',', ' ');
  }

  // Méthode pour charger la monnaie disponible
  Future<double> _loadMonnaieDisponible() async {
    try {
      // Ici vous pouvez appeler votre API pour récupérer la monnaie disponible
      // Pour l'instant, on retourne 0
      return 0.0;
    } catch (e) {
      print('Erreur lors du chargement de la monnaie: $e');
      return 0.0;
    }
  }



  void _showVersementDialog(BuildContext context, int montantJournalier) {
    // Utiliser le même modal que my_orders_screen.dart
    _showPaymentMethodDialog(context, _order['id'].toString(), montantJournalier);
  }

  void _showPaymentMethodDialog(BuildContext context, String orderId, int montantJournalier) {
    _showAmountInputDialog(context, orderId, montantJournalier);
  }

  void _showAmountInputDialog(BuildContext context, String orderId, int montantJournalier) {
    final TextEditingController montantController = TextEditingController();
    montantController.text = montantJournalier.toString();

    // Variables pour le calcul en temps réel
    int versementsComplets = 1; // Par défaut, 1 jour
    double monnaie = 0;
    int versementsRestants = int.tryParse(_order['reste']?.toString() ?? _order['versementsRestants']?.toString() ?? '0') ?? 0;
    bool excedentDetecte = false;
    PaymentMethod selectedPaymentMethod = PaymentMethod.cinetpay;
    double monnaieDisponible = 0;
  
  // Fonction pour calculer les jours et la monnaie
  void calculerVersement(String value) {
    final double montantVerse = double.tryParse(value) ?? 0;
    // Calculer le nombre de jours que le montant peut couvrir
    int joursCouverts = (montantVerse / montantJournalier).floor();
    
    // Vérifier si ce nombre dépasse les jours restants
    excedentDetecte = joursCouverts > versementsRestants;
    
    if (excedentDetecte && versementsRestants > 0) {
      // Limiter les versements complets aux jours restants
      versementsComplets = versementsRestants;
      // Calculer la monnaie (tout ce qui dépasse le montant nécessaire pour les jours restants)
      monnaie = montantVerse - (versementsRestants * montantJournalier);
    } else {
      // Calcul normal
      versementsComplets = joursCouverts;
      monnaie = montantVerse - (joursCouverts * montantJournalier);
    }
  }
  
  // Calculer les valeurs initiales
  calculerVersement(montantController.text);

  // Charger la monnaie disponible
  _loadMonnaieDisponible().then((montant) {
    monnaieDisponible = montant;
  });

  // Utiliser un BuildContext local pour éviter les problèmes de contexte
  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext stateContext, StateSetter setState) {
          return AlertDialog(
            title: Text(
              'Effectuer un versement',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.textColor,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Montant journalier: ${_formatPrice(montantJournalier)} FCFA',
                    style: TextStyle(
                      color: AppTheme.color.brunGris,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jours restants: $versementsRestants',
                    style: TextStyle(
                      color: AppTheme.color.brunGris,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Champ de saisie du montant
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Montant à verser',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.color.brunGris,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: montantController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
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
                  const SizedBox(height: 24),

                  // Sélecteur de méthode de paiement
                  PaymentMethodSelector(
                    selectedMethod: selectedPaymentMethod,
                    onMethodChanged: (method) {
                      setState(() {
                        selectedPaymentMethod = method;
                      });
                    },
                    montantVerse: double.tryParse(montantController.text) ?? 0,
                    monnaieDisponible: monnaieDisponible,
                  ),

                  const SizedBox(height: 24),

                  // Résumé du versement
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.grey[200]!,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Résumé du versement',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Jours couverts:',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              '$versementsComplets jour(s)',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Monnaie:',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            Text(
                              '${_formatPrice(monnaie.toInt())} FCFA',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: monnaie > 0 ? AppTheme.color.greenColor : Colors.grey[800],
                              ),
                            ),
                          ],
                        ),
                        
                        // Afficher un message d'information si un excédent est détecté
                        if (excedentDetecte && versementsRestants > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.amber[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.amber[200]!,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: Colors.amber[800],
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Le montant saisi couvre plus que les $versementsRestants jour(s) restant(s). L\'excédent de ${_formatPrice(monnaie.toInt())} FCFA sera ajouté à votre monnaie.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.amber[900],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: Text(
                  'Annuler',
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  // Récupérer le montant saisi
                  final double montantVerse = double.tryParse(montantController.text) ?? 0;
                  
                  if (montantVerse <= 0) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(
                        content: Text('Veuillez entrer un montant valide'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  
                  // Fermer le dialogue
                  Navigator.of(dialogContext).pop();

                  // Traitement selon la méthode de paiement sélectionnée
                  if (selectedPaymentMethod == PaymentMethod.cinetpay) {
                    // Paiement via CinetPay
                    try {
                      final result = await OrderService.addVersementWithCinetPay(
                        context: context,
                        commandeId: orderId,
                        montant: montantVerse,
                        monnaie: monnaie,
                      );

                      if (result['success']) {
                        // Rafraîchir les données de la commande
                        await _loadOrderDetails();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result['message'] ?? 'Versement effectué avec succès'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(result['message'] ?? 'Erreur lors du versement'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Erreur: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } else {
                    // Paiement avec la monnaie (ancien système)
                    // Afficher un indicateur de chargement
                    BuildContext? loadingContext;
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (BuildContext ctx) {
                        loadingContext = ctx;
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      },
                    );

                    try {
                      // S'assurer que l'ID de commande est valide
                      final String orderId = _order['id'].toString();
                      if (orderId.isEmpty) {
                        throw Exception('ID de commande invalide');
                      }

                      print('Tentative de versement: orderId=$orderId, montant=$montantVerse, monnaie=$monnaie');

                      // Appeler l'API pour effectuer le versement
                      final result = await OrderService.addVersement(
                        orderId,
                        montantVerse,
                        monnaie: monnaie,
                      );
                    
                    print('Résultat du versement: $result');
                    
                    // Fermer l'indicateur de chargement en vérifiant si le contexte est toujours valide
                    if (loadingContext != null && Navigator.canPop(loadingContext!)) {
                      Navigator.pop(loadingContext!);
                    }
                    
                    if (result['success']) {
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
                                  excedentDetecte && versementsRestants > 0
                                      ? 'Versement de $versementsComplets jour(s) effectué avec ${_formatPrice(monnaie.toInt())} FCFA de monnaie'
                                      : (versementsComplets > 0
                                          ? 'Versement de $versementsComplets jour(s) effectué'
                                          : 'Monnaie de ${_formatPrice(monnaie.toInt())} FCFA ajoutée'),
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
                      
                      // Recharger les détails de la commande après un court délai
                      // pour laisser le temps à l'API de mettre à jour les données
                      Future.delayed(const Duration(seconds: 1), () {
                        _loadOrderDetails();
                      });
                    } else {
                      // Afficher un message d'erreur
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(result['message'] ?? 'Erreur lors du versement'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } catch (e) {
                    print('Exception lors du versement: $e');
                    
                    // Fermer l'indicateur de chargement en vérifiant si le contexte est toujours valide
                    if (loadingContext != null && Navigator.canPop(loadingContext!)) {
                      Navigator.pop(loadingContext!);
                    }
                    
                    // Afficher un message d'erreur
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erreur: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    }
                  }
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
            ],
          );
        },
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    // Ajouter des logs pour déboguer
    print('Building OrderDetailScreen');
    print('_isLoading: $_isLoading');
    print('_error: $_error');
    if (!_isLoading && _error == null) {
      print('_order keys: ${_order.keys.toList()}');
      print('_order[versements] type: ${_order['versements']?.runtimeType}');
      print('_order[features] type: ${_order['features']?.runtimeType}');
    }

    if (_isLoading) {
      return _buildLoadingScreen();
    }

    if (_error != null) {
      return _buildErrorScreen();
    }

    final bool isActive = _order['status'] == 'En cours';

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              stretch: true,
              backgroundColor: Colors.white,
              elevation: innerBoxIsScrolled ? 4 : 0,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Image du produit avec effet parallaxe
                    Hero(
                      tag: 'product_image_${_order['id']}',
                      child: ImageUtils.networkImageWithErrorHandling(
                        imageUrl:
                            _order['imageUrl']?.toString() ??
                            'assets/images/product_default.jpg',
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        placeholderColor: Colors.grey[200],
                        placeholderIcon: Icons.image_not_supported_rounded,
                        placeholderIconSize: 64,
                      ),
                    ),
                    // Dégradé pour meilleure lisibilité
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.5),
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                    // Informations du produit en bas de l'image
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _order['productName'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                              shadows: [
                                Shadow(
                                  blurRadius: 10,
                                  color: Colors.black54,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      isActive
                                          ? AppTheme.color.orangeColor
                                              .withOpacity(0.9)
                                          : AppTheme.color.greenColor
                                              .withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _order['status'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${_formatPrice(_order['totalPrice'])} FCFA',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 10,
                                      color: Colors.black54,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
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
              actions: [
                if (isActive)
                  Container(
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
                      icon: Icon(
                        Icons.add_circle_outline,
                        color: AppTheme.color.primaryColor,
                      ),
                      onPressed: () {
                        _showVersementDialog(context, _order['dailyPrice']);
                      },
                      tooltip: 'Effectuer un versement',
                    ),
                  ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(48),
                child: Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: AppTheme.color.primaryColor,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: AppTheme.color.primaryColor,
                    indicatorWeight: 3,
                    tabs: const [Tab(text: 'Détails'), Tab(text: 'Versements')],
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [_buildDetailsTab(isActive), _buildPaymentsTab()],
        ),
      ),
      floatingActionButton:
          isActive
              ? FloatingActionButton.extended(
                onPressed: () {
                  _showVersementDialog(context, _order['dailyPrice']);
                },
                backgroundColor: AppTheme.color.primaryColor,
                icon: const Icon(Icons.add),
                label: const Text('Verser'),
                elevation: 4,
              )
              : null,
    );
  }

  Widget _buildDetailsTab(bool isActive) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Carte de progression
        _buildProgressCard(isActive),
        const SizedBox(height: 20),

        // Détails du produit
        _buildProductDetailsCard(),
        const SizedBox(height: 20),

        // Informations de paiement
        _buildPaymentInfoCard(isActive),
      ],
    );
  }

  Widget _buildPaymentsTab() {
  // S'assurer que versements est une liste valide
  final List<dynamic> versements =
      _order.containsKey('versements')
          ? (_order['versements'] is List ? _order['versements'] : [])
          : [];

  return SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Historique des versements',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.color.brunGris,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.color.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_order['versementsEffectues']} / ${_order['duration']}',
                    style: TextStyle(
                      color: AppTheme.color.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Liste des versements
            if (versements.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'Aucun versement effectué',
                    style: TextStyle(
                      color: AppTheme.color.brunGris,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (context, index) => const Divider(),
                itemCount: versements.length,
                itemBuilder: (context, index) {
                  final versement = versements[index];
                  
                  // Extraire les informations du versement avec des valeurs par défaut
                  // Utiliser les nouveaux champs de la réponse API
                  final String dateVersement = versement['date_vers'] ?? versement['date'] ?? 'Date inconnue';
                  final String heureVersement = versement['heure_vers'] ?? '';
                  
                  // Formater la date correctement
                  final String dateFormatee = DateUtils.formatToFrenchDate(dateVersement);
                  
                  // Extraire les montants
                  final int montantVerse = int.tryParse(versement['montant_vers']?.toString() ?? 
                                          versement['montant_saisi']?.toString() ?? 
                                          versement['montant']?.toString() ?? '0') ?? 0;
                  
                  final int montantPaye = int.tryParse(versement['montant_payer']?.toString() ?? '0') ?? 0;
                  final int montantReste = int.tryParse(versement['montant_reste']?.toString() ?? '0') ?? 0;
                  
                  final int monnaie = int.tryParse(versement['monnaie']?.toString() ?? '0') ?? 0;
                  final String methode = versement['methode_paiement']?.toString() ?? 'Paiement direct';
                  
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.color.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.payment,
                        color: AppTheme.color.primaryColor,
                      ),
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Versement #${index + 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          dateFormatee,
                          style: TextStyle(
                            color: AppTheme.color.brunGris,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Versé: ${_formatPrice(montantVerse)} FCFA',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                            if (heureVersement.isNotEmpty)
                              Text(
                                heureVersement,
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Total payé: ${_formatPrice(montantPaye)} FCFA',
                                style: TextStyle(
                                  color: AppTheme.color.greenColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Reste: ${_formatPrice(montantReste)} FCFA',
                                style: TextStyle(
                                  color: AppTheme.color.orangeColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (monnaie > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              'Monnaie: ${_formatPrice(monnaie)} FCFA',
                              style: TextStyle(
                                color: AppTheme.color.greenColor,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          'Méthode: $methode',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              
            const SizedBox(height: 24),

            // Statistiques de paiement
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Versé',
                    '${_formatPrice(_order['montantVerse'])} FCFA',
                    AppTheme.color.greenColor,
                    Icons.check_circle_outline,
                  ),
                ),
                Container(height: 40, width: 1, color: Colors.grey[200]),
                Expanded(
                  child: _buildStatItem(
                    'Restant',
                    '${_formatPrice(_order['montantRestant'])} FCFA',
                    _order['versementsRestants'] > 0 ? AppTheme.color.orangeColor : Colors.grey,
                    Icons.pending_outlined,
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

  Widget _buildProgressCard(bool isActive) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progression',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.color.brunGris,
                  ),
                ),
                Text(
                  '${(_order['progress'] * 100).toInt()}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color:
                        isActive
                            ? AppTheme.color.orangeColor
                            : AppTheme.color.greenColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Barre de progression stylisée
            Container(
              height: 12,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Stack(
                children: [
                  FractionallySizedBox(
                    widthFactor: _order['progress'],
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors:
                              isActive
                                  ? [
                                    AppTheme.color.primaryColor,
                                    AppTheme.color.orangeColor,
                                  ]
                                  : [
                                    AppTheme.color.greenColor.withOpacity(0.7),
                                    AppTheme.color.greenColor,
                                  ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Statistiques de paiement
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Versé',
                    '${_formatPrice(_order['montantVerse'])} FCFA',
                    AppTheme.color.greenColor,
                    Icons.check_circle_outline,
                  ),
                ),
                Container(height: 40, width: 1, color: Colors.grey[200]),
                Expanded(
                  child: _buildStatItem(
                    'Restant',
                    '${_formatPrice(_order['montantRestant'])} FCFA',
                    isActive ? AppTheme.color.orangeColor : Colors.grey,
                    Icons.pending_outlined,
                  ),
                ),
              ],
            ),

            if (isActive) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),

              // Prochaine échéance
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.color.orangeColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.event_note_outlined,
                      color: AppTheme.color.orangeColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prochain versement',
                          style: TextStyle(
                            color: AppTheme.color.brunGris,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          _order['nextPaymentDate'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.color.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_formatPrice(_order['dailyPrice'])} FCFA',
                      style: TextStyle(
                        color: AppTheme.color.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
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

  Widget _buildStatItem(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(color: AppTheme.color.brunGris, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildProductDetailsCard() {
    // Vérifier si features existe, sinon utiliser une liste vide
    final List<dynamic> features =
        _order.containsKey('features') && _order['features'] is List
            ? _order['features'] as List
            : <dynamic>[];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Détails du produit',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.brunGris,
              ),
            ),
            const SizedBox(height: 16),
            
            // Description du produit
            Text(
              _order['description'],
              style: TextStyle(
                fontSize: 15,
                color: AppTheme.color.brunGris,
                height: 1.5,
              ),
            ),
            
            // Caractéristiques (si disponibles)
            if (features.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Caractéristiques',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.color.brunGris,
                ),
              ),
              const SizedBox(height: 12),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemCount: features.length,
                itemBuilder: (context, index) {
                  return Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.color.primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          color: AppTheme.color.primaryColor,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          features[index].toString(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],

            // Date de commande et date estimée de fin
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            
            Text(
              'Informations de dates',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.brunGris,
              ),
            ),
            const SizedBox(height: 12),

            // Date de commande
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Date de commande',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.color.brunGris,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _order['orderDate']?.toString() ?? 'N/A',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Date de fin estimée
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Date de fin estimée',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.color.brunGris,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _order['estimatedCompletionDate']?.toString() ?? 'N/A',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Date du prochain paiement
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prochain versement',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.color.brunGris,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _order['nextPaymentDate']?.toString() ?? 'N/A',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfoCard(bool isActive) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informations de paiement',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.brunGris,
              ),
            ),
            const SizedBox(height: 16),

            _buildInfoRow(
              'Prix journalier',
              '${_formatPrice(_order['dailyPrice'])} FCFA',
            ),
            _buildInfoRow('Durée totale', '${_order['duration']} jours'),
            _buildInfoRow(
              'Montant total',
              '${_formatPrice(_order['totalPrice'])} FCFA',
            ),
            const Divider(height: 32),
            _buildInfoRow(
              'Jours payés',
              '${_order['versementsEffectues']} jours',
            ),
            _buildInfoRow(
              'Jours restants',
              '${_order['versementsRestants']} jours',
            ),

            if (!isActive) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.color.greenColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: AppTheme.color.greenColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Commande terminée',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.color.greenColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tous les versements ont été effectués',
                            style: TextStyle(
                              color: AppTheme.color.brunGris,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: AppTheme.color.brunGris, fontSize: 15),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingScreen() {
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

  Widget _buildErrorScreen() {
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
                _error!,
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
}
