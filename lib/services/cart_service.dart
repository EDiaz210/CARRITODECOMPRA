import 'dart:async';
import 'dart:math';
import '../models/carrito_item.dart';
import '../models/producto.dart';

// ============================================================================
// EXCEPCIÓN PERSONALIZADA PARA EL CARRITO
// ============================================================================
/// Excepción personalizada para errores del carrito
class CartException implements Exception {
  final String mensaje;

  CartException(this.mensaje);

  @override
  String toString() => mensaje;
}

// ============================================================================
// RESULTADO GENÉRICO DE OPERACIONES
// ============================================================================
/// Resultado de una operación del carrito
class CartOperationResult<T> {
  final bool exito;
  final T? datos;
  final String? error;

  CartOperationResult({
    required this.exito,
    this.datos,
    this.error,
  });

  factory CartOperationResult.success(T datos) {
    return CartOperationResult(exito: true, datos: datos);
  }

  factory CartOperationResult.error(String error) {
    return CartOperationResult(exito: false, error: error);
  }
}


// ============================================================================
// SERVICIO MOCK DE CARRITO - GESTIONA TODAS LAS OPERACIONES
// ============================================================================
/// Servicio mock de carrito de compras
class CartService {
  // CONFIGURACIÓN GLOBAL
  static const int stockMaximo = 10;
  static const double probabilidadError = 0.20;
  static const List<String> mensajesError = [
    'Stock insuficiente',
    'Error de conexión',
    'Producto no disponible',
    'Sesión expirada',
  ];

  // LISTA PRIVADA DEL CARRITO
  final List<CarritoItem> _carrito = [];

  // GETTER - ACCESO DE SOLO LECTURA
  List<CarritoItem> get carrito => List.unmodifiable(_carrito);

  // ========================================================================
  // MÉTODOS PRIVADOS - SIMULAR RED Y ERRORES
  // ========================================================================
  Future<void> _simularDelayRed() async {
    final delayMs = Random().nextInt(1000) + 1000;
    await Future.delayed(Duration(milliseconds: delayMs));
  }

  bool _debeGenerarError() {
    return Random().nextDouble() < probabilidadError;
  }

  String _obtenerMensajeError() {
    return mensajesError[Random().nextInt(mensajesError.length)];
  }

  // ========================================================================
  // OPERACIÓN 1: AGREGAR PRODUCTO AL CARRITO
  // ========================================================================
  Future<CartOperationResult<CarritoItem>> agregarProducto(
    Producto producto, {
    int cantidad = 1,
  }) async {
    try {
      await _simularDelayRed();

      if (_debeGenerarError()) {
        return CartOperationResult.error(_obtenerMensajeError());
      }

      if (cantidad < 1) {
        return CartOperationResult.error('La cantidad debe ser mayor a 0');
      }

      if (cantidad > stockMaximo) {
        return CartOperationResult.error(
          'Stock insuficiente. Máximo disponible: $stockMaximo',
        );
      }

      final indice = _carrito.indexWhere(
        (item) => item.producto.id == producto.id,
      );

      late CarritoItem item;

      if (indice != -1) {
        final itemExistente = _carrito[indice];
        final nuevaCantidad = itemExistente.cantidad + cantidad;

        if (nuevaCantidad > stockMaximo) {
          return CartOperationResult.error(
            'Stock insuficiente. Máximo disponible en carrito: $stockMaximo',
          );
        }

        item = itemExistente.copyWith(cantidad: nuevaCantidad);
        _carrito[indice] = item;
      } else {
        item = CarritoItem(producto: producto, cantidad: cantidad);
        _carrito.add(item);
      }

      return CartOperationResult.success(item);
    } catch (e) {
      return CartOperationResult.error('Error inesperado: $e');
    }
  }


  // ========================================================================
  // OPERACIÓN 2: ELIMINAR PRODUCTO DEL CARRITO
  // ========================================================================
  Future<CartOperationResult<bool>> eliminarProducto(String productoId) async {
    try {
      await _simularDelayRed();

      if (_debeGenerarError()) {
        return CartOperationResult.error(_obtenerMensajeError());
      }

      final indiceInicial = _carrito.length;
      _carrito.removeWhere((item) => item.producto.id == productoId);
      final eliminado = _carrito.length < indiceInicial;

      if (!eliminado) {
        return CartOperationResult.error('Producto no encontrado en el carrito');
      }

      return CartOperationResult.success(true);
    } catch (e) {
      return CartOperationResult.error('Error al eliminar producto: $e');
    }
  }


