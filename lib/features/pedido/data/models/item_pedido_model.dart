import '../../domain/entities/item_pedido.dart';

class ItemPedidoModel extends ItemPedido {
  const ItemPedidoModel({
    required super.id,
    required super.pedidoId,
    required super.itemCardapioId,
    required super.nomeItemSnapshot,
    required super.descricaoItemSnapshot,
    required super.precoUnitarioSnapshot,
    required super.quantidade,
    required super.observacaoItem,
    required super.valorTotalItem,
  });

  factory ItemPedidoModel.fromJson(Map<String, dynamic> json) {
    return ItemPedidoModel(
      id: json['id'] as int,
      pedidoId: json['pedido_id'] as int?,
      itemCardapioId: json['item_cardapio_id'] as int?,
      nomeItemSnapshot: json['nome_item_snapshot'] as String? ?? '',
      descricaoItemSnapshot: json['descricao_item_snapshot'] as String?,
      precoUnitarioSnapshot:
          (json['preco_unitario_snapshot'] as num?)?.toDouble() ?? 0,
      quantidade: json['quantidade'] as int? ?? 0,
      observacaoItem: json['observacao_item'] as String?,
      valorTotalItem: (json['valor_total_item'] as num?)?.toDouble() ?? 0,
    );
  }
}
