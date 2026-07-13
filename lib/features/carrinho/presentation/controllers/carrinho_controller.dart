import 'package:flutter/foundation.dart';

import '../../../../app/core/errors/app_exception.dart';
import '../../../pedido/domain/usecases/criar_pedido_use_case.dart';
import '../../domain/entities/carrinho_item.dart';
import 'carrinho_state.dart';

class CarrinhoController extends ChangeNotifier {
  CarrinhoController({
    required CriarPedidoUseCase criarPedidoUseCase,
  }) : _criarPedidoUseCase = criarPedidoUseCase;

  final CriarPedidoUseCase _criarPedidoUseCase;

  CarrinhoState _state = const CarrinhoState();

  CarrinhoState get state => _state;

  void adicionarItem({
    required int itemCardapioId,
    required int restauranteId,
    required String nome,
    required String? descricao,
    required double precoUnitario,
  }) {
    if (_state.itens.isNotEmpty &&
        _state.itens.first.restauranteId != restauranteId) {
      _state = _state.copyWith(
        erro: 'O carrinho aceita itens de um restaurante por vez.',
        limparSucesso: true,
      );
      notifyListeners();
      return;
    }

    final itens = [..._state.itens];
    final index = itens.indexWhere((item) => item.itemCardapioId == itemCardapioId);

    if (index >= 0) {
      final atual = itens[index];
      itens[index] = atual.copyWith(quantidade: atual.quantidade + 1);
    } else {
      itens.add(
        CarrinhoItem(
          itemCardapioId: itemCardapioId,
          restauranteId: restauranteId,
          nome: nome,
          descricao: descricao,
          precoUnitario: precoUnitario,
          quantidade: 1,
        ),
      );
    }

    _state = _state.copyWith(
      itens: itens,
      sucesso: 'Item adicionado ao carrinho.',
      limparErro: true,
    );
    notifyListeners();
  }

  void incrementarQuantidade(int itemCardapioId) {
    _atualizarQuantidade(itemCardapioId, delta: 1);
  }

  void decrementarQuantidade(int itemCardapioId) {
    _atualizarQuantidade(itemCardapioId, delta: -1);
  }

  void removerItem(int itemCardapioId) {
    _state = _state.copyWith(
      itens: _state.itens.where((item) => item.itemCardapioId != itemCardapioId).toList(),
      limparErro: true,
      limparSucesso: true,
    );
    notifyListeners();
  }

  void limparMensagens() {
    _state = _state.copyWith(limparErro: true, limparSucesso: true);
    notifyListeners();
  }

  void limparCarrinho() {
    _state = const CarrinhoState();
    notifyListeners();
  }

  Future<bool> finalizarPedido({
    required int enderecoEntregaId,
    String formaPagamento = 'PIX',
  }) async {
    if (_state.itens.isEmpty) {
      _state = _state.copyWith(erro: 'Adicione itens ao carrinho primeiro.');
      notifyListeners();
      return false;
    }

    _state = _state.copyWith(processando: true, limparErro: true, limparSucesso: true);
    notifyListeners();

    try {
      await _criarPedidoUseCase(
        enderecoEntregaId: enderecoEntregaId,
        formaPagamento: formaPagamento,
        itens: _state.itens
            .map(
              (item) => {
                'item_cardapio_id': item.itemCardapioId,
                'quantidade': item.quantidade,
              },
            )
            .toList(),
      );
      _state = const CarrinhoState(
        sucesso: 'Pedido enviado com sucesso.',
      );
      notifyListeners();
      return true;
    } catch (error) {
      final mensagem = error is AppException
          ? error.message
          : 'Não foi possível finalizar o pedido.';
      _state = _state.copyWith(processando: false, erro: mensagem);
      notifyListeners();
      return false;
    }
  }

  void _atualizarQuantidade(int itemCardapioId, {required int delta}) {
    final itens = [..._state.itens];
    final index = itens.indexWhere((item) => item.itemCardapioId == itemCardapioId);
    if (index < 0) {
      return;
    }

    final atual = itens[index];
    final novaQuantidade = atual.quantidade + delta;
    if (novaQuantidade <= 0) {
      itens.removeAt(index);
    } else {
      itens[index] = atual.copyWith(quantidade: novaQuantidade);
    }

    _state = _state.copyWith(
      itens: itens,
      limparErro: true,
      limparSucesso: true,
    );
    notifyListeners();
  }
}
