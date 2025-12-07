import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/cart_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _procesandoPago = false;

  void _procesarPago(CartProvider cartProvider) async {
    setState(() => _procesandoPago = true);

    // Simular proceso de pago (2-3 segundos)
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Mostrar resultado
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('¡Pago completado!'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 16),
            Text(
              'Tu pedido ha sido procesado correctamente.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 12),
            Text(
              'Número de orden: ORD-2024-001234',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Recibirás una confirmación por correo electrónico.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              // Vaciar carrito primero
              await cartProvider.vaciarCarrito();
              
              // Navegar al home y limpiar la pila de navegación
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (Route<dynamic> route) => false,
                );
              }
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );

    setState(() => _procesandoPago = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          return FutureBuilder<CartTotales?>(
            future: cartProvider.calcularTotales(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data == null) {
                return Center(
                  child: Text(
                    cartProvider.errorMessage ?? 'Error al cargar',
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }

              final totales = snapshot.data!;

              return SingleChildScrollView(
                child: Column(
                  children: [
                    // Resumen de compra
                    _buildResumenCompra(totales),

                    const SizedBox(height: 24),

                    // Información de envío
                    _buildSeccionEnvio(),

                    const SizedBox(height: 24),

                    // Información de pago
                    _buildSeccionPago(),

                    const SizedBox(height: 32),

                    // Botones de acción
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: _procesandoPago
                                  ? null
                                  : () => _procesarPago(cartProvider),
                              icon: _procesandoPago
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                  : const Icon(Icons.payment),
                              label: Text(
                                _procesandoPago
                                    ? 'Procesando...'
                                    : 'Confirmar pago',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton(
                              onPressed: _procesandoPago
                                  ? null
                                  : () => Navigator.pop(context),
                              child: const Text('Volver al carrito'),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Widget para mostrar el resumen de compra
  Widget _buildResumenCompra(CartTotales totales) {
    return Container(
      color: Colors.blue[50],
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resumen de Compra',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildReglonResumen('Subtotal', totales.subtotal),
          if (totales.descuento > 0) ...[
            const SizedBox(height: 8),
            _buildReglonResumen(
              'Descuento (10%)',
              -totales.descuento,
              color: Colors.green,
            ),
          ],
          const SizedBox(height: 8),
          _buildReglonResumen('Impuestos (12%)', totales.impuestos),
          const Divider(height: 16),
          _buildReglonResumen(
            'Total a pagar',
            totales.totalFinal,
            isBold: true,
            fontSize: 18,
            color: Colors.blue,
          ),
          const SizedBox(height: 8),
          Text(
            'Cantidad de items: ${totales.cantidadItems}',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Widget para la sección de envío
  Widget _buildSeccionEnvio() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Información de Envío',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildCampoTexto('Nombre completo', 'Juan Pérez'),
          const SizedBox(height: 12),
          _buildCampoTexto('Dirección', '123 Calle Principal, Apt 4B'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildCampoTexto('Ciudad', 'La Paz'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCampoTexto('Código postal', '3000'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Widget para la sección de pago
  Widget _buildSeccionPago() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Método de Pago',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blue),
              borderRadius: BorderRadius.circular(8),
              color: Colors.blue[50],
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.credit_card, color: Colors.blue[700]),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tarjeta de Crédito (Demo)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '**** **** **** 1234',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.amber[700]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Esta es una demostración. Los datos no son reales.',
                    style: TextStyle(
                      color: Colors.amber[700],
                      fontSize: 12,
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

  /// Widget para un campo de texto
  Widget _buildCampoTexto(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          enabled: false,
          controller: TextEditingController(text: value),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  /// Widget para un reglón del resumen
  Widget _buildReglonResumen(
    String label,
    double valor, {
    Color color = Colors.black,
    bool isBold = false,
    double fontSize = 14,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: fontSize,
          ),
        ),
        Text(
          '\$${valor.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: fontSize,
            color: color,
          ),
        ),
      ],
    );
  }
}
