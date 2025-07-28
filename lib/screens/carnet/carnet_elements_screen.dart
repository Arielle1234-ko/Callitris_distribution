import 'package:flutter/material.dart';
import 'package:callitris/utils/appTheme.dart';
import 'package:callitris/services/carnet_service.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../../utils/image_utils.dart';

class CarnetElementsScreen extends StatefulWidget {
  final String carnetId;
  final String carnetName;
  final Map<String, dynamic> carnetData;
  final List<Map<String, dynamic>>? preloadedElements;

  const CarnetElementsScreen({
    Key? key,
    required this.carnetId,
    required this.carnetName,
    required this.carnetData,
    this.preloadedElements,
  }) : super(key: key);

  @override
  State<CarnetElementsScreen> createState() => _CarnetElementsScreenState();
}

class _CarnetElementsScreenState extends State<CarnetElementsScreen> {
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';
  List<Map<String, dynamic>> _carnetElements = [];
  bool _viewAsGrid = true; // Pour basculer entre la vue grille et liste

  @override
  void initState() {
    super.initState();
    
    // Tester le formatage d'URL
    ImageUtils.testFormatImageUrl();
    
    // Utiliser les éléments préchargés si disponibles, sinon les charger
    if (widget.preloadedElements != null &&
        widget.preloadedElements!.isNotEmpty) {
      setState(() {
        _carnetElements = widget.preloadedElements!;
      });
    } else {
      _loadCarnetElements();
    }
  }

  Future<void> _loadCarnetElements() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final result = await CarnetService.getCarnetElements(widget.carnetId);

