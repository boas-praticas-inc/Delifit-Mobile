import '../entities/pedido.dart';

abstract class PedidoRepository {
  Future<List<Pedido>> listarMeusPedidos();

  Future<Pedido> criarPedido({
    required int enderecoEntregaId,
    required String formaPagamento,
    required List<Map<String, dynamic>> itens,
    String? observacoes,
    double valorFrete = 0,
  });
}
