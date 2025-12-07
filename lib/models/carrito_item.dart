import 'producto.dart';

class CarritoItem {
  final Producto producto;
  final int cantidad;

  CarritoItem({
    required this.producto,
    required this.cantidad,
  });

  /// Calcula el subtotal del item (precio × cantidad)
  double get subtotal => producto.precio * cantidad;

  /// Crea una copia del CarritoItem con los parámetros modificados
  CarritoItem copyWith({
    Producto? producto,
    int? cantidad,
  }) {
    return CarritoItem(
      producto: producto ?? this.producto,
      cantidad: cantidad ?? this.cantidad,
    );
  }

  @override
  String toString() => 'CarritoItem(${producto.nombre}, cantidad: $cantidad)';
}
