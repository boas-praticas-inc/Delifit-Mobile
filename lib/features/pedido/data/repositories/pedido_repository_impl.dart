import '../../../../app/core/errors/app_exception.dart';
import '../../../auth/data/datasources/auth_local_data_source.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/repositories/pedido_repository.dart';
import '../datasources/pedido_remote_data_source.dart';

class PedidoRepositoryImpl implements PedidoRepository {
  const PedidoRepositoryImpl({
    required this.authLocalDataSource,
    required this.remoteDataSource,
  });

  final AuthLocalDataSource authLocalDataSource;
  final PedidoRemoteDataSource remoteDataSource;

  Future<String> _token() async {
    final token = await authLocalDataSource.obterToken();
    if (token == null || token.isEmpty) {
      throw const AppException('Sessão inválida. Faça login novamente.');
    }
    return token;
  }

  @override
  Future<List<Pedido>> listarMeusPedidos() async {
    return remoteDataSource.listarMeusPedidos(await _token());
  }

  @override
  Future<Pedido> criarPedido({
    required int enderecoEntregaId,
    required String formaPagamento,
    required List<Map<String, dynamic>> itens,
    String? observacoes,
    double valorFrete = 0,
  }) async {
    return remoteDataSource.criarPedido(
      token: await _token(),
      enderecoEntregaId: enderecoEntregaId,
      formaPagamento: formaPagamento,
      itens: itens,
      observacoes: observacoes,
      valorFrete: valorFrete,
    );
  }
}
