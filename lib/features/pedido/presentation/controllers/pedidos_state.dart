import '../../domain/entities/pedido.dart';

class PedidosState {
  const PedidosState({
    this.carregando = false,
    this.processando = false,
    this.pedidos = const <Pedido>[],
    this.erro,
    this.sucesso,
  });

  final bool carregando;
  final bool processando;
  final List<Pedido> pedidos;
  final String? erro;
  final String? sucesso;

  PedidosState copyWith({
    bool? carregando,
    bool? processando,
    List<Pedido>? pedidos,
    String? erro,
    String? sucesso,
    bool limparErro = false,
    bool limparSucesso = false,
  }) {
    return PedidosState(
      carregando: carregando ?? this.carregando,
      processando: processando ?? this.processando,
      pedidos: pedidos ?? this.pedidos,
      erro: limparErro ? null : (erro ?? this.erro),
      sucesso: limparSucesso ? null : (sucesso ?? this.sucesso),
    );
  }
}
