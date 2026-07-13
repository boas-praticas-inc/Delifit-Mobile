import 'package:equatable/equatable.dart';

class ItemPedido extends Equatable {
  const ItemPedido({
    required this.id,
    required this.pedidoId,
    required this.itemCardapioId,
    required this.nomeItemSnapshot,
    required this.descricaoItemSnapshot,
    required this.precoUnitarioSnapshot,
    required this.quantidade,
    required this.observacaoItem,
    required this.valorTotalItem,
  });

  final int id;
  final int? pedidoId;
  final int? itemCardapioId;
  final String nomeItemSnapshot;
  final String? descricaoItemSnapshot;
  final double precoUnitarioSnapshot;
  final int quantidade;
  final String? observacaoItem;
  final double valorTotalItem;

  @override
  List<Object?> get props => [
        id,
        pedidoId,
        itemCardapioId,
        nomeItemSnapshot,
        descricaoItemSnapshot,
        precoUnitarioSnapshot,
        quantidade,
        observacaoItem,
        valorTotalItem,
      ];
}
