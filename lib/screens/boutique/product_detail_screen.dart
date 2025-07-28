import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:callitris/utils/appTheme.dart';
import 'package:callitris/screens/boutique/my_orders_screen.dart';
import 'package:callitris/services/order_service.dart';
import 'package:callitris/services/auth_service.dart';
import 'package:callitris/widgets/fullscreen_image_viewer.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late int _totalPrice;
  late int _dailyPrice;
  late int _duration;
  bool _isExpanded = false;
  bool _isCashPayment = false; // Par défaut, paiement journalier
  
  @override
  void initState() {
    super.initState();
    // Utiliser la durée définie dans le produit (nombre_jour_cat)
    _duration = widget.product['nombre_jour_cat'] ?? 150;
    _dailyPrice = widget.product['journalier_cat'] ?? widget.product['dailyPrice'] ?? 0;
    _calculateTotalPrice();
  }

  void _calculateTotalPrice() {
    if (_isCashPayment) {
      // Prix cash avec remise de 15%
      _totalPrice = widget.product['cashPrice'] ?? 
                   (widget.product['price'] * 0.85).toInt();
    } else {
      // Prix total pour paiement journalier
      _totalPrice = _dailyPrice * _duration;
    }
  }


  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(child: _buildProductInfo()),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Prix total',
                    style: TextStyle(
                      color: AppTheme.color.brunGris,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${_formatPrice(_totalPrice)} FCFA',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.color.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                _showOrderConfirmationDialog();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Commander',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  

  Widget _buildPaymentOption({
  required IconData icon,
  required String title,
  required String subtitle,
  required String price,
  required bool isRecommended,
  required bool isSelected,
  required VoidCallback onSelect,
}) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: isSelected 
          ? AppTheme.color.primaryColor.withOpacity(0.05) 
          : Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: isSelected 
            ? AppTheme.color.primaryColor 
            : Colors.grey[300]!,
        width: isSelected ? 2 : 1,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected 
                    ? AppTheme.color.primaryColor.withOpacity(0.1) 
                    : Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected 
                    ? AppTheme.color.primaryColor 
                    : Colors.grey[700],
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isSelected 
                          ? AppTheme.color.primaryColor 
                          : Colors.black,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isRecommended)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.color.greenColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Recommandé',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.color.greenColor,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          price,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isSelected 
                ? AppTheme.color.primaryColor 
                : Colors.black87,
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Bouton de sélection
        ElevatedButton(
          onPressed: onSelect,
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected 
                ? AppTheme.color.primaryColor 
                : Colors.grey[200],
            foregroundColor: isSelected 
                ? Colors.white 
                : Colors.black87,
            elevation: 0,
            minimumSize: const Size(double.infinity, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            isSelected ? 'Sélectionné' : 'Choisir cette option',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    ),
  );
}

