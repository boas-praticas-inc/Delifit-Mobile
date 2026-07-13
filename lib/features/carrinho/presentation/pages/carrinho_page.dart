import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/core/di/providers.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../endereco/domain/entities/endereco.dart';

class CarrinhoPage extends ConsumerWidget {
  const CarrinhoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carrinhoState = ref.watch(carrinhoControllerProvider).state;
    final enderecosState = ref.watch(enderecosControllerProvider).state;
    final enderecoPrincipal = _obterEnderecoPrincipal(enderecosState.enderecos);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
              return;
            }
            context.go(AppRoutes.home);
          },
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Voltar',
        ),
        title: const Text('Carrinho'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          const _CarrinhoHero(),
          const SizedBox(height: 18),
          if (carrinhoState.sucesso != null)
            _MensagemCard(
              backgroundColor: const Color(0xFFE2F2E5),
              textColor: const Color(0xFF1F6B45),
              mensagem: carrinhoState.sucesso!,
            ),
          if (carrinhoState.erro != null)
            _MensagemCard(
              backgroundColor: const Color(0xFFFFE8E8),
              textColor: const Color(0xFF9F2D2D),
              mensagem: carrinhoState.erro!,
            ),
          if (carrinhoState.vazio)
            const _EstadoVazioCarrinho()
          else ...[
            ...carrinhoState.itens.map(
              (item) => _CarrinhoItemCard(
                nome: item.nome,
                descricao: item.descricao,
                quantidade: item.quantidade,
                precoUnitario: item.precoUnitario,
                subtotal: item.subtotal,
                onIncrementar: () => ref
                    .read(carrinhoControllerProvider)
                    .incrementarQuantidade(item.itemCardapioId),
                onDecrementar: () => ref
                    .read(carrinhoControllerProvider)
                    .decrementarQuantidade(item.itemCardapioId),
                onRemover: () => ref
                    .read(carrinhoControllerProvider)
                    .removerItem(item.itemCardapioId),
              ),
            ),
            const SizedBox(height: 8),
            _ResumoEntregaCard(
              enderecoPrincipal: enderecoPrincipal,
              total: carrinhoState.subtotal,
              processando: carrinhoState.processando,
              onAdicionarEndereco: () => context.go(AppRoutes.enderecos),
              onFinalizar: carrinhoState.processando || enderecoPrincipal?.id == null
                  ? null
                  : () async {
                      final router = GoRouter.of(context);
                      final enderecoEntrega = enderecoPrincipal;
                      if (enderecoEntrega == null) {
                        return;
                      }
                      final sucesso = await ref
                          .read(carrinhoControllerProvider)
                          .finalizarPedido(
                            enderecoEntregaId: enderecoEntrega.id,
                          );
                      if (!context.mounted) {
                        return;
                      }
                      if (sucesso) {
                        await ref.read(pedidosControllerProvider).carregar();
                        router.go(AppRoutes.pedidos);
                      }
                    },
            ),
          ],
        ],
      ),
    );
  }
}

class _CarrinhoHero extends StatelessWidget {
  const _CarrinhoHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF183D2B), Color(0xFF2F8A58)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Seu pedido',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFD8ECD9),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'Revise os itens antes de finalizar',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontSize: 28,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ajuste quantidades, confirme o endereço e conclua tudo em poucos toques.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFE7F4E8),
                ),
          ),
        ],
      ),
    );
  }
}

class _MensagemCard extends StatelessWidget {
  const _MensagemCard({
    required this.backgroundColor,
    required this.textColor,
    required this.mensagem,
  });

  final Color backgroundColor;
  final Color textColor;
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        mensagem,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EstadoVazioCarrinho extends StatelessWidget {
  const _EstadoVazioCarrinho();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shopping_bag_outlined, size: 34, color: Color(0xFF1F6B45)),
          const SizedBox(height: 14),
          Text(
            'Seu carrinho está vazio',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Adicione itens do catálogo para começar um novo pedido.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF687367),
                ),
          ),
        ],
      ),
    );
  }
}

class _CarrinhoItemCard extends StatelessWidget {
  const _CarrinhoItemCard({
    required this.nome,
    required this.descricao,
    required this.quantidade,
    required this.precoUnitario,
    required this.subtotal,
    required this.onIncrementar,
    required this.onDecrementar,
    required this.onRemover,
  });

  final String nome;
  final String? descricao;
  final int quantidade;
  final double precoUnitario;
  final double subtotal;
  final VoidCallback onIncrementar;
  final VoidCallback onDecrementar;
  final VoidCallback onRemover;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nome,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: const Color(0xFF172018),
                          ),
                    ),
                    if (descricao != null && descricao!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        descricao!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF687367),
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              TextButton(
                onPressed: onRemover,
                child: const Text('Remover'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _QuantidadeButton(
                icon: Icons.remove,
                onPressed: onDecrementar,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  '$quantidade',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _QuantidadeButton(
                icon: Icons.add,
                onPressed: onIncrementar,
              ),
              const Spacer(),
              Text(
                NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$')
                    .format(precoUnitario),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF1F6B45),
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Subtotal: ${NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(subtotal)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF546154),
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _QuantidadeButton extends StatelessWidget {
  const _QuantidadeButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5EF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF1F6B45)),
      ),
    );
  }
}

class _ResumoEntregaCard extends StatelessWidget {
  const _ResumoEntregaCard({
    required this.enderecoPrincipal,
    required this.total,
    required this.processando,
    required this.onAdicionarEndereco,
    required this.onFinalizar,
  });

  final Endereco? enderecoPrincipal;
  final double total;
  final bool processando;
  final VoidCallback onAdicionarEndereco;
  final Future<void> Function()? onFinalizar;

  @override
  Widget build(BuildContext context) {
    final endereco = enderecoPrincipal;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Entrega',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 12),
          if (enderecoPrincipal == null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cadastre um endereço antes de finalizar seu pedido.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF687367),
                      ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: onAdicionarEndereco,
                  child: const Text('Adicionar endereço'),
                ),
              ],
            )
          else if (endereco != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7F1),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on_outlined, color: Color(0xFF1F6B45)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${endereco.logradouro}, ${endereco.numero}\n${endereco.bairro} - ${endereco.cidade}/${endereco.estado}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF687367),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$')
                          .format(total),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontSize: 30,
                            color: const Color(0xFF172018),
                          ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: onFinalizar == null ? null : () => onFinalizar!(),
                  child: processando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Finalizar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Endereco? _obterEnderecoPrincipal(List<Endereco> enderecos) {
  for (final endereco in enderecos) {
    final label = endereco.label?.trim().toLowerCase();
    if (label == 'principal' || label == 'padrao' || label == 'padrão') {
      return endereco;
    }
  }
  if (enderecos.isEmpty) {
    return null;
  }
  return enderecos.first;
}