  // ========================================================================
  // OPERACIÓN 3: ACTUALIZAR CANTIDAD DE UN PRODUCTO
  // ========================================================================
  Future<CartOperationResult<CarritoItem>> actualizarCantidad(
    String productoId,
    int nuevaCantidad,
  ) async {
    try {
      await _simularDelayRed();

      if (_debeGenerarError()) {
        return CartOperationResult.error(_obtenerMensajeError());
      }

      if (nuevaCantidad < 1) {
        return CartOperationResult.error('La cantidad debe ser al menos 1');
      }

      if (nuevaCantidad > stockMaximo) {
        return CartOperationResult.error(
          'Stock insuficiente. Máximo disponible: $stockMaximo',
        );
      }

      final indice = _carrito.indexWhere(
        (item) => item.producto.id == productoId,
      );

      if (indice == -1) {
        return CartOperationResult.error('Producto no encontrado en el carrito');
      }

      final item = _carrito[indice].copyWith(cantidad: nuevaCantidad);
      _carrito[indice] = item;

      return CartOperationResult.success(item);
    } catch (e) {
      return CartOperationResult.error('Error al actualizar cantidad: $e');
    }
  }


  // ========================================================================
  // OPERACIÓN 4: OBTENER ITEMS DEL CARRITO
  // ========================================================================
  Future<CartOperationResult<List<CarritoItem>>> obtenerItems() async {
    try {
      await Future.delayed(Duration(milliseconds: Random().nextInt(300) + 200));

      if (_debeGenerarError()) {
        return CartOperationResult.error(_obtenerMensajeError());
      }

      return CartOperationResult.success(List.unmodifiable(_carrito));
    } catch (e) {
      return CartOperationResult.error('Error al obtener items: $e');
    }
  }


  // ========================================================================
  // OPERACIÓN 5: VACIAR CARRITO COMPLETO
  // ========================================================================
  Future<CartOperationResult<bool>> vaciarCarrito() async {
    try {
      await _simularDelayRed();

      if (_debeGenerarError()) {
        return CartOperationResult.error(_obtenerMensajeError());
      }

      _carrito.clear();
      return CartOperationResult.success(true);
    } catch (e) {
      return CartOperationResult.error('Error al vaciar carrito: $e');
    }
  }


  // ========================================================================
  // OPERACIÓN 6: CALCULAR TOTALES CON DESCUENTOS E IMPUESTOS
  // ========================================================================
  Future<CartOperationResult<CartTotales>> calcularTotales() async {
    try {
      await _simularDelayRed();

      if (_debeGenerarError()) {
        return CartOperationResult.error(_obtenerMensajeError());
      }

      final subtotal = _carrito.fold<double>(
        0,
        (suma, item) => suma + item.subtotal,
      );

      final descuento = subtotal > 100 ? subtotal * 0.10 : 0.0;
      final impuestos = subtotal * 0.12;
      final totalFinal = subtotal - descuento + impuestos;

      final totales = CartTotales(
        subtotal: subtotal,
        descuento: descuento,
        impuestos: impuestos,
        totalFinal: totalFinal,
        cantidadItems: _carrito.fold<int>(0, (suma, item) => suma + item.cantidad),
      );

      return CartOperationResult.success(totales);
    } catch (e) {
      return CartOperationResult.error('Error al calcular totales: $e');
    }
  }

  // ========================================================================
  // MÉTODOS AUXILIARES - FUNCIONES RÁPIDAS (SIN DELAY)
  // ========================================================================
  int obtenerCantidadTotal() {
    return _carrito.fold<int>(0, (suma, item) => suma + item.cantidad);
  }

  double obtenerSubtotal() {
    return _carrito.fold<double>(0, (suma, item) => suma + item.subtotal);
  }

  bool estaVacio() => _carrito.isEmpty;

  CarritoItem? obtenerItem(String productoId) {
    try {
      return _carrito.firstWhere((item) => item.producto.id == productoId);
    } catch (e) {
      return null;
    }
  }
}

/// Modelo para los totales del carrito
class CartTotales {
  final double subtotal;
  final double descuento;
  final double impuestos;
  final double totalFinal;
  final int cantidadItems;

  CartTotales({
    required this.subtotal,
    required this.descuento,
    required this.impuestos,
    required this.totalFinal,
    required this.cantidadItems,
  });

  @override
  String toString() {
    return 'CartTotales(subtotal: \$$subtotal, descuento: \$$descuento, impuestos: \$$impuestos, total: \$$totalFinal)';
  }
}
