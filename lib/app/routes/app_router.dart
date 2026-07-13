import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/controllers/auth_state.dart';
import '../../features/auth/presentation/pages/cadastro_page.dart';
import '../../features/auth/presentation/pages/entrada_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/carrinho/presentation/pages/carrinho_page.dart';
import '../../features/cliente/presentation/pages/cartoes_page.dart';
import '../../features/cliente/presentation/pages/enderecos_page.dart';
import '../../features/cliente/presentation/pages/menu_cliente_page.dart';
import '../../features/cliente/presentation/pages/perfil_cliente_page.dart';
import '../../features/endereco/presentation/pages/cadastro_endereco_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/home_visitante_page.dart';
import '../../features/pedido/presentation/pages/pedidos_page.dart';
import '../../features/restaurante/presentation/pages/restaurante_page.dart';
import '../../features/shared/presentation/widgets/placeholder_page.dart';
import 'app_routes.dart';

GoRouter buildRouter(AuthController authController) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authController,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.entrada,
        builder: (context, state) => const EntradaPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.cadastro,
        builder: (context, state) => const CadastroPage(),
      ),
      GoRoute(
        path: AppRoutes.cadastroEndereco,
        builder: (context, state) => const CadastroEnderecoPage(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.carrinho,
        builder: (context, state) => const CarrinhoPage(),
      ),
      GoRoute(
        path: AppRoutes.restaurante,
        builder: (context, state) {
          final restauranteId =
              int.tryParse(state.pathParameters['restauranteId'] ?? '');
          if (restauranteId == null) {
            return const PlaceholderPage(
              indiceAtual: 0,
              titulo: 'Restaurante',
              mensagem: 'Não foi possível abrir o restaurante selecionado.',
            );
          }
          return RestaurantePage(restauranteId: restauranteId);
        },
      ),
      GoRoute(
        path: AppRoutes.pedidos,
        builder: (context, state) => const PedidosPage(),
      ),
      GoRoute(
        path: AppRoutes.consumo,
        builder: (context, state) => const PlaceholderPage(
          indiceAtual: 2,
          titulo: 'Consumo',
          mensagem:
              'Aqui vamos organizar o consumo e os planos do cliente nas próximas etapas.',
        ),
      ),
      GoRoute(
        path: AppRoutes.menu,
        builder: (context, state) => const MenuClientePage(),
      ),
      GoRoute(
        path: AppRoutes.perfil,
        builder: (context, state) => const PerfilClientePage(),
      ),
      GoRoute(
        path: AppRoutes.enderecos,
        builder: (context, state) => const EnderecosPage(),
      ),
      GoRoute(
        path: AppRoutes.cartoes,
        builder: (context, state) => const CartoesPage(),
      ),
      GoRoute(
        path: AppRoutes.visitante,
        builder: (context, state) => const HomeVisitantePage(),
      ),
    ],
    redirect: (context, state) {
      final authState = authController.state;
      final location = state.matchedLocation;

      if (authState.status == AuthStatus.inicializando) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      if (authState.visitante) {
        return location == AppRoutes.visitante ? null : AppRoutes.visitante;
      }

      if (authState.autenticado && authState.precisaCompletarEnderecoInicial) {
        return location == AppRoutes.cadastroEndereco
            ? null
            : AppRoutes.cadastroEndereco;
      }

      if (authState.autenticado) {
        const blocked = <String>{
          AppRoutes.splash,
          AppRoutes.entrada,
          AppRoutes.login,
          AppRoutes.cadastro,
          AppRoutes.cadastroEndereco,
          AppRoutes.visitante,
        };
        return blocked.contains(location) ? AppRoutes.home : null;
      }

      if (location == AppRoutes.splash) {
        return AppRoutes.entrada;
      }

      const protected = <String>{
        AppRoutes.home,
        AppRoutes.carrinho,
        AppRoutes.restaurante,
        AppRoutes.pedidos,
        AppRoutes.consumo,
        AppRoutes.menu,
        AppRoutes.perfil,
        AppRoutes.enderecos,
        AppRoutes.cartoes,
        AppRoutes.cadastroEndereco,
        AppRoutes.visitante,
      };
      return protected.contains(location) ? AppRoutes.entrada : null;
    },
  );
}
