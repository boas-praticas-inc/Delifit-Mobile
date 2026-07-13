import '../entities/pedido.dart';
import '../repositories/pedido_repository.dart';

class CriarPedidoUseCase {
  const CriarPedidoUseCase(this._repository);

  final PedidoRepository _repository;

  Future<Pedido> call({
    required int enderecoEntregaId,
    required String formaPagamento,
    required List<Map<String, dynamic>> itens,
    String? observacoes,
    double valorFrete = 0,
  }) {
    return _repository.criarPedido(
      enderecoEntregaId: enderecoEntregaId,
      formaPagamento: formaPagamento,
      itens: itens,
      observacoes: observacoes,
      valorFrete: valorFrete,
    );
  }
}
