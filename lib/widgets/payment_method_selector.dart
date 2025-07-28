import 'package:flutter/material.dart';
import 'package:callitris/config/cinetpay_config.dart';

/// Énumération des méthodes de paiement disponibles
enum PaymentMethod {
  monnaie,    // Utiliser la monnaie du portefeuille
  cinetpay,   // Paiement via CinetPay
}

/// Widget pour sélectionner la méthode de paiement
class PaymentMethodSelector extends StatefulWidget {
  final PaymentMethod selectedMethod;
  final Function(PaymentMethod) onMethodChanged;
  final double montantVerse;
  final double monnaieDisponible;
  final bool enabled;

  const PaymentMethodSelector({
    Key? key,
    required this.selectedMethod,
    required this.onMethodChanged,
    required this.montantVerse,
    required this.monnaieDisponible,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<PaymentMethodSelector> createState() => _PaymentMethodSelectorState();
}

class _PaymentMethodSelectorState extends State<PaymentMethodSelector> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Méthode de paiement',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0A0A0A),
          ),
        ),
        const SizedBox(height: 12),
        
        // Option Monnaie
        _buildPaymentOption(
          method: PaymentMethod.monnaie,
          title: 'Monnaie du portefeuille',
          subtitle: 'Solde disponible: ${widget.monnaieDisponible.toStringAsFixed(0)} FCFA',
          icon: Icons.account_balance_wallet,
          iconColor: const Color(0xFF2E7D32),
          enabled: widget.enabled && widget.monnaieDisponible >= widget.montantVerse,
        ),
        
        const SizedBox(height: 12),
        
        // Option CinetPay
        _buildPaymentOption(
          method: PaymentMethod.cinetpay,
          title: 'Paiement mobile',
          subtitle: 'Orange Money, MTN Money, Moov Money, Wave',
          icon: Icons.phone_android,
          iconColor: const Color(0xFF4CAF50),
          enabled: widget.enabled,
        ),
        
        // Message d'information pour CinetPay
        if (widget.selectedMethod == PaymentMethod.cinetpay) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF4CAF50).withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: const Color(0xFF4CAF50),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Vous serez redirigé vers la page de paiement sécurisée CinetPay',
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color(0xFF4CAF50),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        
        // Message d'erreur si pas assez de monnaie
        if (widget.selectedMethod == PaymentMethod.monnaie && 
            widget.monnaieDisponible < widget.montantVerse) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.red.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_outlined,
                  color: Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Solde insuffisant. Il vous manque ${(widget.montantVerse - widget.monnaieDisponible).toStringAsFixed(0)} FCFA',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPaymentOption({
    required PaymentMethod method,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool enabled,
  }) {
    final isSelected = widget.selectedMethod == method;
    
    return GestureDetector(
      onTap: enabled ? () => widget.onMethodChanged(method) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: enabled 
              ? (isSelected ? iconColor.withOpacity(0.1) : Colors.white)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: enabled
                ? (isSelected ? iconColor : Colors.grey.shade300)
                : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Radio button
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: enabled
                      ? (isSelected ? iconColor : Colors.grey.shade400)
                      : Colors.grey.shade400,
                  width: 2,
                ),
                color: isSelected ? iconColor : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
            
            const SizedBox(width: 12),
            
            // Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: enabled 
                    ? iconColor.withOpacity(0.1)
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: enabled ? iconColor : Colors.grey.shade400,
                size: 24,
              ),
            ),
            
            const SizedBox(width: 12),
            
            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: enabled ? const Color(0xFF0A0A0A) : Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: enabled ? Colors.grey.shade600 : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
            
            // Disabled indicator
            if (!enabled)
              Icon(
                Icons.lock_outline,
                color: Colors.grey.shade400,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

/// Widget pour afficher les méthodes de paiement CinetPay disponibles
class CinetPayMethodsInfo extends StatelessWidget {
  const CinetPayMethodsInfo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.payment,
                color: const Color(0xFF4CAF50),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Méthodes de paiement acceptées',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0A0A0A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Liste des méthodes
          ...CinetPayConfig.availablePaymentMethods.map((method) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: const Color(0xFF4CAF50),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getMethodDisplayName(method),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          const SizedBox(height: 8),
          
          // Note de sécurité
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.security,
                  color: Colors.blue,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Paiements sécurisés par CinetPay',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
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

  String _getMethodDisplayName(String method) {
    switch (method) {
      case 'MOBILE_MONEY':
        return 'Mobile Money (Orange, MTN, Moov)';
      case 'CREDIT_CARD':
        return 'Carte bancaire';
      case 'PAYPAL':
        return 'PayPal';
      case 'BANK_TRANSFER':
        return 'Virement bancaire';
      default:
        return method;
    }
  }
}
