import 'package:equatable/equatable.dart';

import 'item_pedido.dart';

class Pedido extends Equatable {
  const Pedido({
    required this.id,
    required this.clienteId,
    required this.restauranteId,
    required this.enderecoEntregaId,
    required this.status,
    required this.formaPagamento,
    required this.observacoes,
    required this.valorSubtotal,
    required this.valorFrete,
    required this.valorTotal,
    required this.criadoEm,
    required this.atualizadoEm,
    required this.itens,
  });

  final int id;
  final int clienteId;
  final int restauranteId;
  final int enderecoEntregaId;
  final String status;
  final String formaPagamento;
  final String? observacoes;
  final double valorSubtotal;
  final double valorFrete;
  final double valorTotal;
  final DateTime criadoEm;
  final DateTime atualizadoEm;
  final List<ItemPedido> itens;

  @override
  List<Object?> get props => [
        id,
        clienteId,
        restauranteId,
        enderecoEntregaId,
        status,
        formaPagamento,
        observacoes,
        valorSubtotal,
        valorFrete,
        valorTotal,
        criadoEm,
        atualizadoEm,
        itens,
      ];
}
