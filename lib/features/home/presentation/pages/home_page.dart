import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/core/di/providers.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../endereco/domain/entities/endereco.dart';
import '../../../item_cardapio/domain/entities/item_cardapio.dart';
import '../../../shared/presentation/widgets/cliente_nav_scaffold.dart';
import '../widgets/home_catalogo_content.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(homeRestaurantesControllerProvider).carregar());
    Future.microtask(() => ref.read(homeItensCardapioControllerProvider).carregar());
    Future.microtask(() => ref.read(perfilClienteControllerProvider).carregar());
    Future.microtask(() => ref.read(enderecosControllerProvider).carregar());
  }

  void _atualizarPesquisa(String value) {
    ref.read(homeRestaurantesControllerProvider).atualizarFiltro(value);
    ref.read(homeItensCardapioControllerProvider).atualizarFiltro(value);
  }

  void _selecionarRestaurante(int restauranteId) {
    context.go('/restaurantes/$restauranteId');
  }

  void _selecionarItem(int itemId) {
    final itens = ref.read(homeItensCardapioControllerProvider).state.itens;
    ItemCardapio? item;
    for (final element in itens) {
      if (element.id == itemId) {
        item = element;
        break;
      }
    }

    if (!mounted || item == null) {
      return;
    }

    final itemSelecionado = item;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itemSelecionado.nome,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(itemSelecionado.descricao ?? 'Item sem descrição adicional.'),
                const SizedBox(height: 12),
                if (itemSelecionado.variacaoPrincipal?.preco != null)
                  Text(
                    'Preço: R\$ ${itemSelecionado.variacaoPrincipal!.preco.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _adicionarAoCarrinho(itemSelecionado.id);
                    },
                    child: const Text('Adicionar ao carrinho'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _adicionarAoCarrinho(int itemCardapioId) {
    final itens = ref.read(homeItensCardapioControllerProvider).state.itens;
    ItemCardapio? itemSelecionado;
    for (final item in itens) {
      if (item.id == itemCardapioId) {
        itemSelecionado = item;
        break;
      }
    }

    final item = itemSelecionado;
    final preco = item?.variacaoPrincipal?.preco;

    if (item == null || preco == null) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível adicionar esse item ao carrinho.'),
        ),
      );
      return;
    }

    ref.read(carrinhoControllerProvider).adicionarItem(
          itemCardapioId: item.id,
          restauranteId: item.restauranteId,
          nome: item.nome,
          descricao: item.descricao,
          precoUnitario: preco,
        );

    if (!mounted) {
      return;
    }

    final carrinhoState = ref.read(carrinhoControllerProvider).state;
    final mensagem = carrinhoState.erro ?? carrinhoState.sucesso;
    if (mensagem != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagem)),
      );
    }
  }

  void _abrirCarrinho() {
    context.go(AppRoutes.carrinho);
  }

  Future<void> _pedirAgora(int itemCardapioId) async {
    _adicionarAoCarrinho(itemCardapioId);
    final carrinhoState = ref.read(carrinhoControllerProvider).state;
    if (carrinhoState.erro == null && mounted) {
      _abrirCarrinho();
    }
  }

  @override
  Widget build(BuildContext context) {
    final restaurantesState = ref.watch(homeRestaurantesControllerProvider).state;
    final itensState = ref.watch(homeItensCardapioControllerProvider).state;
    final enderecosState = ref.watch(enderecosControllerProvider).state;
    final carrinhoState = ref.watch(carrinhoControllerProvider).state;
    final enderecoPrincipal = _obterEnderecoPrincipal(enderecosState.enderecos);

    return ClienteNavScaffold(
      indiceAtual: 0,
      body: HomeCatalogoContent(
        tituloEntrega: _tituloEntrega(enderecoPrincipal),
        subtituloEntrega: _subtituloEntrega(enderecoPrincipal),
        restaurantesState: restaurantesState,
        itensState: itensState,
        onPesquisar: _atualizarPesquisa,
        quantidadeItensCarrinho: carrinhoState.quantidadeTotal,
        onAbrirCarrinho: _abrirCarrinho,
        onPedirAgora: _pedirAgora,
        onSelecionarRestaurante: _selecionarRestaurante,
        onSelecionarItem: _selecionarItem,
      ),
    );
  }
}

Endereco? _obterEnderecoPrincipal(List<Endereco> enderecos) {
  for (final endereco in enderecos) {
    final label = endereco.label?.trim().toLowerCase();
    if (label == 'principal' || label == 'padrao' || label == 'padrao') {
      return endereco;
    }
  }

  if (enderecos.isEmpty) {
    return null;
  }

  return enderecos.first;
}

String _tituloEntrega(Endereco? endereco) {
  if (endereco == null) {
    return 'Cadastre seu endereço';
  }

  return '${endereco.logradouro}, ${endereco.numero}';
}

String _subtituloEntrega(Endereco? endereco) {
  if (endereco == null) {
    return 'Adicione um endereço para agilizar seu primeiro pedido.';
  }

  return '${endereco.bairro} • ${endereco.cidade}/${endereco.estado}';
}
