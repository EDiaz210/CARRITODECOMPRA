import 'package:flutter/material.dart';
import '../models/carrito_item.dart';
import '../models/producto.dart';
import '../services/cart_service.dart';

// ============================================================================
// GESTOR DE ESTADO DEL CARRITO - PROVIDER
// ============================================================================
class CartProvider extends ChangeNotifier {
  // DEPENDENCIAS
  final CartService _cartService = CartService();

  // ESTADO PRIVADO
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  // GETTERS - ACCESO AL ESTADO
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<CarritoItem> get carrito => _cartService.carrito;
  int get cantidadTotal => _cartService.obtenerCantidadTotal();
  double get subtotal => _cartService.obtenerSubtotal();
  bool get estaVacio => _cartService.estaVacio();

  // ========================================================================
  // MÉTODOS DE LIMPIEZA DE MENSAJES
  // ========================================================================
  void limpiarError() {
    _errorMessage = null;
    notifyListeners();
  }

  void limpiarExito() {
    _successMessage = null;
    notifyListeners();
  }

  // ========================================================================
  // OPERACIÓN 1: AGREGAR PRODUCTO AL CARRITO
  // ========================================================================
  Future<bool> agregarProducto(
    Producto producto, {
    int cantidad = 1,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final resultado = await _cartService.agregarProducto(
        producto,
        cantidad: cantidad,
      );

      if (resultado.exito) {
        _successMessage = '${producto.nombre} agregado al carrito';
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = resultado.error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error inesperado: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ========================================================================
  // OPERACIÓN 2: ELIMINAR PRODUCTO DEL CARRITO
  // ========================================================================
  Future<bool> eliminarProducto(String productoId) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final resultado = await _cartService.eliminarProducto(productoId);

      if (resultado.exito) {
        _successMessage = 'Producto eliminado del carrito';
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = resultado.error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error al eliminar: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ========================================================================
  // OPERACIÓN 3: ACTUALIZAR CANTIDAD DE UN PRODUCTO
  // ========================================================================
  Future<bool> actualizarCantidad(String productoId, int nuevaCantidad) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final resultado = await _cartService.actualizarCantidad(
        productoId,
        nuevaCantidad,
      );

      if (resultado.exito) {
        _successMessage = 'Cantidad actualizada';
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = resultado.error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error al actualizar: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ========================================================================
  // OPERACIÓN 4: VACIAR CARRITO COMPLETO
  // ========================================================================
  Future<bool> vaciarCarrito() async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final resultado = await _cartService.vaciarCarrito();

      if (resultado.exito) {
        _successMessage = 'Carrito vaciado';
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = resultado.error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error al vaciar carrito: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ========================================================================
  // OPERACIÓN 5: CALCULAR TOTALES DEL CARRITO
  // ========================================================================
  Future<CartTotales?> calcularTotales() async {
    try {
      final resultado = await _cartService.calcularTotales();

      if (resultado.exito) {
        return resultado.datos;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // ========================================================================
  // MÉTODO AUXILIAR - OBTENER ITEM ESPECÍFICO
  // ========================================================================
  CarritoItem? obtenerItem(String productoId) {
    return _cartService.obtenerItem(productoId);
  }
}