void _showOrderConfirmationDialog() {
  final int totalAmount = _totalPrice; // Utiliser le prix total déjà calculé
  
  // Extraire les informations du produit pour le résumé
  final String name = widget.product['name'] ?? 'Produit sans nom';
  final String description = widget.product['description'] ?? 'Aucune description disponible';
  final String imageUrl = widget.product['imageUrl'] ?? '';
  final String price = _formatPrice(totalAmount);
  final bool isCashPayment = _isCashPayment;
  
  // Afficher le dialogue de confirmation avec résumé du produit
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        'Confirmer la commande',
        style: TextStyle(color: AppTheme.color.primaryColor),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image du produit
            if (imageUrl.isNotEmpty)
              Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey[100],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 40,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
              ),
            
            const SizedBox(height: 16),
            
            // Nom du produit
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Prix
            Row(
              children: [
                Icon(
                  Icons.monetization_on,
                  size: 18,
                  color: AppTheme.color.primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  '$price FCFA',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.color.primaryColor,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            // Modalité de paiement
            Row(
              children: [
                Icon(
                  isCashPayment ? Icons.payments_outlined : Icons.calendar_today,
                  size: 18,
                  color: isCashPayment ? AppTheme.color.greenColor : AppTheme.color.orangeColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isCashPayment
                        ? 'Paiement unique (remise de 15%)'
                        : '${_formatPrice(_dailyPrice)} FCFA par jour pendant $_duration jours',
                    style: TextStyle(
                      fontSize: 14,
                      color: isCashPayment ? AppTheme.color.greenColor : AppTheme.color.orangeColor,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Description courte
            Text(
              'Description:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.color.brunGris,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.color.brunGris,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            
            const SizedBox(height: 16),
            
            // Informations de livraison
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Informations de livraison:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppTheme.color.textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        size: 16,
                        color: AppTheme.color.brunGris,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Livraison gratuite',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.color.brunGris,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: AppTheme.color.brunGris,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Délai: 24-48h après confirmation',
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
            
            const SizedBox(height: 16),
            
            // Note
            Text(
              'En confirmant cette commande, vous acceptez les conditions générales de vente.',
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppTheme.color.brunGris,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(
            'Annuler',
            style: TextStyle(color: AppTheme.color.brunGris),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            _processOrder();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.color.primaryColor,
            foregroundColor: Colors.white,
          ),
          child: const Text('Confirmer'),
        ),
      ],
    ),
  );
}

  void _showCitySelectionDialog(int totalAmount, bool isCashPayment) {
    final TextEditingController cityController = TextEditingController();
    final List<String> availableCities = [
      'Abidjan',
      'Bouaké',
      'Daloa',
      'Yamoussoukro',
      'Korhogo',
      'San-Pédro',
      'Man',
      'Gagnoa',
      'Divo',
      'Abengourou',
    ];
    String? selectedCity;

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: Text(
                  'Sélectionnez votre ville',
                  style: TextStyle(color: AppTheme.color.primaryColor),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pour finaliser votre commande, veuillez sélectionner votre ville de livraison :',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          hint: const Text('Sélectionnez une ville'),
                          value: selectedCity,
                          items:
                              availableCities.map((String city) {
                                return DropdownMenuItem<String>(
                                  value: city,
                                  child: Text(city),
                                );
                              }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              selectedCity = newValue;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Ou entrez une autre ville :',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: cityController,
                      decoration: InputDecoration(
                        hintText: 'Entrez le nom de votre ville',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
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
                            'Cette information sera utilisée pour la livraison de votre commande.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.color.brunGris,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      'Annuler',
                      style: TextStyle(color: AppTheme.color.brunGris),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      // Déterminer la ville sélectionnée (soit depuis la liste déroulante, soit depuis le champ texte)
                      final String city =
                          selectedCity ?? cityController.text.trim();

                      if (city.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Veuillez sélectionner ou entrer une ville',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      Navigator.of(context).pop();
                      _showFinalOrderConfirmationDialog(
                        totalAmount,
                        isCashPayment,
                        city,
                      );

                      // Enregistrer la ville dans le profil utilisateur pour les futures commandes
                      // TODO: Implémenter la sauvegarde de la ville dans le profil utilisateur
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.color.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Continuer'),
                  ),
                ],
              );
            },
          ),
    );
  }

  void _processOrder() async {
  // Simuler un traitement de commande
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Traitement de votre commande...'),
        ],
      ),
    ),
  );

  try {
    // Récupérer l'ID du produit
    final String itemId = widget.product['id'].toString();
    
    // Passer la commande
    final result = await OrderService.placeOrder(itemId);
    
    // Fermer le dialogue de chargement
    Navigator.pop(context);
    
    if (result['success']) {
      // Afficher un message de succès
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            'Commande confirmée',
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
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                result['message'] ?? 'Votre commande a été enregistrée avec succès !',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Vous pouvez suivre l\'état de votre commande dans la section "Mes commandes".',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Fermer'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyOrdersScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Voir mes commandes'),
            ),
          ],
        ),
      );
    } else {
      // Afficher un message d'erreur
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(
            'Erreur',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                result['message'] ?? 'Une erreur est survenue lors du traitement de votre commande.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  } catch (e) {
    // Fermer le dialogue de chargement
    Navigator.pop(context);
    
    // Afficher un message d'erreur
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Erreur: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  void _showPaymentOptions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Options de paiement',
            style: TextStyle(color: AppTheme.color.primaryColor),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.credit_card,
                  color: AppTheme.color.primaryColor,
                ),
                title: const Text('Paiement par carte'),
                onTap: () {
                  Navigator.of(context).pop();
                  // Ajoutez ici la logique pour le paiement par carte
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.monetization_on,
                  color: AppTheme.color.primaryColor,
                ),
                title: const Text('Paiement en espèces'),
                onTap: () {
                  Navigator.of(context).pop();
                  // Ajoutez ici la logique pour le paiement en espèces
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.payment,
                  color: AppTheme.color.primaryColor,
                ),
                title: const Text('Paiement par virement'),
                onTap: () {
                  Navigator.of(context).pop();
                  // Ajoutez ici la logique pour le paiement par virement
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.phone_android,
                  color: AppTheme.color.primaryColor,
                ),
                title: const Text('Mobile Money'),
                onTap: () {
                  Navigator.of(context).pop();
                  // Ajoutez ici la logique pour le paiement par Mobile Money
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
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

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]} ',
    );
  }

  Widget _buildAppBar() {
    // Vérifier si l'URL de l'image est une URL complète ou un chemin relatif
    final String imageUrl = widget.product['imageUrl'];
    final bool isNetworkImage =
        imageUrl.startsWith('http://') ||
        imageUrl.startsWith('https://') ||
        imageUrl.contains('public/img') ||
        imageUrl.startsWith('/');

    return SliverAppBar(
      expandedHeight: 300.0,
      backgroundColor: Colors.white,
      elevation: 0,
      pinned: true,
      stretch: true,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.assignment, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyOrdersScreen()),
              );
            },
            tooltip: 'Mes commandes',
          ),
        ),
        // Ajouter un bouton de partage
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.share, color: Colors.black),
            onPressed: () {
              // Logique de partage
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Partage du produit...')),
              );
            },
            tooltip: 'Partager',
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: GestureDetector(
          onTap: () {
            // Ouvrir l'image en plein écran
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    FullscreenImageViewer(
                  imageUrl: imageUrl,
                  heroTag: 'product-${widget.product['id']}',
                  isNetworkImage: isNetworkImage,
                ),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
                transitionDuration: const Duration(milliseconds: 300),
                opaque: false,
              ),
            );
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'product-${widget.product['id']}',
                child: isNetworkImage
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          print(
                            'Erreur de chargement d\'image: $imageUrl - $error',
                          );
                          return Container(
                            color: Colors.grey[200],
                            child: Center(
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey[400],
                                size: 60,
                              ),
                            ),
                          );
                        },
                      )
                    : Image.asset(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[200],
                            child: Center(
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey[400],
                                size: 60,
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Indicateur visuel pour montrer que l'image est cliquable
              Positioned(
                bottom: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.zoom_in,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Voir en grand',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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

  Widget _buildProductInfo() {
    // Récupérer les caractéristiques du produit si elles existent
    final List<dynamic>? features =
        widget.product['features'] as List<dynamic>?;
    final String categoryName =
        widget.product['categoryName'] ?? 'Non catégorisé';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section principale avec nom, prix, etc.
        Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Catégorie du produit
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.color.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.category,
                          size: 14,
                          color: AppTheme.color.primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          categoryName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.color.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Badge de disponibilité
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (widget.product['inStock'] ?? false)
                              ? AppTheme.color.greenColor.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      (widget.product['inStock'] ?? false)
                          ? 'En stock'
                          : 'Rupture de stock',
                      style: TextStyle(
                        color:
                            (widget.product['inStock'] ?? false)
                                ? AppTheme.color.greenColor
                                : Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Nom du produit
              Text(
                widget.product['name'],
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),

              // Prix total
              Row(
                children: [
                  Text(
                    '${_formatPrice(widget.product['price'])} FCFA',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.color.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (widget.product['cashPrice'] != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.color.greenColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Cash: ${_formatPrice(widget.product['cashPrice'])} FCFA',
                        style: TextStyle(
                          color: AppTheme.color.greenColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Prix journalier avec durée définie
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.color.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.calendar_today,
                        color: AppTheme.color.primaryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Paiement journalier',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Dans la méthode _buildProductInfo(), pour le prix journalier
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black,
                              ),
                              children: [
                                TextSpan(
                                  text: '${_formatPrice(_dailyPrice)} FCFA',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.color.primaryColor,
                                  ),
                                ),
                                TextSpan(
                                  text: ' × $_duration jours',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.color.orangeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Durée: $_duration jours',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.color.orangeColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Sélecteur de durée
              // Dans la méthode _buildProductInfo(), remplacer la section de sélection de durée par :

              // Affichage de la durée fixe
              const SizedBox(height: 24),
              Text(
                'Durée de paiement',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.color.primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.color.primaryColor.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.color.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.calendar_today,
                        color: AppTheme.color.primaryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Durée fixe',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black,
                              ),
                              children: [
                                TextSpan(
                                  text: '$_duration jours',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.color.primaryColor,
                                  ),
                                ),
                                TextSpan(
                                  text: ' (${(_duration / 30).round()} mois)',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.color.orangeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Fixe',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.color.orangeColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Description
              const SizedBox(height: 24),
              Text(
                'Description',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.product['description'] ??
                    'Aucune description disponible.',
                style: TextStyle(
                  color: Colors.grey[600],
                  height: 1.5,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),

        // Caractéristiques du produit
        if (features != null && features.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Caractéristiques',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 16),
                ...features
                    .map(
                      (feature) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppTheme.color.greenColor,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                feature,
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ],
            ),
          ),

        // Options de paiement
        // Options de paiement
Container(
  padding: const EdgeInsets.all(24),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Options de paiement',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.grey[800],
        ),
      ),
      const SizedBox(height: 16),
      _buildPaymentOption(
        icon: Icons.payments_outlined,
        title: 'Paiement cash',
        subtitle: 'Économisez 15% sur le prix total',
        price: '${_formatPrice(widget.product['cashPrice'] ?? (widget.product['price'] * 0.85).toInt())} FCFA',
        isRecommended: true,
        isSelected: _isCashPayment,
        onSelect: () {
          setState(() {
            _isCashPayment = true;
            _calculateTotalPrice();
          });
        },
      ),
      const SizedBox(height: 12),
      _buildPaymentOption(
        icon: Icons.calendar_today_outlined,
        title: 'Paiement journalier',
        subtitle: '$_duration versements de ${_formatPrice(_dailyPrice)} FCFA',
        price: '${_formatPrice(_dailyPrice * _duration)} FCFA au total',
        isRecommended: false,
        isSelected: !_isCashPayment,
        onSelect: () {
          setState(() {
            _isCashPayment = false;
            _calculateTotalPrice();
          });
        },
      ),
    ],
  ),
),

        // Informations de livraison
        Container(
          padding: const EdgeInsets.all(24),
          color: Colors.grey[50],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informations de livraison',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 16),
              _buildInfoItem(
                icon: Icons.local_shipping_outlined,
                title: 'Livraison gratuite',
                subtitle: 'Pour toutes les commandes',
              ),
              const SizedBox(height: 12),
              _buildInfoItem(
                icon: Icons.access_time,
                title: 'Délai de livraison',
                subtitle: '24-48 heures après confirmation',
              ),
              const SizedBox(height: 12),
              _buildInfoItem(
                icon: Icons.security,
                title: 'Garantie',
                subtitle: 'Garantie fabricant incluse',
              ),
            ],
          ),
        ),

        // Espace en bas pour éviter que le contenu ne soit caché par la barre de navigation
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: AppTheme.color.primaryColor, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showFinalOrderConfirmationDialog(
  int totalAmount,
  bool isCashPayment,
  String city,
) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        'Confirmer la commande',
        style: TextStyle(color: AppTheme.color.primaryColor),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.product['name'],
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Prix total: ${_formatPrice(totalAmount)} FCFA',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Modalités de paiement:',
            style: TextStyle(color: AppTheme.color.brunGris),
          ),
          const SizedBox(height: 4),
          Text(
            isCashPayment
                ? 'Paiement unique (remise de 15%)'
                : '${_formatPrice(_dailyPrice)} FCFA par jour pendant $_duration jours',
            style: TextStyle(
              color: isCashPayment
                  ? AppTheme.color.greenColor
                  : AppTheme.color.orangeColor,
            ),
          ),
          const SizedBox(height: 8),
          if (!isCashPayment)
            Text(
              'Durée de paiement: $_duration jours',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppTheme.color.primaryColor,
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.location_on,
                size: 18,
                color: AppTheme.color.primaryColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Livraison à $city',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showCitySelectionDialog(totalAmount, isCashPayment);
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Modifier',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.color.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'En confirmant cette commande, vous vous engagez à effectuer les versements selon les modalités indiquées.',
            style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(
            'Annuler',
            style: TextStyle(color: AppTheme.color.brunGris),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            _processOrder();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.color.primaryColor,
            foregroundColor: Colors.white,
          ),
          child: const Text('Confirmer'),
        ),
      ],
    ),
  );
}
  
}