      if (result['success']) {
        final data = result['data'];
        print("Type de données reçues: ${data.runtimeType}");

        // Traiter la structure spécifique de la réponse
        if (data is List && data.isNotEmpty) {
          if (data[0] is List) {
            // Structure observée: [ [ {item1}, {item2}, ... ] ]
            print("Structure détectée: liste de listes");
            setState(() {
              _carnetElements = List<Map<String, dynamic>>.from(data[0]);
              _isLoading = false;
            });
          } else {
            // Structure alternative: [ {item1}, {item2}, ... ]
            print("Structure détectée: liste simple");
            setState(() {
              _carnetElements = List<Map<String, dynamic>>.from(data);
              _isLoading = false;
            });
          }
        } else if (data is Map && data.containsKey('id_kit')) {
          // Structure pour un seul élément: { id_kit: ..., ... }
          print("Structure détectée: élément unique");
          setState(() {
            _carnetElements = [Map<String, dynamic>.from(data)];
            _isLoading = false;
          });
        } else {
          print("Structure non reconnue ou vide");
          setState(() {
            _isLoading = false;
            _hasError = true;
            _errorMessage = 'Format de données non reconnu';
          });
        }
      } else {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = result['message'];
        });
      }
    } catch (e) {
      print("Exception lors du chargement des éléments: $e");
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Erreur lors du chargement des éléments: $e';
      });
    }
  }

  void _addToCart(Map<String, dynamic> item) async {
  // Vérifier si l'utilisateur est connecté
  final isLoggedIn = await AuthService.isLoggedIn();

  if (!isLoggedIn) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Veuillez vous connecter pour commander'),
        backgroundColor: Colors.red,
      ),
    );
    // Rediriger vers la page de connexion
    // Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
    return;
  }

  // Extraire les informations du produit pour le résumé
  final String name = item['option_kit'] ?? item['nom'] ?? 'Pack sans nom';
  final String description = item['description_kit'] ?? item['description'] ?? 'Aucune description disponible';
  
  // Traiter le prix avec plus de robustesse
  String price = 'N/A';
  if (item.containsKey('montant_total_kit') && item['montant_total_kit'] != null) {
    price = _formatPrice(item['montant_total_kit']);
  } else if (item.containsKey('prix_kit') && item['prix_kit'] != null) {
    price = _formatPrice(item['prix_kit']);
  } else if (item.containsKey('prix') && item['prix'] != null) {
    price = _formatPrice(item['prix']);
  }

  // Traiter l'URL de l'image
  String imageUrl = '';
  if (item['photo_kit'] != null && item['photo_kit'].toString().isNotEmpty) {
    final String photoPath = item['photo_kit'].toString();
    if (photoPath.startsWith('http')) {
      imageUrl = photoPath;
    } else {
      // Nettoyer le chemin pour éviter les doublons de "app/"
      String cleanPath = photoPath;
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
            _processOrder(item);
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

// Nouvelle méthode pour traiter la commande après confirmation
void _processOrder(Map<String, dynamic> item) async {
  // Afficher un dialogue de chargement
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return const Center(child: CircularProgressIndicator());
    },
  );
  
  try {
    // Récupérer l'ID de l'élément
    final String itemId = item['id_kit']?.toString() ?? item['id']?.toString() ?? '';
    
    if (itemId.isEmpty) {
      // Fermer le dialogue de chargement
      Navigator.pop(context);
      
      // Afficher un message d'erreur
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d\'identifier le produit. Veuillez réessayer.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    // Passer la commande
    final result = await OrderService.placeOrder(itemId, isCarnet: true);
    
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
    } else {
      // Vérifier si c'est une erreur de stock
      if (result.containsKey('stockError') && result['stockError'] == true) {
        // Afficher un dialogue spécifique pour les ruptures de stock
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(
              'Produit indisponible',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  color: Colors.red,
                  size: 64,
                ),
                const SizedBox(height: 16),
                Text(
                  result['message'] ?? 'Ce produit est actuellement en rupture de stock.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Veuillez essayer un autre produit ou réessayer plus tard.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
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
                child: const Text('Compris'),
              ),
            ],
          ),
        );
      } else {
        // Afficher un message d'erreur général
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Erreur lors de la commande'),
            backgroundColor: Colors.red,
          ),
        );
      }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          widget.carnetName,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppTheme.color.textColor,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          // Bouton pour basculer entre la vue grille et liste
          IconButton(
            icon: Icon(
              _viewAsGrid ? Icons.view_list : Icons.grid_view,
              color: AppTheme.color.primaryColor,
            ),
            onPressed: () {
              setState(() {
                _viewAsGrid = !_viewAsGrid;
              });
            },
          ),
          // Bouton pour actualiser
          IconButton(
            icon: Icon(Icons.refresh, color: AppTheme.color.primaryColor),
            onPressed: _loadCarnetElements,
          ),
        ],
      ),
      body:
          _isLoading
              ? _buildLoadingState()
              : _hasError
              ? _buildErrorState()
              : _carnetElements.isEmpty
              ? _buildEmptyState()
              : _buildElementsList(),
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
                onPressed: _loadCarnetElements,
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
            Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'Aucun élément disponible',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.color.textColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ce carnet ne contient pas encore d\'éléments',
              style: TextStyle(fontSize: 16, color: AppTheme.color.brunGris),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton(
                onPressed: _loadCarnetElements,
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

  Widget _buildElementsList() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec informations sur le carnet
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.color.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.inventory_2,
                    color: AppTheme.color.primaryColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Éléments du carnet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.color.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_carnetElements.length} élément(s) disponible(s)',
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
          ),

          const SizedBox(height: 24),

          // Liste ou grille des éléments
          _viewAsGrid ? _buildElementsGrid() : _buildElementsListView(),
        ],
      ),
    );
  }

  Widget _buildElementsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _carnetElements.length,
      itemBuilder: (context, index) {
        final element = _carnetElements[index];
        return _buildElementCard(element);
      },
    );
  }

  Widget _buildElementsListView() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _carnetElements.length,
      itemBuilder: (context, index) {
        final element = _carnetElements[index];
        return _buildElementListItem(element);
      },
    );
  }

  Widget _buildElementCard(Map<String, dynamic> element) {
    // Log pour déboguer
    print("Élément à afficher: $element");

    // Extraire les valeurs avec des fallbacks
    final String id = element['id_kit']?.toString() ?? 'ID inconnu';
    final String name =
        element['option_kit'] ?? element['nom'] ?? 'Pack sans nom';
    final String description =
        element['description_kit'] ??
        element['description'] ??
        'Aucune description disponible';

    // Traiter le prix avec plus de robustesse
    String price = 'N/A';
    if (element.containsKey('montant_total_kit') &&
        element['montant_total_kit'] != null) {
      price = _formatPrice(element['montant_total_kit']);
    } else if (element.containsKey('prix_kit') && element['prix_kit'] != null) {
      price = _formatPrice(element['prix_kit']);
    } else if (element.containsKey('prix') && element['prix'] != null) {
      price = _formatPrice(element['prix']);
    }

    // Considérer tous les produits comme disponibles par défaut
    final bool isInStock = true;

    // Traiter l'URL de l'image
    String imageUrl = '';
    if (element['photo_kit'] != null &&
        element['photo_kit'].toString().isNotEmpty) {
      final String photoPath = element['photo_kit'].toString();
      if (photoPath.startsWith('http')) {
        imageUrl = photoPath;
      } else {
        // Nettoyer le chemin pour éviter les doublons de "app/"
        String cleanPath = photoPath;
        if (cleanPath.startsWith('app/')) {
          cleanPath = cleanPath.substring(4); // Enlever le préfixe "app/"
        }
        if (cleanPath.startsWith('public/')) {
          cleanPath = cleanPath.substring(7); // Enlever le préfixe "public/"
        }
        if (cleanPath.startsWith('../../')) {
          cleanPath = cleanPath.substring(6); // Enlever le préfixe "../../"
        }

        // Éviter le doublon de "public/" dans l'URL
        if (cleanPath.startsWith('public/')) {
          cleanPath = cleanPath.substring(7); // Enlever le second préfixe "public/"
        }

        // Construire l'URL complète
        imageUrl =
            'https://dev-mani.io/app.callitris-distribution.com/app/public/${cleanPath}';

        // Afficher l'URL pour débogage
        print("URL d'image formatée (carte): $imageUrl");
      }
    }

    // Générer une couleur basée sur l'ID
    final int colorSeed = id.hashCode;
    final List<Color> cardColors = [
      Color(0xFF5E72E4), // Bleu Djamo
      Color(0xFF11CDEF), // Bleu clair
      Color(0xFFFB6340), // Orange
      Color(0xFF2DCE89), // Vert
      Color(0xFFF5365C), // Rose
      Color(0xFFFFD600), // Jaune
    ];
    final Color cardColor = cardColors[colorSeed % cardColors.length];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Action lors du tap sur un élément
            _showElementDetails(element);
          },
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image ou placeholder
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(color: cardColor.withOpacity(0.1)),
                  child:
                      imageUrl.isNotEmpty
                          ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              print("Erreur de chargement d'image: $error");
                              return Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 48,
                                  color: cardColor,
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress
                                                  .cumulativeBytesLoaded /
                                              loadingProgress
                                                  .expectedTotalBytes!
                                          : null,
                                  color: cardColor,
                                ),
                              );
                            },
                          )
                          : Center(
                            child: Icon(
                              Icons.inventory_2,
                              size: 48,
                              color: cardColor,
                            ),
                          ),
                ),
              ),

              // Contenu
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge de disponibilité
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isInStock
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                     'Disponible',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isInStock ? Colors.green : Colors.red,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Nom de l'élément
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

                    // Description
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.color.brunGris,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    // Prix
                    Text(
                      '$price FCFA',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: cardColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildElementListItem(Map<String, dynamic> element) {
    // Extraire les valeurs avec des fallbacks
    final String id = element['id_kit']?.toString() ?? 'ID inconnu';
    final String name =
        element['option_kit'] ?? element['nom'] ?? 'Pack sans nom';
    final String description =
        element['description_kit'] ??
        element['description'] ??
        'Aucune description disponible';

    // Traiter le prix avec plus de robustesse
    String price = 'N/A';
    if (element.containsKey('montant_total_kit') &&
        element['montant_total_kit'] != null) {
      price = _formatPrice(element['montant_total_kit']);
    } else if (element.containsKey('prix_kit') && element['prix_kit'] != null) {
      price = _formatPrice(element['prix_kit']);
    } else if (element.containsKey('prix') && element['prix'] != null) {
      price = _formatPrice(element['prix']);
    }

    // Considérer tous les produits comme disponibles par défaut
    final bool isInStock = true;

    // Générer une couleur basée sur l'ID
    final int colorSeed = id.hashCode;
    final List<Color> cardColors = [
      Color(0xFF5E72E4), // Bleu Djamo
      Color(0xFF11CDEF), // Bleu clair
      Color(0xFFFB6340), // Orange
      Color(0xFF2DCE89), // Vert
      Color(0xFFF5365C), // Rose
      Color(0xFFFFD600), // Jaune
    ];
    final Color cardColor = cardColors[colorSeed % cardColors.length];

    // Traiter l'URL de l'image
    String imageUrl = '';
    if (element['photo_kit'] != null &&
        element['photo_kit'].toString().isNotEmpty) {
      final String photoPath = element['photo_kit'].toString();
      if (photoPath.startsWith('http')) {
        imageUrl = photoPath;
      } else {
        // Nettoyer le chemin pour éviter les doublons de "app/"
        String cleanPath = photoPath;
        if (cleanPath.startsWith('app/')) {
          cleanPath = cleanPath.substring(4); // Enlever le préfixe "app/"
        }
        if (cleanPath.startsWith('public/')) {
          cleanPath = cleanPath.substring(7); // Enlever le préfixe "public/"
        }
        if (cleanPath.startsWith('../../')) {
          cleanPath = cleanPath.substring(6); // Enlever le préfixe "../../"
        }
        
        // Éviter le doublon de "public/" dans l'URL
        if (cleanPath.startsWith('public/')) {
          cleanPath = cleanPath.substring(7); // Enlever le second préfixe "public/"
        }

        // Construire l'URL complète
        imageUrl =
            'https://dev-mani.io/app.callitris-distribution.com/app/public/${cleanPath}';

        // Afficher l'URL pour débogage
        print("URL d'image formatée (liste): $imageUrl");
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Action lors du tap sur un élément
            _showElementDetails(element);
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Image ou placeholder
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: cardColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child:
                      imageUrl.isNotEmpty
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                print("Erreur de chargement d'image: $error");
                                return Center(
                                  child: Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 32,
                                    color: cardColor,
                                  ),
                                );
                              },
                            ),
                          )
                          : Center(
                            child: Icon(
                              Icons.inventory_2,
                              size: 32,
                              color: cardColor,
                            ),
                          ),
                ),

                const SizedBox(width: 16),

                // Contenu
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badge de disponibilité
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              isInStock
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                         'Disponible' ,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color:  Colors.green ,
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Nom de l'élément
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

                      // Description
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.color.brunGris,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                // Prix
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$price FCFA',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: cardColor,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Bouton d'action
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: Material(
                        color: isInStock ? cardColor : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          onTap: isInStock ? () => _addToCart(element) : null,
                          borderRadius: BorderRadius.circular(18),
                          child: const Icon(
                            Icons.add_shopping_cart,
                            color: Colors.white,
                            size: 20,
                          ),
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

  void _showElementDetails(Map<String, dynamic> element) {
  // Extraire les valeurs avec des fallbacks
  final String id = element['id_kit']?.toString() ?? 'ID inconnu';
  final String name =
      element['option_kit'] ?? element['nom'] ?? 'Pack sans nom';
  final String description =
      element['description_kit'] ??
      element['description'] ??
      'Aucune description disponible';

  // Traiter le prix avec plus de robustesse
  String price = 'N/A';
  if (element.containsKey('montant_total_kit') &&
      element['montant_total_kit'] != null) {
    price = _formatPrice(element['montant_total_kit']);
  } else if (element.containsKey('prix_kit') && element['prix_kit'] != null) {
    price = _formatPrice(element['prix_kit']);
  } else if (element.containsKey('prix') && element['prix'] != null) {
    price = _formatPrice(element['prix']);
  }

  // Extraire la durée
  String duration = 'N/A';
  if (element.containsKey('duree_id') && element['duree_id'] != null) {
    duration = element['duree_id'].toString();
  }

  // Considérer tous les produits comme disponibles par défaut
  final bool isInStock = true;

  // Traiter l'URL de l'image
  String imageUrl = '';
  if (element['photo_kit'] != null &&
      element['photo_kit'].toString().isNotEmpty) {
    // Utiliser la méthode ImageUtils pour formater l'URL
    imageUrl = ImageUtils.formatImageUrl(element['photo_kit'].toString());
    
    // Afficher l'URL pour débogage
    print("URL d'image formatée: $imageUrl");
  }

    // Afficher la boîte de dialogue avec les détails
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.85,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Barre de poignée
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image mise en avant (plus grande)
                        Container(
                          height: 250,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                          ),
                          child:
                              imageUrl.isNotEmpty
                                  ? Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      print(
                                        "Erreur de chargement d'image: $imageUrl - $error",
                                      );
                                      return Center(
                                        child: Icon(
                                          Icons.image_not_supported_outlined,
                                          size: 64,
                                          color: Colors.grey,
                                        ),
                                      );
                                    },
                                  )
                                  : Center(
                                    child: Icon(
                                      Icons.inventory_2,
                                      size: 64,
                                      color: Colors.grey,
                                    ),
                                  ),
                        ),

                        // Informations détaillées
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Badge de disponibilité
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      isInStock
                                          ? Colors.green.withOpacity(0.1)
                                          : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                 'Disponible' ,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color:
                                         Colors.green ,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 16),

                              // Nom du produit
                              Text(
                                name,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.color.textColor,
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Prix
                              Text(
                                '$price FCFA',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.color.primaryColor,
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Description
                              Text(
                                'Description',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.color.textColor,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                description,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppTheme.color.brunGris,
                                  height: 1.5,
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Caractéristiques
                              Text(
                                'Caractéristiques',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.color.textColor,
                                ),
                              ),

                              const SizedBox(height: 16),

                              // Liste des caractéristiques
                              _buildFeatureItem(
                                Icons.access_time,
                                'Durée: $duration jours',
                              ),
                              _buildFeatureItem(Icons.inventory_2, 'ID: $id'),
                              _buildFeatureItem(
                                Icons.monetization_on,
                                'Prix: $price FCFA',
                              ),
                              _buildFeatureItem(
                                Icons.check_circle,
                                'Disponibilité: ${isInStock ? "En stock" : "Rupture de stock"}',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Bouton d'action en bas
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _addToCart(element);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.color.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Commander maintenant',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  // Méthode pour formater les prix
  String _formatPrice(dynamic price) {
    if (price == null) return 'N/A';

    // Convertir en nombre si c'est une chaîne
    int numericPrice;
    if (price is String) {
      numericPrice = int.tryParse(price) ?? 0;
    } else if (price is int) {
      numericPrice = price;
    } else if (price is double) {
      numericPrice = price.toInt();
    } else {
      return 'N/A';
    }

    // Formater avec séparateurs de milliers
    return numericPrice.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]} ',
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.color.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 16, color: AppTheme.color.textColor),
            ),
          ),
        ],
      ),
    );
  }
}
