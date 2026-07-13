import '../entities/pedido.dart';
import '../repositories/pedido_repository.dart';

class ListarMeusPedidosUseCase {
  const ListarMeusPedidosUseCase(this._repository);

  final PedidoRepository _repository;

  Future<List<Pedido>> call() => _repository.listarMeusPedidos();
}
