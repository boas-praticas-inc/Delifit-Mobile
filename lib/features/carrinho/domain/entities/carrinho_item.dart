import 'package:equatable/equatable.dart';

class CarrinhoItem extends Equatable {
  const CarrinhoItem({
    required this.itemCardapioId,
    required this.restauranteId,
    required this.nome,
    required this.descricao,
    required this.precoUnitario,
    required this.quantidade,
  });

  final int itemCardapioId;
  final int restauranteId;
  final String nome;
  final String? descricao;
  final double precoUnitario;
  final int quantidade;

  double get subtotal => precoUnitario * quantidade;

  CarrinhoItem copyWith({
    int? quantidade,
  }) {
    return CarrinhoItem(
      itemCardapioId: itemCardapioId,
      restauranteId: restauranteId,
      nome: nome,
      descricao: descricao,
      precoUnitario: precoUnitario,
      quantidade: quantidade ?? this.quantidade,
    );
  }

  @override
  List<Object?> get props => [
        itemCardapioId,
        restauranteId,
        nome,
        descricao,
        precoUnitario,
        quantidade,
      ];
}
