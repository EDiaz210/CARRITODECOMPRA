import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/cart_service.dart';
import '../models/carrito_item.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final VoidCallback? onVolverAlInicio;

  const CartScreen({super.key, this.onVolverAlInicio});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<CartTotales?> _totalesFuture;

  @override
  void initState() {
    super.initState();
    _totalesFuture = context.read<CartProvider>().calcularTotales();
  }

  void _actualizarTotales() {
    setState(() {
      _totalesFuture = context.read<CartProvider>().calcularTotales();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito de Compras'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          if (cartProvider.estaVacio) {
            return _buildCarritoVacio();
          }

          return Column(
            children: [
              // Mensaje de error si existe
              if (cartProvider.errorMessage != null)
                _buildMensajeError(context, cartProvider),

              // Mensaje de éxito si existe
              if (cartProvider.successMessage != null)
                _buildMensajeExito(context, cartProvider),

              // Lista de items
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: cartProvider.carrito.length,
                  itemBuilder: (context, index) {
                    final item = cartProvider.carrito[index];
                    return _buildCarritoItem(context, item, cartProvider);
                  },
                ),
              ),

              // Resumen y botones
              _buildResumenCarrito(context, cartProvider),
            ],
          );
        },
      ),
    );
  }

  /// Widget para carrito vacío
  Widget _buildCarritoVacio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Tu carrito está vacío',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega productos para continuar',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              if (widget.onVolverAlInicio != null) {
                widget.onVolverAlInicio!();
              } else {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.shopping_bag),
            label: const Text('Continuar comprando'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  /// Widget para mostrar mensaje de error
  Widget _buildMensajeError(BuildContext context, CartProvider cartProvider) {
    return Material(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red[700]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                cartProvider.errorMessage!,
                style: TextStyle(color: Colors.red[700]),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => cartProvider.limpiarError(),
              color: Colors.red[700],
            ),
          ],
        ),
      ),
    );
  }

  /// Widget para mostrar mensaje de éxito
  Widget _buildMensajeExito(BuildContext context, CartProvider cartProvider) {
    // Auto-limpiar después de 2 segundos
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        cartProvider.limpiarExito();
      }
    });

    return Material(
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.green[700]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                cartProvider.successMessage!,
                style: TextStyle(color: Colors.green[700]),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => cartProvider.limpiarExito(),
              color: Colors.green[700],
            ),
          ],
        ),
      ),
    );
  }

  /// Widget para un item del carrito
  Widget _buildCarritoItem(
    BuildContext context,
    CarritoItem item,
    CartProvider cartProvider,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Información del producto
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Imagen placeholder
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.image, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                // Detalles
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.producto.nombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.producto.descripcion,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${item.producto.precio.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Controles de cantidad
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Cantidad
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      // Botón menos
                      IconButton(
                        icon: const Icon(Icons.remove, size: 18),
                        onPressed: cartProvider.isLoading
                            ? null
                            : () async {
                                final nuevaCantidad = item.cantidad - 1;
                                if (nuevaCantidad < 1) {
                                  // Eliminar el producto
                                  await cartProvider.eliminarProducto(
                                    item.producto.id,
                                  );
                                } else {
                                  await cartProvider.actualizarCantidad(
                                    item.producto.id,
                                    nuevaCantidad,
                                  );
                                }
                                _actualizarTotales();
                              },
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      ),
                      // Cantidad
                      SizedBox(
                        width: 40,
                        child: Center(
                          child: Text(
                            '${item.cantidad}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      // Botón más
                      IconButton(
                        icon: const Icon(Icons.add, size: 18),
                        onPressed: cartProvider.isLoading
                            ? null
                            : () async {
                                await cartProvider.actualizarCantidad(
                                  item.producto.id,
                                  item.cantidad + 1,
                                );
                                _actualizarTotales();
                              },
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      ),
                    ],
                  ),
                ),
                // Subtotal y botón eliminar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Subtotal: \$${item.subtotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: cartProvider.isLoading
                          ? null
                          : () async {
                              await cartProvider.eliminarProducto(
                                item.producto.id,
                              );
                              _actualizarTotales();
                            },
                      child: Text(
                        'Eliminar',
                        style: TextStyle(
                          color: Colors.red[600],
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Widget para mostrar el resumen y los botones de acción
  Widget _buildResumenCarrito(
    BuildContext context,
    CartProvider cartProvider,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Resumen de precios
          FutureBuilder<CartTotales?>(
            future: _totalesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                );
              }

              if (!snapshot.hasData || snapshot.data == null) {
                return const SizedBox.shrink();
              }

              final totales = snapshot.data!;

              return Column(
                children: [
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
                    'Total',
                    totales.totalFinal,
                    isBold: true,
                    fontSize: 18,
                    color: Colors.blue,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          // Botones de acción
          Row(
            children: [
              // Botón vaciar carrito
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: cartProvider.isLoading
                      ? null
                      : () async {
                          final confirmar = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('¿Vaciar carrito?'),
                              content: const Text(
                                '¿Está seguro de que desea eliminar todos los productos?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, true),
                                  child: const Text('Vaciar'),
                                ),
                              ],
                            ),
                          );

                          if (confirmar == true) {
                            await cartProvider.vaciarCarrito();
                            _actualizarTotales();
                          }
                        },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Vaciar'),
                ),
              ),
              const SizedBox(width: 12),
              // Botón proceder a checkout
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: cartProvider.isLoading
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CheckoutScreen(),
                            ),
                          );
                        },
                  icon: const Icon(Icons.payments),
                  label: const Text('Comprar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Widget para un reglón del resumen de precios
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
