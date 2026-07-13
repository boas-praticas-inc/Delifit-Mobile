import '../../domain/entities/carrinho_item.dart';

class CarrinhoState {
  const CarrinhoState({
    this.itens = const <CarrinhoItem>[],
    this.processando = false,
    this.erro,
    this.sucesso,
  });

  final List<CarrinhoItem> itens;
  final bool processando;
  final String? erro;
  final String? sucesso;

  int get quantidadeTotal =>
      itens.fold(0, (total, item) => total + item.quantidade);

  double get subtotal =>
      itens.fold(0, (total, item) => total + item.subtotal);

  bool get vazio => itens.isEmpty;

  CarrinhoState copyWith({
    List<CarrinhoItem>? itens,
    bool? processando,
    String? erro,
    String? sucesso,
    bool limparErro = false,
    bool limparSucesso = false,
  }) {
    return CarrinhoState(
      itens: itens ?? this.itens,
      processando: processando ?? this.processando,
      erro: limparErro ? null : (erro ?? this.erro),
      sucesso: limparSucesso ? null : (sucesso ?? this.sucesso),
    );
  }
}
