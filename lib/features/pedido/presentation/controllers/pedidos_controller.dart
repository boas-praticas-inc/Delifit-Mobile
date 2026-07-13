import 'package:flutter/foundation.dart';

import '../../../../app/core/errors/app_exception.dart';
import '../../domain/usecases/criar_pedido_use_case.dart';
import '../../domain/usecases/listar_meus_pedidos_use_case.dart';
import 'pedidos_state.dart';

class PedidosController extends ChangeNotifier {
  PedidosController({
    required ListarMeusPedidosUseCase listarMeusPedidosUseCase,
    required CriarPedidoUseCase criarPedidoUseCase,
  })  : _listarMeusPedidosUseCase = listarMeusPedidosUseCase,
        _criarPedidoUseCase = criarPedidoUseCase;

  final ListarMeusPedidosUseCase _listarMeusPedidosUseCase;
  final CriarPedidoUseCase _criarPedidoUseCase;

  PedidosState _state = const PedidosState();

  PedidosState get state => _state;

  Future<void> carregar() async {
    _state = _state.copyWith(carregando: true, limparErro: true, limparSucesso: true);
    notifyListeners();

    try {
      final pedidos = await _listarMeusPedidosUseCase();
      _state = _state.copyWith(carregando: false, pedidos: pedidos);
    } catch (error) {
      final mensagem = error is AppException
          ? error.message
          : 'Não foi possível carregar seus pedidos.';
      _state = _state.copyWith(carregando: false, erro: mensagem);
    }
    notifyListeners();
  }

  Future<void> criarPedidoSimples({
    required int enderecoEntregaId,
    required int itemCardapioId,
    String formaPagamento = 'PIX',
  }) async {
    _state = _state.copyWith(processando: true, limparErro: true, limparSucesso: true);
    notifyListeners();

    try {
      await _criarPedidoUseCase(
        enderecoEntregaId: enderecoEntregaId,
        formaPagamento: formaPagamento,
        itens: [
          {
            'item_cardapio_id': itemCardapioId,
            'quantidade': 1,
          },
        ],
      );
      final pedidos = await _listarMeusPedidosUseCase();
      _state = _state.copyWith(
        processando: false,
        pedidos: pedidos,
        sucesso: 'Pedido criado com sucesso.',
      );
    } catch (error) {
      final mensagem = error is AppException
          ? error.message
          : 'Não foi possível criar o pedido.';
      _state = _state.copyWith(processando: false, erro: mensagem);
    }
    notifyListeners();
  }
}
