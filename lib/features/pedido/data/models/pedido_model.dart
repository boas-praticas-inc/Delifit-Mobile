import '../../domain/entities/pedido.dart';
import 'item_pedido_model.dart';

class PedidoModel extends Pedido {
  const PedidoModel({
    required super.id,
    required super.clienteId,
    required super.restauranteId,
    required super.enderecoEntregaId,
    required super.status,
    required super.formaPagamento,
    required super.observacoes,
    required super.valorSubtotal,
    required super.valorFrete,
    required super.valorTotal,
    required super.criadoEm,
    required super.atualizadoEm,
    required super.itens,
  });

  factory PedidoModel.fromJson(Map<String, dynamic> json) {
    final itensJson = (json['itens'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(ItemPedidoModel.fromJson)
        .toList();

    return PedidoModel(
      id: json['id'] as int,
      clienteId: json['cliente_id'] as int,
      restauranteId: json['restaurante_id'] as int,
      enderecoEntregaId: json['endereco_entrega_id'] as int,
      status: json['status'] as String? ?? '',
      formaPagamento: json['forma_pagamento'] as String? ?? '',
      observacoes: json['observacoes'] as String?,
      valorSubtotal: (json['valor_subtotal'] as num?)?.toDouble() ?? 0,
      valorFrete: (json['valor_frete'] as num?)?.toDouble() ?? 0,
      valorTotal: (json['valor_total'] as num?)?.toDouble() ?? 0,
      criadoEm:
          DateTime.tryParse(json['criado_em'] as String? ?? '') ?? DateTime.now(),
      atualizadoEm:
          DateTime.tryParse(json['atualizado_em'] as String? ?? '') ?? DateTime.now(),
      itens: itensJson,
    );
  }
}
